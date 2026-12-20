import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_theme.dart';
import 'core/responsive/responsive_sizer.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/shell/customer_shell.dart';
import 'features/shell/owner_shell.dart';

/// Root widget hosting auth gating, theme mode, and role-based shells.
class MarketExplorerApp extends ConsumerWidget {
  const MarketExplorerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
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
      home: authState.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (_, _) => const LoginScreen(),
        data: (session) {
          if (session == null) {
            return const LoginScreen();
          }

          if (session.businessId == null) {
            return const CustomerShell();
          }

          return const OwnerShell();
        },
      ),
    );
  }
}
