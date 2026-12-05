class OrderItemModel {
  final String name;
  final int quantity;
  final double price;
  final String imageUrl;

  OrderItemModel({
    required this.name,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
        name: json['name'] ?? '',
        quantity: int.parse(json['quantity'].toString()),
        price: double.parse(json['price'].toString()),
        imageUrl: json['image_url'] ?? '',
      );
}

class OrderModel {
  final int id;
  final String eventDate;
  final String venue;
  final int guests;
  final double total;
  final String status;
  final String createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.eventDate,
    required this.venue,
    required this.guests,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: int.parse(json['id'].toString()),
        eventDate: json['event_date'] ?? '',
        venue: json['venue'] ?? '',
        guests: int.parse(json['guests'].toString()),
        total: double.parse(json['total'].toString()),
        status: json['status'] ?? 'pending',
        createdAt: json['created_at'] ?? '',
        items: ((json['items'] ?? []) as List)
            .map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>))
            .toList(),
      );
}