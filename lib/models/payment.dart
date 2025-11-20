import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  final String id;
  final String orderId;
  final String farmerId;
  final String farmerName;
  final String sellerId;
  final String sellerName;
  final double amount;
  final String method; // bKash, Nagad, Bank Transfer
  final String status; // pending, completed, failed
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? transactionId;
  final String? notes;

  Payment({
    required this.id,
    required this.orderId,
    required this.farmerId,
    required this.farmerName,
    required this.sellerId,
    required this.sellerName,
    required this.amount,
    required this.method,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.transactionId,
    this.notes,
  });

  // Convert from Firestore
  factory Payment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Payment(
      id: doc.id,
      orderId: data['orderId'] ?? '',
      farmerId: data['farmerId'] ?? '',
      farmerName: data['farmerName'] ?? '',
      sellerId: data['sellerId'] ?? '',
      sellerName: data['sellerName'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      method: data['method'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      transactionId: data['transactionId'],
      notes: data['notes'],
    );
  }

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'orderId': orderId,
      'farmerId': farmerId,
      'farmerName': farmerName,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'amount': amount,
      'method': method,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'transactionId': transactionId,
      'notes': notes,
    };
  }

  // Helper getters
  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';

  // Copy with method
  Payment copyWith({
    String? id,
    String? orderId,
    String? farmerId,
    String? farmerName,
    String? sellerId,
    String? sellerName,
    double? amount,
    String? method,
    String? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? transactionId,
    String? notes,
  }) {
    return Payment(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      farmerId: farmerId ?? this.farmerId,
      farmerName: farmerName ?? this.farmerName,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      transactionId: transactionId ?? this.transactionId,
      notes: notes ?? this.notes,
    );
  }
}