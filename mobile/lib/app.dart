import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_theme.dart';
import 'core/responsive/responsive_sizer.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/onboarding/data/onboarding_repository.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/shell/customer_shell.dart';
import 'features/shell/owner_shell.dart';
import 'features/splash/presentation/splash_screen.dart';

const bool kForceOnboarding = bool.fromEnvironment('FORCE_ONBOARDING');

/// Root widget hosting splash, onboarding, auth gating, theme mode, and shells.
class MarketExplorerApp extends ConsumerStatefulWidget {
  const MarketExplorerApp({
    super.key,
    this.splashDuration = const Duration(milliseconds: 2600),
  });

  /// Injectable splash duration so tests do not wait for the full animation.
  final Duration splashDuration;

  @override
  ConsumerState<MarketExplorerApp> createState() => _MarketExplorerAppState();
}

class _MarketExplorerAppState extends ConsumerState<MarketExplorerApp> {
  bool _splashDone = false;
  bool _onboardingCompletedThisLaunch = false;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final onboardingState = ref.watch(onboardingSeenProvider);
    final themeMode = ref.watch(themeControllerProvider);

    return MaterialApp(
      title: 'MarketExplorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        return Sizer(
          builder: (context, orientation, deviceType) {
            if (deviceType != DeviceType.mobile) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Sizer(
                    builder: (context, orientation, deviceType) => content,
                  ),
                ),
              );
            }
            return content;
          },
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildHome(authState, onboardingState),
      ),
    );
  }

  Widget _buildHome(
    AsyncValue<dynamic> authState,
    AsyncValue<bool> onboardingState,
  ) {
    if (!_splashDone) {
      return SplashScreen(
        key: const ValueKey('splash'),
        duration: widget.splashDuration,
        onFinished: () {
          if (mounted) {
            setState(() => _splashDone = true);
          }
        },
      );
    }

    return authState.when(
      loading: () => const Scaffold(
        key: ValueKey('loading'),
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) {
        if (kForceOnboarding && !_onboardingCompletedThisLaunch) {
          return OnboardingScreen(
            key: const ValueKey('onboarding'),
            onCompleted: () {
              if (mounted) {
                setState(() => _onboardingCompletedThisLaunch = true);
              }
            },
          );
        }
        return const LoginScreen(key: ValueKey('login'));
      },
      data: (session) {
        if (kForceOnboarding && !_onboardingCompletedThisLaunch) {
          return OnboardingScreen(
            key: const ValueKey('onboarding'),
            onCompleted: () {
              if (mounted) {
                setState(() => _onboardingCompletedThisLaunch = true);
              }
            },
          );
        }

        if (session == null) {
          return onboardingState.when(
            loading: () => const Scaffold(
              key: ValueKey('onboarding-loading'),
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => const LoginScreen(key: ValueKey('login')),
            data: (seen) {
              if (!seen) {
                return OnboardingScreen(
                  key: const ValueKey('onboarding'),
                  onCompleted: () {
                    if (mounted) {
                      setState(() => _onboardingCompletedThisLaunch = true);
                    }
                  },
                );
              }
              return const LoginScreen(key: ValueKey('login'));
            },
          );
        }

        if (session.businessId == null) {
          return const CustomerShell(key: ValueKey('customer-shell'));
        }

        return const OwnerShell(key: ValueKey('owner-shell'));
      },
    );
  }
}
