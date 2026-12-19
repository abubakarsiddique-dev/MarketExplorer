import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'features/catalogue/presentation/catalogue_screen.dart';
import 'features/search/presentation/search_screen.dart';

/// Root widget hosting the bottom navigation tabs.
class MarketExplorerApp extends StatefulWidget {
  const MarketExplorerApp({super.key});

  @override
  State<MarketExplorerApp> createState() => _MarketExplorerAppState();
}

class _MarketExplorerAppState extends State<MarketExplorerApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MarketExplorer',
      theme: AppTheme.light,
      home: Scaffold(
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
      ),
    );
  }
}
