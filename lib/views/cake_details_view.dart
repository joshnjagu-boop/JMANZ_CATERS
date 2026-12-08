import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../configs/app_colors.dart';
import '../configs/app_constants.dart';
import '../configs/formatters.dart';
import '../controllers/cart_controller.dart';
import '../models/dish_model.dart';

class CakeDetailsView extends StatefulWidget {
  final DishModel dish;
  const CakeDetailsView({super.key, required this.dish});

  @override
  State<CakeDetailsView> createState() => _CakeDetailsViewState();
}

class _CakeDetailsViewState extends State<CakeDetailsView> {
  static const int _maxKg = 20;
  late int _kg;
  late String _layer;
  late String _flavour;

  @override
  void initState() {
    super.initState();
    final dish = widget.dish;
    final existing = context.read<CartController>().lineFor(dish.id);
    _kg = existing?.kg ?? 1;
    _layer =
        existing?.layer ??
        (dish.layers.isNotEmpty ? dish.layers.first.name : '');
    _flavour =
        existing?.flavour ??
        (dish.flavours.isNotEmpty ? dish.flavours.first : '');
  }

  CartLine get _line =>
      CartLine(widget.dish, kg: _kg, layer: _layer, flavour: _flavour);

  String _slug(String flavour) => flavour.toLowerCase().replaceAll(' ', '_');

  void _addToCart() {
    context.read<CartController>().addLine(_line);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$_kg kg $_flavour cake added to cart'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    Navigator.pop(context);
  }

  Widget _flavourTile(String flavour) {
    final selected = flavour == _flavour;
    return GestureDetector(
      onTap: () => setState(() => _flavour = flavour),
      child: Container(
        width: 104,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.orange : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
              child: SizedBox(
                width: 104,
                height: 76,
                child: CachedNetworkImage(
                  imageUrl:
                      '${AppConstants.baseUrl}/uploads/cake_${_slug(flavour)}.jpg',
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      Container(color: const Color(0xFFF3E3D3)),
                  errorWidget: (_, _, _) => Container(
                    color: const Color(0xFFF3E3D3),
                    child: const Icon(
                      Icons.cake_outlined,
                      color: AppColors.orange,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Text(
                flavour,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                  color: selected ? AppColors.orange : AppColors.charcoal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dish = widget.dish;
    final line = _line;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 300,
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
                              Icons.cake_outlined,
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Sold by the kilo',
                              style: TextStyle(
                                color: AppColors.orange,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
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
                            'From ${dish.perPlateLabel}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.orange,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            dish.description,
                            style: const TextStyle(
                              color: AppColors.grey,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Layers',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final l in dish.layers)
                                ChoiceChip(
                                  label: Text(
                                    l.price > 0
                                        ? '${l.name} (+${formatKes(l.price)} / kg)'
                                        : l.name,
                                  ),
                                  selected: _layer == l.name,
                                  showCheckmark: false,
                                  selectedColor: AppColors.orange,
                                  backgroundColor: Colors.white,
                                  side: BorderSide.none,
                                  labelStyle: TextStyle(
                                    color: _layer == l.name
                                        ? Colors.white
                                        : AppColors.charcoal,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _layer = l.name),
                                ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Flavour',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (final f in dish.flavours) _flavourTile(f),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'How many kilograms?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              IconButton.filledTonal(
                                icon: const Icon(Icons.remove),
                                onPressed: _kg > 1
                                    ? () => setState(() => _kg--)
                                    : null,
                              ),
                              SizedBox(
                                width: 84,
                                child: Center(
                                  child: Text(
                                    '$_kg kg',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton.filledTonal(
                                icon: const Icon(Icons.add),
                                onPressed: _kg < _maxKg
                                    ? () => setState(() => _kg++)
                                    : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Serves roughly ${_kg * 10} people.',
                            style: const TextStyle(color: AppColors.grey),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            '$_kg kg x ${formatKes(line.unitPrice)} = ${formatKes(line.costFor(0))}',
                            style: const TextStyle(
                              color: AppColors.charcoal,
                              fontWeight: FontWeight.w600,
                            ),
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
                child: Text('Add to cart  -  ${formatKes(line.costFor(0))}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
