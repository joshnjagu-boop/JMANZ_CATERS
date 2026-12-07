import '../configs/app_constants.dart';
import '../configs/formatters.dart';

class DishModel {
  final int id;
  final String name;
  final String description;
  final double price; // price PER PLATE (per guest)
  final String category;
  final String image;
  final bool isFeatured;
  final int minGuests; // charged as at least this many guests
  final List<String> includes;

  DishModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    required this.isFeatured,
    required this.minGuests,
    required this.includes,
  });

  factory DishModel.fromJson(Map<String, dynamic> json) => DishModel(
        id: int.parse(json['id'].toString()),
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        price: double.parse(json['price'].toString()),
        category: json['category'] ?? '',
        image: json['image'] ?? '',
        isFeatured: json['is_featured'].toString() == '1',
        minGuests: int.tryParse(json['min_guests']?.toString() ?? '') ?? 1,
        includes: (json['includes'] ?? '')
            .toString()
            .split('|')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      );

  String get imageUrl => '${AppConstants.baseUrl}/uploads/$image';

  bool get isPackage => minGuests > 1 || includes.isNotEmpty;

  /// The cheapest this item can cost (price per plate x minimum guests).
  double get startingTotal => price * minGuests;

  /// What this item costs for [guests] people. Below the minimum you still
  /// pay for the minimum (e.g. the wedding package is KES 30,000 up to 30 guests).
  double costFor(int guests) => price * (guests < minGuests ? minGuests : guests);

  /// Short label used on cards: "KES 250 / plate" or "From KES 30,000".
  String get priceLabel =>
      isPackage ? 'From ${formatKes(startingTotal)}' : '${formatKes(price)} / plate';

  String get perPlateLabel => '${formatKes(price)} per plate';
}
