// ============================================================
// screens/settings_screen.dart
// Full settings page — theme, notifications, language, account
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_constants.dart';
import '../utils/custom_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _orderUpdatesEnabled = true;
  bool _promoEnabled = false;

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'وضع النظام';
      case ThemeMode.light:
        return 'فاتح';
      case ThemeMode.dark:
        return 'داكن';
    }
  }

  void _showThemePicker(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اختر المظهر',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.md),
            ...ThemeMode.values.map(
              (mode) => RadioListTile<ThemeMode>(
                title: Text(_themeModeLabel(mode)),
                value: mode,
                groupValue: themeProvider.themeMode,
                onChanged: (v) {
                  if (v != null) themeProvider.setThemeMode(v);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اختر اللغة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              leading: const Text('🇸🇦', style: TextStyle(fontSize: 24)),
              title: const Text('العربية'),
              trailing: const Icon(Icons.check, color: AppColors.success),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
              title: const Text('English'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف الحساب'),
        content: const Text(
          'هل أنت متأكد من حذف حسابك نهائياً؟ لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: call auth service deleteAccount()
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم طلب حذف الحساب')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final userProvider = context.watch<UserProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListView(
        children: [
          // ── Appearance ──────────────────────────────────
          SectionHeader(title: 'المظهر'),
          ListTile(
            leading: Icon(Icons.palette_outlined, color: scheme.primary),
            title: const Text('وضع العرض'),
            subtitle: Text(_themeModeLabel(themeProvider.themeMode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemePicker(context),
          ),

          const Divider(),

          // ── Language ────────────────────────────────────
          SectionHeader(title: 'اللغة'),
          ListTile(
            leading: Icon(Icons.language, color: scheme.primary),
            title: const Text('لغة التطبيق'),
            subtitle: const Text('العربية'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguagePicker(context),
          ),

          const Divider(),

          // ── Notifications ───────────────────────────────
          SectionHeader(title: 'الإشعارات'),
          SwitchListTile(
            secondary: Icon(Icons.notifications_outlined, color: scheme.primary),
            title: const Text('تفعيل الإشعارات'),
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
          ),
          SwitchListTile(
            secondary: Icon(Icons.local_shipping_outlined, color: scheme.primary),
            title: const Text('تحديثات الطلبات'),
            subtitle: const Text('إشعارات عن حالة طلبك'),
            value: _orderUpdatesEnabled,
            onChanged: _notificationsEnabled
                ? (v) => setState(() => _orderUpdatesEnabled = v)
                : null,
          ),
          SwitchListTile(
            secondary: Icon(Icons.local_offer_outlined, color: scheme.primary),
            title: const Text('العروض والخصومات'),
            value: _promoEnabled,
            onChanged: _notificationsEnabled
                ? (v) => setState(() => _promoEnabled = v)
                : null,
          ),

          const Divider(),

          // ── Account ─────────────────────────────────────
          SectionHeader(title: 'الحساب'),
          ListTile(
            leading: Icon(Icons.person_outline, color: scheme.primary),
            title: const Text('تعديل الملف الشخصي'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/edit_profile'),
          ),
          ListTile(
            leading: Icon(Icons.lock_outline, color: scheme.primary),
            title: const Text('تغيير كلمة المرور'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: navigate to change password screen
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined, color: AppColors.error),
            title: const Text('حذف الحساب',
                style: TextStyle(color: AppColors.error)),
            onTap: () => _confirmDeleteAccount(context),
          ),

          const Divider(),

          // ── Danger zone ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppButton(
              label: AppStrings.logout,
              onPressed: () {
                userProvider.logout();
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (r) => false);
              },
              color: scheme.error,
              icon: Icons.logout,
            ),
          ),

          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
