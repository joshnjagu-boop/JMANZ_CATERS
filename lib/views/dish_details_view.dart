import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../configs/app_colors.dart';
import '../configs/formatters.dart';
import '../controllers/cart_controller.dart';
import '../controllers/dish_controller.dart';
import '../models/dish_model.dart';
import 'cake_details_view.dart';
import 'widgets/guests_picker.dart';

/// Opens the cake page for cakes and the plate page for everything else.
class DishDetailsView extends StatelessWidget {
  final DishModel dish;
  const DishDetailsView({super.key, required this.dish});

  @override
  Widget build(BuildContext context) =>
      dish.isCake ? CakeDetailsView(dish: dish) : _PlateDetails(dish: dish);
}

class _PlateDetails extends StatefulWidget {
  final DishModel dish;
  const _PlateDetails({required this.dish});

  @override
  State<_PlateDetails> createState() => _PlateDetailsState();
}

class _PlateDetailsState extends State<_PlateDetails> {
  late int _guests;
  late Set<String> _addons;

  @override
  void initState() {
    super.initState();
    final cart = context.read<CartController>();
    _guests = cart.guests;
    _addons = Set<String>.from(
      cart.lineFor(widget.dish.id)?.addons ?? <String>{},
    );
  }

  CartLine get _line => CartLine(widget.dish, addons: _addons);

  String get _summary {
    final dish = widget.dish;
    final line = _line;
    if (dish.minGuests > 1 && _guests <= dish.minGuests) {
      return 'Flat ${formatKes(line.costFor(_guests))} for up to ${dish.minGuests} guests';
    }
    return '$_guests guests x ${formatKes(line.unitPrice)} = ${formatKes(line.costFor(_guests))}';
  }

  void _addToCart() {
    context.read<CartController>().addLine(
      CartLine(widget.dish, addons: Set<String>.from(_addons)),
      guests: _guests,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${widget.dish.name} added for $_guests guests'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    Navigator.pop(context);
  }

  void _chooseCake() {
    final cakes = context
        .read<DishController>()
        .all
        .where((d) => d.isCake)
        .toList();
    if (cakes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cakes are not available right now'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CakeDetailsView(dish: cakes.first)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dish = widget.dish;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 320,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: dish.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) =>
                              Container(color: const Color(0xFFF3E3D3)),
                          errorWidget: (_, _, _) => Container(
                            color: const Color(0xFFF3E3D3),
                            child: const Icon(
                              Icons.restaurant,
                              color: AppColors.orange,
                              size: 48,
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: AppColors.charcoal,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
                      decoration: const BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _Tag(dish.category),
                              if (dish.minGuests > 1)
                                _Tag(
                                  'Flat price up to ${dish.minGuests} guests',
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            dish.name,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.charcoal,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dish.perPlateLabel,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.orange,
                            ),
                          ),
                          if (dish.isPackage && dish.minGuests > 1)
                            Text(
                              '${formatKes(dish.startingTotal)} covers up to ${dish.minGuests} guests, then ${formatKes(dish.price)} per extra guest',
                              style: const TextStyle(color: AppColors.grey),
                            ),
                          const SizedBox(height: 16),
                          const Text(
                            'About this dish',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dish.description,
                            style: const TextStyle(
                              color: AppColors.grey,
                              height: 1.5,
                            ),
                          ),
                          if (dish.includes.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            const Text(
                              "What's included",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final item in dish.includes)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle,
                                      size: 20,
                                      color: AppColors.success,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(item)),
                                  ],
                                ),
                              ),
                          ],
                          if (dish.addons.isNotEmpty || dish.isPackage) ...[
                            const SizedBox(height: 20),
                            const Text(
                              'Optional extras',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            for (final a in dish.addons)
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(a.name),
                                subtitle: Text(
                                  '+${formatKes(a.price)} per plate',
                                ),
                                value: _addons.contains(a.name),
                                onChanged: (on) => setState(() {
                                  if (on) {
                                    _addons.add(a.name);
                                  } else {
                                    _addons.remove(a.name);
                                  }
                                }),
                              ),
                            if (dish.isPackage)
                              Container(
                                margin: const EdgeInsets.only(top: 8),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.cake_outlined,
                                      color: AppColors.orange,
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Add a cake (optional)',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'Priced by the kilo',
                                            style: TextStyle(
                                              color: AppColors.grey,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    OutlinedButton(
                                      onPressed: _chooseCake,
                                      child: const Text('Choose'),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          const SizedBox(height: 22),
                          const Text(
                            'Number of guests',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          GuestsPicker(
                            value: _guests,
                            min: dish.minGuests,
                            onChanged: (v) => setState(() => _guests = v),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _summary,
                            style: const TextStyle(color: AppColors.grey),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: ElevatedButton(
                onPressed: _addToCart,
                child: Text(
                  'Add to cart  -  ${formatKes(_line.costFor(_guests))}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.orange,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
