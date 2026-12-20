import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/responsive/responsive_sizer.dart';
import '../../../core/theme/theme_toggle_button.dart';
import '../../auth/presentation/auth_controller.dart';
import 'logout_button.dart';

/// Profile screen for customer accounts.
class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final session = ref.watch(authControllerProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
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
                Icons.person_outline,
                size: 36.sp,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          const Center(
            child: Chip(
              label: Text('Customer'),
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
