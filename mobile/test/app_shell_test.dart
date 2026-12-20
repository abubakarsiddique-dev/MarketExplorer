import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/app.dart';
import 'package:mobile/features/auth/domain/auth_session.dart';
import 'package:mobile/features/auth/presentation/auth_controller.dart';
import 'package:mobile/features/catalogue/domain/catalogue_item.dart';
import 'package:mobile/features/catalogue/presentation/catalogue_controller.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._session);

  final AuthSession? _session;

  @override
  Future<AuthSession?> build() async => _session;
}

class _FakeCatalogueController extends CatalogueController {
  @override
  Future<List<CatalogueItem>> build() async => const [];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Customer session shows Search and Profile tabs only',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthSession(
                accessToken: 'customer-token',
                userId: 1,
                businessId: null,
                email: 'customer@example.com',
              ),
            ),
          ),
        ],
        child: const MarketExplorerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Search'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Catalogue'),
      ),
      findsNothing,
    );
  });

  testWidgets('Owner session shows Catalogue, Profile, and Settings tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthSession(
                accessToken: 'owner-token',
                userId: 2,
                businessId: 10,
                email: 'owner@example.com',
              ),
            ),
          ),
          catalogueControllerProvider.overrideWith(
            () => _FakeCatalogueController(),
          ),
        ],
        child: const MarketExplorerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Catalogue'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
      findsOneWidget,
    );
  });
}
