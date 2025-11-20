class OrderItem {
  final String productId;
  final String productName;
  final String category;
  final double quantity;
  final String unit;
  final double pricePerKg;
  final double totalPrice;
  final String? imageUrl;
  final String qualityGrade;
  final bool isOrganic;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.pricePerKg,
    required this.totalPrice,
    this.imageUrl,
    required this.qualityGrade,
    required this.isOrganic,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      category: data['category'] ?? '',
      quantity: (data['quantity'] ?? 0).toDouble(),
      unit: data['unit'] ?? 'kg',
      pricePerKg: (data['pricePerKg'] ?? 0).toDouble(),
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'],
      qualityGrade: data['qualityGrade'] ?? 'A',
      isOrganic: data['isOrganic'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'pricePerKg': pricePerKg,
      'totalPrice': totalPrice,
      'imageUrl': imageUrl,
      'qualityGrade': qualityGrade,
      'isOrganic': isOrganic,
    };
  }

  OrderItem copyWith({
    String? productId,
    String? productName,
    String? category,
    double? quantity,
    String? unit,
    double? pricePerKg,
    double? totalPrice,
    String? imageUrl,
    String? qualityGrade,
    bool? isOrganic,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      totalPrice: totalPrice ?? this.totalPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      qualityGrade: qualityGrade ?? this.qualityGrade,
      isOrganic: isOrganic ?? this.isOrganic,
    );
  }

  @override
  String toString() {
    return 'OrderItem(productId: $productId, productName: $productName, quantity: $quantity, totalPrice: $totalPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderItem &&
        other.productId == productId &&
        other.quantity == quantity;
  }

  @override
  int get hashCode => productId.hashCode ^ quantity.hashCode;
}