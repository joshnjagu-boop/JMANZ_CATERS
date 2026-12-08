import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../configs/app_colors.dart';
import '../controllers/cart_controller.dart';
import '../controllers/dish_controller.dart';
import '../models/dish_model.dart';
import 'dish_details_view.dart';

class MenuTab extends StatelessWidget {
  const MenuTab({super.key});

  void _open(BuildContext context, DishModel dish) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DishDetailsView(dish: dish)),
    );
  }

  void _add(BuildContext context, DishModel dish) {
    context.read<CartController>().add(dish);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${dish.name} added to cart'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final dishes = context.watch<DishController>();
    final categories = dishes.categories.where((c) => c != 'All').toList();

    Widget body;
    if (dishes.isLoading && dishes.all.isEmpty) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.orange),
      );
    } else if (dishes.error != null && dishes.all.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          const Icon(Icons.wifi_off, size: 48, color: AppColors.grey),
          const SizedBox(height: 12),
          Center(child: Text(dishes.error!)),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(140, 46)),
              onPressed: () => context.read<DishController>().loadDishes(),
              child: const Text('Try again'),
            ),
          ),
        ],
      );
    } else {
      final children = <Widget>[];
      for (final category in categories) {
        final items = dishes.all.where((d) => d.category == category).toList();
        if (items.isEmpty) continue;
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 12),
            child: Row(
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${items.length}',
                    style: const TextStyle(
                      color: AppColors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        for (final dish in items) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MenuRow(
                dish: dish,
                onTap: () => _open(context, dish),
                onAdd: () => _add(context, dish),
              ),
            ),
          );
        }
      }
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: children,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Text(
            'Our Menu',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.charcoal,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Text(
            'Everything we can serve at your event.',
            style: TextStyle(color: AppColors.grey),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.orange,
            onRefresh: () => context.read<DishController>().loadDishes(),
            child: body,
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final DishModel dish;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _MenuRow({
    required this.dish,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 84,
                height: 84,
                child: CachedNetworkImage(
                  imageUrl: dish.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      Container(color: const Color(0xFFF3E3D3)),
                  errorWidget: (_, _, _) => Container(
                    color: const Color(0xFFF3E3D3),
                    child: const Icon(
                      Icons.restaurant,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dish.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dish.priceLabel,
                    style: const TextStyle(
                      color: AppColors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
