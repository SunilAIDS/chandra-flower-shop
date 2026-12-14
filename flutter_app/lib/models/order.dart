double _money(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

class OrderItem {
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final String? imageUrl;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? json['product_id'] ?? 0,
      productName: json['productName'] ?? json['product_name'] ?? '',
      price: _money(json['price']),
      quantity: json['quantity'] ?? 1,
      imageUrl: json['imageUrl'] ?? json['image_url'],
    );
  }
}

class Order {
  final int id;
  final double totalAmount;
  final String status;
  final String location;
  final DateTime createdAt;
  final List<OrderItem> items;
  final String? customerName;

  Order({
    required this.id,
    required this.totalAmount,
    required this.status,
    required this.location,
    required this.createdAt,
    required this.items,
    this.customerName,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? 0,
      totalAmount: _money(json['totalAmount'] ?? json['total_amount']),
      status: json['status'] ?? 'pending',
      location: json['location'] ?? 'salem',
      createdAt: DateTime.tryParse(json['createdAt'] ?? json['created_at'] ?? '') ?? DateTime.now(),
      items: (json['items'] ?? [])
            .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      customerName: json['customerName'] ?? json['customer_name'],
    );
  }
}
