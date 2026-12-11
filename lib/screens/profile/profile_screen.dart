import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui_helpers.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/maintenance_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/info_row.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';
import '../categories/category_screen.dart';
import '../maintenance/maintenance_screen.dart';
import '../reports/reports_screen.dart';
import 'change_password_dialog.dart';
import 'settings_screen.dart';

/// Profile and settings. Shows the signed-in user from the database.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logOut(BuildContext context) async {
    final bool confirmed = await confirmAction(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again.',
      confirmLabel: 'Log out',
    );
    if (!confirmed || !context.mounted) return;
    // AuthGate notices the change and shows the Login screen.
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final AppUser? user = context.watch<AuthProvider>().user;
    final int pending = context.watch<MaintenanceProvider>().pendingCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: AppTextStyles.title),
        centerTitle: false,
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: ResponsiveBody(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.pagePadding,
            4,
            AppConstants.pagePadding,
            24,
          ),
          children: [
            AppCard(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                      child: Text(
                        user?.initials ?? '?',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(user?.fullName ?? 'Unknown', style: AppTextStyles.title),
                    const SizedBox(height: 4),
                    Text(user?.email ?? '', style: AppTextStyles.body),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user?.role ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Manage'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.bar_chart_rounded,
                    label: 'Reports',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const ReportsScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _SettingsRow(
                    icon: Icons.category_outlined,
                    label: 'Categories',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const CategoryScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _SettingsRow(
                    icon: Icons.build_outlined,
                    label: pending == 0
                        ? 'Maintenance records'
                        : 'Maintenance records ($pending pending)',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const MaintenanceScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _SettingsRow(
                    icon: Icons.storefront_outlined,
                    label: 'Shop settings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const SettingsScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _SettingsRow(
                    icon: Icons.lock_reset,
                    label: 'Change password',
                    onTap: () => showChangePasswordDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const SectionHeader(title: 'About this project'),
            const AppCard(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  InfoRow(
                    label: 'Project',
                    value: 'Clothes Shop Maintenance System',
                  ),
                  Divider(height: 1, color: AppColors.border),
                  InfoRow(label: 'Student', value: 'Monwar Ahmed Minar'),
                  Divider(height: 1, color: AppColors.border),
                  InfoRow(label: 'Student ID', value: '241-134-024'),
                  Divider(height: 1, color: AppColors.border),
                  InfoRow(label: 'University', value: 'Metropolitan University'),
                  Divider(height: 1, color: AppColors.border),
                  InfoRow(label: 'Department', value: 'BSc in Software Engineering'),
                  Divider(height: 1, color: AppColors.border),
                  InfoRow(label: 'Version', value: '3.0.0 (final)'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Log out',
              icon: Icons.logout,
              isOutlined: true,
              color: AppColors.danger,
              onPressed: () => _logOut(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: AppTextStyles.bodyStrong)),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
