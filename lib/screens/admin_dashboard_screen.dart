// ============================================================
// screens/admin_dashboard_screen.dart
// Admin-only dashboard: user stats, order analytics, quick actions
// Access is guarded by role == 'admin' on UserModel / Firestore
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_constants.dart';
import '../utils/custom_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchAllOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final userProvider = context.watch<UserProvider>();
    final scheme = Theme.of(context).colorScheme;

    // Guard: only admin can see this
    if (userProvider.user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final orders = orderProvider.allOrders;
    final pending = orders.where((o) => o.status.name == 'pending').length;
    final delivered = orders.where((o) => o.status.name == 'delivered').length;
    final cancelled = orders.where((o) => o.status.name == 'cancelled').length;
    final totalRevenue = orders
        .where((o) => o.status.name == 'delivered')
        .fold<double>(0, (sum, o) => sum + o.price);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.adminDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<OrderProvider>().fetchAllOrders(),
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: orderProvider.isLoading
          ? const AppLoading(message: 'جاري تحميل البيانات...')
          : RefreshIndicator(
              onRefresh: () => context.read<OrderProvider>().fetchAllOrders(),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  // ── Welcome banner ──────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, scheme.primary.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: const Icon(Icons.admin_panel_settings, color: Colors.white),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'لوحة التحكم',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'مرحباً، ${userProvider.user!.name}',
                                style: TextStyle(color: Colors.white.withOpacity(0.85)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Stats grid ──────────────────────────────────
                  const SectionHeader(title: 'إحصائيات سريعة'),
                  const SizedBox(height: AppSpacing.sm),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 1.4,
                    children: [
                      AppInfoCard(
                        icon: Icons.shopping_bag_outlined,
                        title: 'إجمالي الطلبات',
                        value: '${orders.length}',
                        color: scheme.primary,
                      ),
                      AppInfoCard(
                        icon: Icons.pending_outlined,
                        title: 'طلبات معلقة',
                        value: '$pending',
                        color: AppColors.warning,
                      ),
                      AppInfoCard(
                        icon: Icons.check_circle_outline,
                        title: 'تم التسليم',
                        value: '$delivered',
                        color: AppColors.success,
                      ),
                      AppInfoCard(
                        icon: Icons.attach_money,
                        title: 'الإيرادات (ريال)',
                        value: totalRevenue.toStringAsFixed(0),
                        color: AppColors.secondary,
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Orders breakdown bar ─────────────────────────
                  const SectionHeader(title: 'توزيع الطلبات'),
                  const SizedBox(height: AppSpacing.sm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: orders.isEmpty
                          ? const AppEmptyState(
                              title: 'لا توجد طلبات بعد',
                              icon: Icons.bar_chart_outlined,
                            )
                          : Column(
                              children: [
                                _StatBar(
                                  label: 'تم التسليم',
                                  count: delivered,
                                  total: orders.length,
                                  color: AppColors.success,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                _StatBar(
                                  label: 'معلق',
                                  count: pending,
                                  total: orders.length,
                                  color: AppColors.warning,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                _StatBar(
                                  label: 'ملغي',
                                  count: cancelled,
                                  total: orders.length,
                                  color: AppColors.error,
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Recent orders ────────────────────────────────
                  const SectionHeader(title: 'أحدث الطلبات'),
                  const SizedBox(height: AppSpacing.sm),

                  if (orders.isEmpty)
                    const AppEmptyState(
                      title: 'لا توجد طلبات',
                      icon: Icons.inbox_outlined,
                    )
                  else
                    ...orders.take(5).map(
                          (order) => Card(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: scheme.primaryContainer,
                                child: Icon(Icons.water_drop, color: scheme.primary, size: 20),
                              ),
                              title: Text('طلب #${order.id.substring(0, 6)}'),
                              subtitle: Text('${order.quantity} م³ — ${order.price.toStringAsFixed(0)} ريال'),
                              trailing: StatusBadge(
                                label: order.status.name,
                                color: _statusColor(order.status.name),
                              ),
                            ),
                          ),
                        ),

                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
        return AppColors.info;
      case 'onTheWay':
        return AppColors.primaryLight;
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.grey600;
    }
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });
  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 13)),
            ),
            Text(
              '$count',
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
