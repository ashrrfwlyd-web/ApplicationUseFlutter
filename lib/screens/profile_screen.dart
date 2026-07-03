// ============================================================
// screens/profile_screen.dart (EXTENDED — original preserved)
// Added: navigation to settings, help, about, edit_profile
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_constants.dart';
import '../widgets/main_layout.dart';
import '../widgets/theme_mode_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _themeModeLabel(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.system:
        return 'وضع النظام';
      case ThemeMode.light:
        return 'فاتح';
      case ThemeMode.dark:
        return 'داكن';
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = userProvider.user;
    final colorScheme = Theme.of(context).colorScheme;

    return MainLayout(
      title: 'الملف الشخصي',
      currentIndex: 2,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 32),

            // Avatar
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Text(
                    user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '؟',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pushNamed(context, '/edit_profile'),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: colorScheme.surface, width: 2),
                    ),
                    child: const Icon(Icons.edit, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Text(
              user?.name ?? 'مستخدم',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              user?.phone ?? 'رقم الهاتف',
              style: TextStyle(fontSize: 16, color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 32),
            const Divider(),

            // Menu items
            ListTile(
              leading: Icon(Icons.person_outline, color: colorScheme.primary),
              title: const Text('تعديل الملف الشخصي'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/edit_profile'),
            ),
            ListTile(
              leading: Icon(Icons.history_outlined, color: colorScheme.primary),
              title: const Text('سجل الطلبات'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/order_history'),
            ),
            ListTile(
              leading: Icon(Icons.chat_outlined, color: colorScheme.primary),
              title: const Text('الرسائل'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/chat'),
            ),
            ListTile(
              leading: Icon(Icons.language, color: colorScheme.primary),
              title: const Text('الإعدادات'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/settings'),
            ),
            ListTile(
              leading: Icon(Icons.palette_outlined, color: colorScheme.primary),
              title: const Text('المظهر'),
              subtitle: Text(_themeModeLabel(themeProvider.themeMode)),
              trailing: const ThemeModeButton(),
            ),
            ListTile(
              leading: Icon(Icons.notifications, color: colorScheme.primary),
              title: const Text('الإشعارات'),
              trailing: Switch(
                value: true,
                onChanged: (_) => Navigator.pushNamed(context, '/settings'),
              ),
            ),
            ListTile(
              leading: Icon(Icons.help_outline, color: colorScheme.primary),
              title: const Text('المساعدة والدعم'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/help'),
            ),
            ListTile(
              leading: Icon(Icons.info_outline, color: colorScheme.primary),
              title: const Text('عن التطبيق'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/about'),
            ),

            const SizedBox(height: 32),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: ElevatedButton(
                onPressed: () {
                  userProvider.logout();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
