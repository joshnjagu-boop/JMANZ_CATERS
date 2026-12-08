import '../configs/app_constants.dart';
import '../configs/formatters.dart';

/// A named option with a price, for example a cake layer or an extra.
class DishOption {
  final String name;
  final double price;
  const DishOption(this.name, this.price);
}

List<DishOption> _parseOptions(dynamic raw) {
  final out = <DishOption>[];
  for (final part in (raw ?? '').toString().split('|')) {
    final text = part.trim();
    if (text.isEmpty) continue;
    final bits = text.split(':');
    final price =
        bits.length > 1 ? (double.tryParse(bits[1].trim()) ?? 0.0) : 0.0;
    out.add(DishOption(bits.first.trim(), price));
  }
  return out;
}

List<String> _parseList(dynamic raw) => (raw ?? '')
    .toString()
    .split('|')
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty)
    .toList();

class DishModel {
  final int id;
  final String name;
  final String description;
  final double price; // per plate, or per kg for cakes
  final String category;
  final String image;
  final bool isFeatured;
  final int minGuests; // charged as at least this many guests
  final List<String> includes;
  final String unit; // 'plate' or 'kg'
  final List<DishOption> layers;
  final List<String> flavours;
  final List<DishOption> addons;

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
    required this.unit,
    required this.layers,
    required this.flavours,
    required this.addons,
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
        includes: _parseList(json['includes']),
        unit: (json['unit'] ?? 'plate').toString(),
        layers: _parseOptions(json['layers']),
        flavours: _parseList(json['flavours']),
        addons: _parseOptions(json['addons']),
      );

  String get imageUrl => '${AppConstants.baseUrl}/uploads/$image';

  bool get isCake => unit == 'kg';

  bool get isPackage => !isCake && (minGuests > 1 || includes.isNotEmpty);

  double get startingTotal => price * minGuests;

  double costFor(int guests) => price * (guests < minGuests ? minGuests : guests);

  String get priceLabel {
    if (isCake) return 'From ${formatKes(price)} / kg';
    if (isPackage) return 'From ${formatKes(startingTotal)}';
    return '${formatKes(price)} / plate';
  }

  String get perPlateLabel =>
      isCake ? '${formatKes(price)} per kg' : '${formatKes(price)} per plate';
}
