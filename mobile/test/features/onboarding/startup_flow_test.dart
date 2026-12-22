import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/app.dart';
import 'package:mobile/features/auth/domain/auth_session.dart';
import 'package:mobile/features/auth/presentation/auth_controller.dart';
import 'package:mobile/features/auth/presentation/login_screen.dart';
import 'package:mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:mobile/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mobile/features/shell/customer_shell.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._session);

  final AuthSession? _session;

  @override
  Future<AuthSession?> build() async => _session;
}

void main() {
  const shortSplash = Duration(milliseconds: 20);

  testWidgets(
      'First launch with no session shows onboarding, Skip stores flag and shows LoginScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(null)),
        ],
        child: const MarketExplorerApp(splashDuration: shortSplash),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Search before you go'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(onboardingSeenKey), isTrue);
  });

  testWidgets(
      'With onboarding_seen already true and no session, LoginScreen shows after splash',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({onboardingSeenKey: true});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(null)),
        ],
        child: const MarketExplorerApp(splashDuration: shortSplash),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
      'With an active session, role shell shows after splash and onboarding does not',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthSession(
                accessToken: 'token',
                userId: 1,
                businessId: null,
                email: 'customer@example.com',
              ),
            ),
          ),
        ],
        child: const MarketExplorerApp(splashDuration: shortSplash),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(CustomerShell), findsOneWidget);
  });
}
