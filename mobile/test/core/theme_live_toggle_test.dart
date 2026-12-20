import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/core/app_theme.dart';
import 'package:mobile/core/theme/theme_controller.dart';
import 'package:mobile/features/auth/domain/auth_session.dart';
import 'package:mobile/features/auth/presentation/auth_controller.dart';
import 'package:mobile/features/catalogue/domain/catalogue_item.dart';
import 'package:mobile/features/catalogue/presentation/catalogue_controller.dart';
import 'package:mobile/features/catalogue/presentation/catalogue_screen.dart';

double _contrastRatio(Color foreground, Color background) {
  final l1 = foreground.computeLuminance();
  final l2 = background.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

class _FakeAuthController extends AuthController {
  @override
  Future<AuthSession?> build() async => const AuthSession(
        accessToken: 'token',
        userId: 1,
        businessId: 10,
        email: 'owner@example.com',
      );
}

class _FakeCatalogueController extends CatalogueController {
  @override
  Future<List<CatalogueItem>> build() async => const [
        CatalogueItem(
          id: 1,
          businessId: 10,
          name: 'Fresh Apples',
          price: 150,
          type: ItemType.product,
        ),
        CatalogueItem(
          id: 2,
          businessId: 10,
          name: 'Bike Repair',
          price: 500,
          type: ItemType.service,
        ),
      ];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Catalogue card text updates contrast on live theme toggle',
      (WidgetTester tester) async {
    late ProviderContainer container;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(_FakeAuthController.new),
          catalogueControllerProvider
              .overrideWith(_FakeCatalogueController.new),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context, listen: false);
            final themeMode = ref.watch(themeControllerProvider);
            return MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: const CatalogueScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Start in light mode.
    await container
        .read(themeControllerProvider.notifier)
        .setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();

    // Toggle to dark mode.
    await container
        .read(themeControllerProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();

    final darkContext = tester.element(find.text('Fresh Apples'));
    final darkStyle = DefaultTextStyle.of(darkContext).style.merge(
          tester.widget<Text>(find.text('Fresh Apples')).style,
        );
    final darkColor = darkStyle.color!;
    final darkCardColor = Theme.of(darkContext).cardTheme.color!;

    expect(darkColor, AppTheme.dark.colorScheme.onSurface);
    expect(
      _contrastRatio(darkColor, darkCardColor),
      greaterThanOrEqualTo(4.5),
    );

    // Toggle back to light mode.
    await container
        .read(themeControllerProvider.notifier)
        .setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();

    final lightContext = tester.element(find.text('Fresh Apples'));
    final lightStyle = DefaultTextStyle.of(lightContext).style.merge(
          tester.widget<Text>(find.text('Fresh Apples')).style,
        );
    final lightColor = lightStyle.color!;
    final lightCardColor = Theme.of(lightContext).cardTheme.color!;

    expect(lightColor, AppTheme.light.colorScheme.onSurface);
    expect(
      _contrastRatio(lightColor, lightCardColor),
      greaterThanOrEqualTo(4.5),
    );
  });
}
