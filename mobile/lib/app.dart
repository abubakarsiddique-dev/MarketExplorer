import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_theme.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/catalogue/presentation/catalogue_screen.dart';
import 'features/search/presentation/search_screen.dart';

/// Root widget hosting auth gating and the bottom navigation tabs.
class MarketExplorerApp extends ConsumerStatefulWidget {
  const MarketExplorerApp({super.key});

  @override
  ConsumerState<MarketExplorerApp> createState() => _MarketExplorerAppState();
}

class _MarketExplorerAppState extends ConsumerState<MarketExplorerApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return MaterialApp(
      title: 'MarketExplorer',
      theme: AppTheme.light,
      home: authState.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (_, _) => const LoginScreen(),
        data: (session) {
          if (session == null) {
            return const LoginScreen();
          }

          return Scaffold(
            // IndexedStack keeps each tab's state alive when switching.
            body: IndexedStack(
              index: _selectedIndex,
              children: const [
                SearchScreen(),
                CatalogueScreen(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  label: 'My Catalogue',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
