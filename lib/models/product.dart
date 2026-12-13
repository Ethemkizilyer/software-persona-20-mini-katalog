class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.image,
    required this.isFeatured,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final String image;
  final bool isFeatured;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String,
      isFeatured: json['isFeatured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'price': price,
        'image': image,
        'isFeatured': isFeatured,
      };

  String get formattedPrice =>
      '${price.toStringAsFixed(2).replaceAll('.', ',')} ₺';
}
