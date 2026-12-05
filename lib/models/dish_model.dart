import '../configs/app_constants.dart';

class DishModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String image;
  final bool isFeatured;

  DishModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    required this.isFeatured,
  });

  factory DishModel.fromJson(Map<String, dynamic> json) => DishModel(
        id: int.parse(json['id'].toString()),
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        price: double.parse(json['price'].toString()),
        category: json['category'] ?? '',
        image: json['image'] ?? '',
        isFeatured: json['is_featured'].toString() == '1',
      );

  String get imageUrl => '${AppConstants.baseUrl}/uploads/$image';

  String get priceLabel {
    final digits = price.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return 'KES $buffer';
  }
}