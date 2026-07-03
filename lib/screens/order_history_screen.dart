// ============================================================
// screens/order_history_screen.dart
// Completed & pending orders with search and status filter
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_constants.dart';
import '../utils/custom_widgets.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<UserProvider>().user?.id;
      if (userId != null) {
        context.read<OrderProvider>().listenToUserOrders(userId);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.history),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'جارية / معلقة'),
            Tab(text: 'مكتملة / ملغاة'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppTextField(
              label: 'بحث في الطلبات',
              prefixIcon: Icons.search,
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OrderList(
                  statusFilter: [OrderStatus.pending, OrderStatus.accepted, OrderStatus.onTheWay],
                  query: _query,
                ),
                _OrderList(
                  statusFilter: [OrderStatus.delivered, OrderStatus.cancelled],
                  query: _query,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.statusFilter, required this.query});
  final List<OrderStatus> statusFilter;
  final String query;

  String _statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return 'معلق';
      case OrderStatus.accepted:
        return 'مقبول';
      case OrderStatus.onTheWay:
        return 'في الطريق';
      case OrderStatus.delivered:
        return 'تم التسليم';
      case OrderStatus.cancelled:
        return 'ملغي';
    }
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.accepted:
        return AppColors.info;
      case OrderStatus.onTheWay:
        return AppColors.primaryLight;
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = context
        .watch<OrderProvider>()
        .userOrders
        .where((o) =>
            statusFilter.contains(o.status) &&
            (query.isEmpty ||
                o.id.toLowerCase().contains(query) ||
                o.quantity.toString().contains(query)))
        .toList();

    if (orders.isEmpty) {
      return const AppEmptyState(
        title: 'لا توجد طلبات',
        subtitle: 'ستظهر طلباتك هنا بعد إنشائها',
        icon: Icons.shopping_bag_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.water_drop,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(
              '${order.quantity} م³ — ${order.price.toStringAsFixed(0)} ريال',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              DateFormat('dd MMM yyyy  hh:mm a', 'ar').format(order.createdAt),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: StatusBadge(
              label: _statusLabel(order.status),
              color: _statusColor(order.status),
            ),
          ),
        );
      },
    );
  }
}
