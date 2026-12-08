import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../configs/app_colors.dart';
import '../configs/formatters.dart';
import '../controllers/auth_controller.dart';
import '../controllers/order_controller.dart';
import '../models/order_model.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  Future<void> _reload(BuildContext context) async {
    final user = context.read<AuthController>().user;
    if (user != null) {
      await context.read<OrderController>().loadOrders(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderController>();

    Widget body;
    if (orders.isLoading && orders.orders.isEmpty) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    } else if (orders.error != null && orders.orders.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          const Icon(Icons.wifi_off, size: 48, color: AppColors.grey),
          const SizedBox(height: 12),
          Center(child: Text(orders.error!)),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(140, 46)),
              onPressed: () => _reload(context),
              child: const Text('Try again'),
            ),
          ),
        ],
      );
    } else if (orders.orders.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 140),
          Icon(Icons.receipt_long_outlined, size: 64, color: AppColors.orange),
          SizedBox(height: 12),
          Center(
            child: Text(
              'No orders yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoal,
              ),
            ),
          ),
          SizedBox(height: 4),
          Center(
            child: Text(
              'Your event orders will appear here.',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
        ],
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: orders.orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, i) => _OrderCard(order: orders.orders[i]),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Text(
            'My Orders',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.charcoal,
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.orange,
            onRefresh: () => _reload(context),
            child: body,
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(order.eventDate);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _StatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.event_outlined,
            text: date == null ? order.eventDate : formatDate(date),
          ),
          const SizedBox(height: 6),
          _InfoRow(
            icon: Icons.location_on_outlined,
            text: '${order.venue}, ${order.county}',
          ),
          const SizedBox(height: 6),
          _InfoRow(icon: Icons.groups_outlined, text: '${order.guests} guests'),
          const Divider(height: 24),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CachedNetworkImage(
                        imageUrl: item.imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => Container(
                          color: const Color(0xFFF3E3D3),
                          child: const Icon(
                            Icons.restaurant,
                            size: 18,
                            color: AppColors.orange,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.unit == 'kg'
                              ? '${item.name}  (${item.quantity} kg)'
                              : '${item.name}  (${formatKes(item.price)} / plate)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.options.isNotEmpty)
                          Text(
                            item.options,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 12.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    formatKes(item.price * item.quantity),
                    style: const TextStyle(color: AppColors.grey),
                  ),
                ],
              ),
            ),
          if (order.transportFee > 0) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Transport',
                  style: TextStyle(color: AppColors.grey),
                ),
                Text(
                  formatKes(order.transportFee),
                  style: const TextStyle(color: AppColors.grey),
                ),
              ],
            ),
          ],
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                formatKes(order.total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.charcoal)),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  Color get _color {
    switch (status) {
      case 'confirmed':
        return const Color(0xFF1565C0);
      case 'preparing':
        return const Color(0xFF6A1B9A);
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return const Color(0xFFB45309); // pending
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = status.isEmpty
        ? ''
        : '${status[0].toUpperCase()}${status.substring(1)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
