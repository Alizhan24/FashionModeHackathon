class Order {
  final String id;
  final String clientId;
  final String productId;
  final String status;
  final DateTime? readyDate;
  final DateTime createdAt;
  final String? productName;
  final String? productImageUrl;
  final String? productCategory;
  final double? totalPrice;
  final bool isUrgent;
  final String? selectedSize;

  Order({
    required this.id,
    required this.clientId,
    required this.productId,
    required this.status,
    this.readyDate,
    required this.createdAt,
    this.productName,
    this.productImageUrl,
    this.productCategory,
    this.totalPrice,
    this.isUrgent = false,
    this.selectedSize,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      productId: json['product_id'] as String,
      status: json['status'] as String,
      readyDate: json['ready_date'] != null ? DateTime.parse(json['ready_date'] as String) : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      productName: json['product_name'] as String?,
      productImageUrl: json['product_image_url'] as String?,
      productCategory: json['product_category'] as String?,
      totalPrice: json['total_price'] != null ? (json['total_price'] as num).toDouble() : null,
      isUrgent: json['is_urgent'] as bool? ?? false,
      selectedSize: json['selected_size'] as String?,
    );
  }
}
