import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../configs/app_constants.dart';
import '../models/dish_model.dart';

class DishController extends ChangeNotifier {
  static const _categoryOrder = [
    'Starters',
    'Mains',
    'Desserts',
    'Drinks',
    'Packages',
  ];

  List<DishModel> _dishes = [];
  bool _isLoading = false;
  String? _error;
  String _category = 'All';
  String _query = '';

  List<DishModel> get all => _dishes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _category;
  bool get isFiltering => _category != 'All' || _query.isNotEmpty;

  List<String> get categories {
    final found = _dishes.map((d) => d.category).toSet().toList();
    found.sort((a, b) {
      final ia = _categoryOrder.indexOf(a);
      final ib = _categoryOrder.indexOf(b);
      return (ia == -1 ? 99 : ia).compareTo(ib == -1 ? 99 : ib);
    });
    return ['All', ...found];
  }

  List<DishModel> get featured => _dishes.where((d) => d.isFeatured).toList();

  List<DishModel> get filtered {
    final q = _query.toLowerCase();
    return _dishes.where((d) {
      final matchesCategory = _category == 'All' || d.category == _category;
      final matchesQuery =
          q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void selectCategory(String category) {
    _category = category;
    notifyListeners();
  }

  void search(String query) {
    _query = query.trim();
    notifyListeners();
  }

  Future<void> loadDishes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http
          .get(Uri.parse('${AppConstants.apiUrl}/menu.php'))
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true) {
        _dishes = (data['items'] as List)
            .map((j) => DishModel.fromJson(j as Map<String, dynamic>))
            .toList();
      } else {
        _error = data['message'] ?? 'Could not load the menu';
      }
    } catch (e) {
      _error = 'Could not reach the server. Check your connection.';
    }

    _isLoading = false;
    notifyListeners();
  }
}
