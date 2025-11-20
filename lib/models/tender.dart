import 'package:cloud_firestore/cloud_firestore.dart';

class Tender {
  final String id;
  final String farmerId;
  final String farmerName;
  final String cropType;
  final String description;
  final double quantity; // in kg
  final double pricePerKg;
  final String division;
  final String district;
  final DateTime harvestDate;
  final DateTime expiryDate;
  final bool isActive;
  final double remainingQuantity;
  final DateTime createdAt;
  final DateTime updatedAt;

  Tender({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.cropType,
    required this.description,
    required this.quantity,
    required this.pricePerKg,
    required this.division,
    required this.district,
    required this.harvestDate,
    required this.expiryDate,
    required this.isActive,
    required this.remainingQuantity,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Tender.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Tender(
      id: doc.id,
      farmerId: data['farmerId'] ?? '',
      farmerName: data['farmerName'] ?? '',
      cropType: data['cropType'] ?? '',
      description: data['description'] ?? '',
      quantity: (data['quantity'] ?? 0).toDouble(),
      pricePerKg: (data['pricePerKg'] ?? 0).toDouble(),
      division: data['division'] ?? '',
      district: data['district'] ?? '',
      harvestDate: (data['harvestDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiryDate: (data['expiryDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
      remainingQuantity: (data['remainingQuantity'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'farmerId': farmerId,
      'farmerName': farmerName,
      'cropType': cropType,
      'description': description,
      'quantity': quantity,
      'pricePerKg': pricePerKg,
      'division': division,
      'district': district,
      'harvestDate': Timestamp.fromDate(harvestDate),
      'expiryDate': Timestamp.fromDate(expiryDate),
      'isActive': isActive,
      'remainingQuantity': remainingQuantity,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  double get totalValue => quantity * pricePerKg;
  double get remainingValue => remainingQuantity * pricePerKg;
  bool get isExpired => DateTime.now().isAfter(expiryDate);
  bool get isAvailable => isActive && remainingQuantity > 0 && !isExpired;

  Tender copyWith({
    String? id,
    String? farmerId,
    String? farmerName,
    String? cropType,
    String? description,
    double? quantity,
    double? pricePerKg,
    String? division,
    String? district,
    DateTime? harvestDate,
    DateTime? expiryDate,
    bool? isActive,
    double? remainingQuantity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Tender(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      farmerName: farmerName ?? this.farmerName,
      cropType: cropType ?? this.cropType,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      division: division ?? this.division,
      district: district ?? this.district,
      harvestDate: harvestDate ?? this.harvestDate,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}