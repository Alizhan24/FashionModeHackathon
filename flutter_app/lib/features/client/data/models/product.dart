class Product {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? style;
  final String? color;
  final String? material;
  final List<String> sizes;
  final double price;
  final String? imageUrl;
  final bool isPreorder;

  Product({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.style,
    this.color,
    this.material,
    this.sizes = const [],
    required this.price,
    this.imageUrl,
    this.isPreorder = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      style: json['style'] as String?,
      color: json['color'] as String?,
      material: json['material'] as String?,
      sizes:
          (json['sizes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              [],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      isPreorder: json['is_preorder'] as bool? ?? false,
    );
  }
}
