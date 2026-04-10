import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/core/router/app_router.dart';
import 'package:upi_pay_app/providers/auth_provider.dart';
import 'package:upi_pay_app/providers/theme_provider.dart';

/// Profile & Settings screen — wired to auth and theme providers.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isBiometric = false;
  bool _notificationsEnabled = true;
  String _language = 'English';

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    final userName = authState.user?.name ?? AppConstants.mockUserName;
    final userPhone = authState.user?.phone ?? AppConstants.mockUserPhone;
    final userVpa = authState.user?.vpa ?? AppConstants.mockUserVpa;
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'A';

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        backgroundColor: AppColors.bgPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(userInitial,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(userName,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text('+91 $userPhone',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified,
                                  size: 12, color: AppColors.success),
                              SizedBox(width: 4),
                              Text(
                                'KYC ${AppStrings.verified}',
                                style: TextStyle(
                                  color: AppColors.success,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // UPI IDs section
            _buildSection(AppStrings.manageUpiIds, [
              _buildInfoTile(
                Icons.account_balance_wallet,
                userVpa,
                'Primary UPI ID',
                AppColors.accent1,
              ),
            ]),
            const SizedBox(height: 16),

            // Linked accounts
            _buildSection(AppStrings.linkedAccounts, [
              _buildInfoTile(
                Icons.account_balance,
                'Axis Bank ••1234',
                'Savings Account',
                AppColors.accent2,
              ),
              _buildInfoTile(
                Icons.account_balance,
                'SBI ••5678',
                'Savings Account',
                AppColors.info,
              ),
            ]),
            const SizedBox(height: 16),

            // Settings
            _buildSection(AppStrings.settings, [
              _buildToggleTile(
                Icons.dark_mode_rounded,
                AppStrings.darkMode,
                isDark,
                (v) {
                  ref.read(themeProvider.notifier).toggleTheme();
                },
              ),
              _buildToggleTile(
                Icons.fingerprint_rounded,
                AppStrings.appLock,
                _isBiometric,
                (v) => setState(() => _isBiometric = v),
              ),
              _buildToggleTile(
                Icons.notifications_rounded,
                AppStrings.notifications,
                _notificationsEnabled,
                (v) => setState(() => _notificationsEnabled = v),
              ),
              _buildDropdownTile(
                Icons.language_rounded,
                AppStrings.language,
                _language,
                ['English', 'Hindi'],
                (v) => setState(() => _language = v),
              ),
            ]),
            const SizedBox(height: 16),

            // Help & Support
            _buildSection(AppStrings.helpSupport, [
              _buildNavTile(Icons.help_outline_rounded, 'FAQs', () {}),
              _buildNavTile(Icons.headset_mic_rounded, 'Contact Support', () {}),
              _buildNavTile(Icons.policy_rounded, 'Privacy Policy', () {}),
              _buildNavTile(
                  Icons.description_rounded, 'Terms of Service', () {}),
            ]),
            const SizedBox(height: 24),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _showLogoutDialog,
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text(AppStrings.logout),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(color: AppColors.danger.withValues(alpha: 0.3)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'UPI Pay v1.0.0',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoTile(
      IconData icon, String title, String subtitle, Color color) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textTertiary)),
    );
  }

  Widget _buildToggleTile(
      IconData icon, String title, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      trailing: Switch.adaptive(
        value: value,
        onChanged: (v) {
          HapticFeedback.lightImpact();
          onChanged(v);
        },
        activeThumbColor: AppColors.accent1,
        activeTrackColor: AppColors.accent1.withValues(alpha: 0.5),
      ),
    );
  }

  Widget _buildDropdownTile(IconData icon, String title, String value,
      List<String> options, ValueChanged<String> onChanged) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      trailing: DropdownButton<String>(
        value: value,
        dropdownColor: AppColors.bgElevated,
        underline: const SizedBox(),
        items: options
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }

  Widget _buildNavTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(AppStrings.logout),
        content: const Text(AppStrings.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authProvider.notifier).logout();
              context.goNamed(AppRouter.login);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text(AppStrings.logout),
          ),
        ],
      ),
    );
  }
}
