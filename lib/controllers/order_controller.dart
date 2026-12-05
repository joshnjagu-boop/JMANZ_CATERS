import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../configs/app_constants.dart';
import '../models/order_model.dart';
import 'cart_controller.dart';

class OrderController extends ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _error;
  int? lastOrderId;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Returns null on success, or an error message.
  Future<String?> placeOrder({
    required int userId,
    required String eventDate,
    required String venue,
    required int guests,
    required List<CartItem> items,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstants.apiUrl}/create_order.php'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': userId,
              'event_date': eventDate,
              'venue': venue,
              'guests': guests,
              'items': items
                  .map((i) => {
                        'menu_item_id': i.dish.id,
                        'quantity': i.quantity,
                      })
                  .toList(),
            }),
          )
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true) {
        lastOrderId = int.parse(data['order']['id'].toString());
        return null;
      }
      return data['message'] ?? 'Could not place the order';
    } catch (e) {
      return 'Could not reach the server. Check your connection.';
    }
  }

  Future<void> loadOrders(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http
          .get(Uri.parse('${AppConstants.apiUrl}/my_orders.php?user_id=$userId'))
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true) {
        _orders = (data['orders'] as List)
            .map((j) => OrderModel.fromJson(j as Map<String, dynamic>))
            .toList();
      } else {
        _error = data['message'] ?? 'Could not load your orders';
      }
    } catch (e) {
      _error = 'Could not reach the server. Check your connection.';
    }

    _isLoading = false;
    notifyListeners();
  }
}