// ============================================================
// widgets/main_layout.dart (EXTENDED — original logic preserved)
// Added: Drawer with full navigation menu
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_constants.dart';
import 'theme_mode_button.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({
    super.key,
    required this.title,
    required this.currentIndex,
    required this.body,
  });

  final String title;
  final int currentIndex;
  final Widget body;

  static const _routes = ['/home', '/driver_tracking', '/profile'];

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;
    Navigator.pushReplacementNamed(context, _routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = context.watch<UserProvider>().user;

    final unread = context.watch<NotificationProvider>().unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          // Notification bell with badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => Navigator.pushNamed(context, '/notifications'),
              ),
              if (unread > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: scheme.error,
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$unread',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          const ThemeModeButton(),
        ],
      ),
      drawer: _AppDrawer(user: user, scheme: scheme),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: (index) => _onItemTapped(context, index),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_outlined),
            activeIcon: Icon(Icons.local_shipping),
            label: 'التتبع',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: AppStrings.profile,
          ),
        ],
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.user, required this.scheme});
  final dynamic user;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header
          DrawerHeader(
            decoration: BoxDecoration(color: scheme.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(
                    user?.name?.isNotEmpty == true ? user!.name[0] : '؟',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  user?.name ?? 'مستخدم',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.phone ?? '',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.8), fontSize: 13),
                ),
              ],
            ),
          ),

          _DrawerItem(
              icon: Icons.home_outlined,
              label: AppStrings.home,
              route: '/home'),
          if (user?.role == 'ADMIN')
            _DrawerItem(
                icon: Icons.dashboard,
                label: AppStrings.adminDashboard,
                route: '/admin'),
          _DrawerItem(
              icon: Icons.shopping_bag_outlined,
              label: AppStrings.orders,
              route: '/order'),
          _DrawerItem(
              icon: Icons.local_shipping_outlined,
              label: 'تتبع السائق',
              route: '/driver_tracking'),
          _DrawerItem(
              icon: Icons.history_outlined,
              label: AppStrings.history,
              route: '/order_history'),
          _DrawerItem(
              icon: Icons.chat_outlined,
              label: AppStrings.chat,
              route: '/chat'),
          _DrawerItem(
              icon: Icons.notifications_outlined,
              label: AppStrings.notifications,
              route: '/notifications'),
          const Divider(),
          _DrawerItem(
              icon: Icons.settings_outlined,
              label: AppStrings.settings,
              route: '/settings'),
          _DrawerItem(
              icon: Icons.help_outline, label: AppStrings.help, route: '/help'),
          _DrawerItem(
              icon: Icons.info_outline,
              label: AppStrings.about,
              route: '/about'),
          _DrawerItem(
              icon: Icons.person_outline,
              label: AppStrings.editProfile,
              route: '/edit_profile'),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text(AppStrings.logout,
                style: TextStyle(color: AppColors.error)),
            onTap: () {
              Navigator.pop(context);
              context.read<UserProvider>().logout();
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (r) => false);
            },
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
  });
  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    final isCurrent = ModalRoute.of(context)?.settings.name == route;
    return ListTile(
      leading: Icon(
        icon,
        color: isCurrent ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(
        label,
        style: isCurrent
            ? TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              )
            : null,
      ),
      selected: isCurrent,
      onTap: () {
        Navigator.pop(context); // close drawer
        if (!isCurrent) Navigator.pushNamed(context, route);
      },
    );
  }
}
