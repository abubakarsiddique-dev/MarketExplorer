import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/responsive/responsive_sizer.dart';
import '../../../core/theme/theme_toggle_button.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../catalogue/presentation/catalogue_controller.dart';
import 'logout_button.dart';

/// Profile screen for business owner accounts.
class BusinessProfileScreen extends ConsumerWidget {
  const BusinessProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final session = ref.watch(authControllerProvider).value;
    final itemsAsync = ref.watch(catalogueControllerProvider);
    final itemCountText = itemsAsync.when(
      data: (items) => items.length.toString(),
      loading: () => '-',
      error: (_, _) => '-',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business profile'),
        actions: const [ThemeToggleButton()],
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        children: [
          Center(
            child: CircleAvatar(
              radius: 36.sp,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.storefront_outlined,
                size: 36.sp,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          const Center(
            child: Chip(
              label: Text('Business owner'),
            ),
          ),
          SizedBox(height: 24.h),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(session?.email ?? '-'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('User ID'),
                  subtitle: Text(session?.userId.toString() ?? '-'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.business_outlined),
                  title: const Text('Business ID'),
                  subtitle: Text(session?.businessId?.toString() ?? '-'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: const Text('Catalogue items'),
                  subtitle: Text(itemCountText),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'Coming soon',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 8.h),
          const Card(
            child: Column(
              children: [
                ListTile(
                  enabled: false,
                  leading: Icon(Icons.store_outlined),
                  title: Text('Business name'),
                ),
                Divider(height: 1),
                ListTile(
                  enabled: false,
                  leading: Icon(Icons.category_outlined),
                  title: Text('Category'),
                ),
                Divider(height: 1),
                ListTile(
                  enabled: false,
                  leading: Icon(Icons.location_on_outlined),
                  title: Text('Address'),
                ),
                Divider(height: 1),
                ListTile(
                  enabled: false,
                  leading: Icon(Icons.schedule_outlined),
                  title: Text('Opening hours'),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          const LogoutButton(),
        ],
      ),
    );
  }
}
