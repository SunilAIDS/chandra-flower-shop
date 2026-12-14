class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String sizeType;
  final String location;
  final String? imageUrl;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.sizeType,
    required this.location,
    this.imageUrl,
    this.category = 'other',
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: parseNum(json['price']),
      stock: json['stock'] ?? 0,
      sizeType: json['size_type'] ?? json['sizeType'] ?? 'small',
      location: json['location'] ?? 'salem',
      imageUrl: json['image_url'] ?? json['imageUrl'],
      category: json['category'] ?? 'other',
    );
  }

  static double parseNum(dynamic v) => (v is num) ? v.toDouble() : double.tryParse(v.toString()) ?? 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'sizeType': sizeType,
        'location': location,
        'imageUrl': imageUrl,
        'category': category,
      };
}

extension ProductX on Product {
  String get sizeLabel {
    switch (sizeType) {
      case 'big':
        return 'Big';
      case 'bulk':
        return 'Bulk';
      default:
        return 'Small';
    }
  }
}
