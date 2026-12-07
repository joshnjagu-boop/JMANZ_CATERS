import 'package:flutter/foundation.dart';
import '../models/dish_model.dart';

/// The cart holds the selected dishes and ONE guest count.
/// Each dish costs price x max(guests, its minimum guests).
class CartController extends ChangeNotifier {
  static const int defaultGuests = 50;

  final Map<int, DishModel> _dishes = {};
  int _guests = defaultGuests;

  List<DishModel> get items => _dishes.values.toList();
  bool get isEmpty => _dishes.isEmpty;
  int get count => _dishes.length;
  int get guests => _guests;

  /// The highest "charged as at least" guest count among the selected dishes.
  int get minGuests =>
      _dishes.values.fold(1, (m, d) => d.minGuests > m ? d.minGuests : m);

  /// Any guest count is allowed; items with a minimum are billed at that minimum.
  bool get guestsValid => true;

  double get perPlate => _dishes.values.fold(0.0, (s, d) => s + d.price);
  double get total =>
      _dishes.values.fold(0.0, (s, d) => s + d.costFor(_guests));

  void add(DishModel dish, {int? guests}) {
    _dishes[dish.id] = dish;
    if (guests != null) _guests = guests;
    notifyListeners();
  }

  void setGuests(int value) {
    _guests = value < 1 ? 1 : (value > 5000 ? 5000 : value);
    notifyListeners();
  }

  void remove(int dishId) {
    _dishes.remove(dishId);
    notifyListeners();
  }

  void clear() {
    _dishes.clear();
    _guests = defaultGuests;
    notifyListeners();
  }
}
