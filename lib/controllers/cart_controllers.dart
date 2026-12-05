import 'package:flutter/foundation.dart';

import '../models/dish_model.dart';

class CartItem {
  final DishModel dish;
  int quantity;
  CartItem(this.dish, this.quantity);

  double get subtotal => dish.price * quantity;
}

class CartController extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;

  int get count => _items.values.fold(0, (sum, i) => sum + i.quantity);
  double get total => _items.values.fold(0.0, (sum, i) => sum + i.subtotal);

  void add(DishModel dish, {int quantity = 1}) {
    if (_items.containsKey(dish.id)) {
      _items[dish.id]!.quantity += quantity;
    } else {
      _items[dish.id] = CartItem(dish, quantity);
    }
    notifyListeners();
  }

  void setQuantity(int dishId, int quantity) {
    if (quantity <= 0) {
      _items.remove(dishId);
    } else {
      _items[dishId]?.quantity = quantity;
    }
    notifyListeners();
  }

  void remove(int dishId) {
    _items.remove(dishId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
