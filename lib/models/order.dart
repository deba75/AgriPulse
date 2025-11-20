import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_item.dart';

class Order {
  final String id;
  final String farmerId;
  final String sellerId;
  final String farmerName;
  final String sellerName;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final String? paymentIntentId;
  final String? deliveryAddress;
  final String? notes;
  final DateTime orderDate;
  final DateTime? paymentDate;
  final DateTime? deliveryDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Legacy fields for backward compatibility
  final String? tenderId;
  final String? cropType;
  final double? quantity;
  final double? pricePerKg;

  Order({
    required this.id,
    required this.farmerId,
    required this.sellerId,
    required this.farmerName,
    required this.sellerName,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.paymentIntentId,
    this.deliveryAddress,
    this.notes,
    required this.orderDate,
    this.paymentDate,
    this.deliveryDate,
    required this.createdAt,
    required this.updatedAt,
    // Legacy fields for backward compatibility
    this.tenderId,
    this.cropType,
    this.quantity,
    this.pricePerKg,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Handle both new format (with items) and legacy format (single product)
    List<OrderItem> items = [];
    
    if (data['items'] != null) {
      // New format with multiple items
      final itemsList = data['items'] as List<dynamic>;
      items = itemsList.map((item) => OrderItem.fromMap(item as Map<String, dynamic>)).toList();
    } else if (data['cropType'] != null) {
      // Legacy format with single product - convert to OrderItem
      items = [
        OrderItem(
          productId: data['productId'] ?? doc.id,
          productName: data['cropType'] ?? '',
          category: data['category'] ?? '',
          quantity: (data['quantity'] ?? 0).toDouble(),
          unit: 'kg',
          pricePerKg: (data['pricePerKg'] ?? 0).toDouble(),
          totalPrice: (data['totalAmount'] ?? 0).toDouble(),
          qualityGrade: 'A',
          isOrganic: false,
        ),
      ];
    }
    
    return Order(
      id: doc.id,
      farmerId: data['farmerId'] ?? '',
      sellerId: data['sellerId'] ?? '',
      farmerName: data['farmerName'] ?? '',
      sellerName: data['sellerName'] ?? '',
      items: items,
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      paymentIntentId: data['paymentIntentId'],
      deliveryAddress: data['deliveryAddress'],
      notes: data['notes'],
      orderDate: (data['orderDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paymentDate: (data['paymentDate'] as Timestamp?)?.toDate(),
      deliveryDate: (data['deliveryDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      // Legacy fields for backward compatibility
      tenderId: data['tenderId'],
      cropType: data['cropType'],
      quantity: data['quantity']?.toDouble(),
      pricePerKg: data['pricePerKg']?.toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'farmerId': farmerId,
      'sellerId': sellerId,
      'farmerName': farmerName,
      'sellerName': sellerName,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'paymentIntentId': paymentIntentId,
      'deliveryAddress': deliveryAddress,
      'notes': notes,
      'orderDate': Timestamp.fromDate(orderDate),
      'paymentDate': paymentDate != null ? Timestamp.fromDate(paymentDate!) : null,
      'deliveryDate': deliveryDate != null ? Timestamp.fromDate(deliveryDate!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      // Legacy fields for backward compatibility - only if single item
      if (items.length == 1) ...{
        'tenderId': tenderId,
        'cropType': items.first.productName,
        'quantity': items.first.quantity,
        'pricePerKg': items.first.pricePerKg,
        'productId': items.first.productId,
        'category': items.first.category,
      },
    };
  }

  bool get isPaid => status == 'paid' || status == 'shipped' || status == 'delivered';
  bool get isCompleted => status == 'delivered';
  bool get isCancelled => status == 'cancelled';

  Order copyWith({
    String? id,
    String? farmerId,
    String? sellerId,
    String? farmerName,
    String? sellerName,
    List<OrderItem>? items,
    double? totalAmount,
    String? status,
    String? paymentIntentId,
    String? deliveryAddress,
    String? notes,
    DateTime? orderDate,
    DateTime? paymentDate,
    DateTime? deliveryDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    // Legacy fields
    String? tenderId,
    String? cropType,
    double? quantity,
    double? pricePerKg,
  }) {
    return Order(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      sellerId: sellerId ?? this.sellerId,
      farmerName: farmerName ?? this.farmerName,
      sellerName: sellerName ?? this.sellerName,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      notes: notes ?? this.notes,
      orderDate: orderDate ?? this.orderDate,
      paymentDate: paymentDate ?? this.paymentDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      // Legacy fields
      tenderId: tenderId ?? this.tenderId,
      cropType: cropType ?? this.cropType,
      quantity: quantity ?? this.quantity,
      pricePerKg: pricePerKg ?? this.pricePerKg,
    );
  }

  // Helper getters for backward compatibility
  String get mainProductName => items.isNotEmpty ? items.first.productName : (cropType ?? '');
  double get mainQuantity => items.isNotEmpty ? items.first.quantity : (quantity ?? 0);
  String get itemsDescription {
    if (items.length == 1) {
      return '${items.first.productName} - ${items.first.quantity}${items.first.unit}';
    } else {
      return '${items.length} items - ${items.map((i) => i.productName).join(', ')}';
    }
  }
  
  int get totalItems => items.length;
  double get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);
}