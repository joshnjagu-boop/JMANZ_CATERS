import 'package:flutter/foundation.dart';
import '../models/dish_model.dart';

/// One selected item with its choices (extras, or kg/layer/flavour for cakes).
class CartLine {
  final DishModel dish;
  Set<String> addons;
  int kg;
  String layer;
  String flavour;

  CartLine(
    this.dish, {
    Set<String>? addons,
    this.kg = 1,
    String? layer,
    String? flavour,
  })  : addons = addons ?? <String>{},
        layer = layer ?? (dish.layers.isNotEmpty ? dish.layers.first.name : ''),
        flavour =
            flavour ?? (dish.flavours.isNotEmpty ? dish.flavours.first : '');

  double get _extrasPerPlate => dish.addons
      .where((a) => addons.contains(a.name))
      .fold<double>(0, (s, a) => s + a.price);

  double get _layerExtra => dish.layers
      .where((l) => l.name == layer)
      .fold<double>(0, (s, l) => s + l.price);

  /// Price of one plate (or one kg of cake) including the chosen options.
  double get unitPrice =>
      dish.isCake ? dish.price + _layerExtra : dish.price + _extrasPerPlate;

  /// Plate items are billed per guest (at least the dish minimum).
  /// Cakes are billed per kg and ignore the guest count.
  double costFor(int guests) {
    if (dish.isCake) return unitPrice * kg;
    final billed = guests < dish.minGuests ? dish.minGuests : guests;
    return unitPrice * billed;
  }

  String get optionsLabel =>
      dish.isCake ? '$kg kg, $layer, $flavour' : addons.join(', ');

  Map<String, dynamic> toOrderJson() => dish.isCake
      ? {'menu_item_id': dish.id, 'kg': kg, 'layer': layer, 'flavour': flavour}
      : {'menu_item_id': dish.id, 'addons': addons.toList()};
}

class CartController extends ChangeNotifier {
  static const int defaultGuests = 50;

  final Map<int, CartLine> _lines = {};
  int _guests = defaultGuests;

  List<CartLine> get lines => _lines.values.toList();
  bool get isEmpty => _lines.isEmpty;
  int get count => _lines.length;
  int get guests => _guests;
  CartLine? lineFor(int dishId) => _lines[dishId];

  bool get hasPlateItems => _lines.values.any((l) => !l.dish.isCake);

  /// Highest "billed as at least" guest count among the plate items.
  int get minGuests => _lines.values
      .where((l) => !l.dish.isCake)
      .fold<int>(1, (m, l) => l.dish.minGuests > m ? l.dish.minGuests : m);

  double get total =>
      _lines.values.fold<double>(0, (s, l) => s + l.costFor(_guests));

  List<Map<String, dynamic>> get orderItems =>
      lines.map((l) => l.toOrderJson()).toList();

  /// Quick add with default choices; keeps an existing line unchanged.
  void add(DishModel dish, {int? guests}) {
    _lines.putIfAbsent(dish.id, () => CartLine(dish));
    if (guests != null) _guests = guests;
    notifyListeners();
  }

  /// Add or replace a line that the customer configured.
  void addLine(CartLine line, {int? guests}) {
    _lines[line.dish.id] = line;
    if (guests != null) _guests = guests;
    notifyListeners();
  }

  void setGuests(int value) {
    _guests = value < 1 ? 1 : (value > 5000 ? 5000 : value);
    notifyListeners();
  }

  void remove(int dishId) {
    _lines.remove(dishId);
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    _guests = defaultGuests;
    notifyListeners();
  }
}
