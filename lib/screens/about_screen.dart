// ============================================================
// screens/about_screen.dart
// App information, version, developer info
// ============================================================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_constants.dart';
import '../utils/custom_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _openEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppStrings.developerEmail,
    );
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.about)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // App logo + name
          Center(
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xl),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.water_drop, size: 54, color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.appName,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  AppStrings.appTagline,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                StatusBadge(
                  label: 'الإصدار ${AppStrings.appVersion}',
                  color: scheme.primary,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),

          // Info cards
          _InfoRow(icon: Icons.person_outline, label: 'المطور', value: AppStrings.developerName),
          const Divider(),
          _InfoRow(icon: Icons.email_outlined, label: 'التواصل', value: AppStrings.developerEmail, onTap: _openEmail),
          const Divider(),
          _InfoRow(icon: Icons.phone_outlined, label: 'الدعم الفني', value: AppStrings.supportPhone),
          const Divider(),
          _InfoRow(icon: Icons.code_outlined, label: 'المنصة', value: 'Flutter / Firebase'),
          const Divider(),
          _InfoRow(icon: Icons.update_outlined, label: 'آخر تحديث', value: 'مايو 2026'),

          const SizedBox(height: AppSpacing.xl),

          // Legal
          Center(
            child: Column(
              children: [
                TextButton(
                  onPressed: () {
                    // TODO: open privacy policy URL
                  },
                  child: const Text('سياسة الخصوصية'),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: open terms URL
                  },
                  child: const Text('شروط الاستخدام'),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '© 2026 سقيا. جميع الحقوق محفوظة.',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
      subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      onTap: onTap,
      trailing: onTap != null ? const Icon(Icons.open_in_new, size: 16) : null,
    );
  }
}
