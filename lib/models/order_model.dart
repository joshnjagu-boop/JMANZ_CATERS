class OrderItemModel {
  final String name;
  final String unit;
  final String options;
  final int quantity;
  final double price;
  final String imageUrl;

  OrderItemModel({
    required this.name,
    required this.unit,
    required this.options,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
        name: json['name'] ?? '',
        unit: (json['unit'] ?? 'plate').toString(),
        options: (json['options'] ?? '').toString(),
        quantity: int.parse(json['quantity'].toString()),
        price: double.parse(json['price'].toString()),
        imageUrl: json['image_url'] ?? '',
      );
}

class OrderModel {
  final int id;
  final String eventDate;
  final String venue;
  final String county;
  final int guests;
  final double total;
  final double transportFee;
  final String status;
  final String createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.eventDate,
    required this.venue,
    required this.county,
    required this.guests,
    required this.total,
    required this.transportFee,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: int.parse(json['id'].toString()),
        eventDate: json['event_date'] ?? '',
        venue: json['venue'] ?? '',
        county: json['county'] ?? 'Nairobi',
        guests: int.parse(json['guests'].toString()),
        total: double.parse(json['total'].toString()),
        transportFee:
            double.tryParse(json['transport_fee']?.toString() ?? '') ?? 0,
        status: json['status'] ?? 'pending',
        createdAt: json['created_at'] ?? '',
        items: ((json['items'] ?? []) as List)
            .map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>))
            .toList(),
      );
}
