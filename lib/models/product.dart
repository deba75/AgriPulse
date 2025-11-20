import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String farmerId;
  final String farmerName;
  final String name;
  final String category;
  final String description;
  final double quantity; // in kg
  final double pricePerKg;
  final String unit; // kg, ton, etc.
  final String location;
  final List<String> imageUrls;
  final bool isAvailable;
  final bool isOrganic;
  final DateTime harvestDate;
  final DateTime expiryDate;
  final String qualityGrade; // A, B, C
  final Map<String, dynamic> specifications; // additional specs
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.name,
    required this.category,
    required this.description,
    required this.quantity,
    required this.pricePerKg,
    required this.unit,
    required this.location,
    required this.imageUrls,
    required this.isAvailable,
    required this.isOrganic,
    required this.harvestDate,
    required this.expiryDate,
    required this.qualityGrade,
    required this.specifications,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      farmerId: data['farmerId'] ?? '',
      farmerName: data['farmerName'] ?? '',
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      quantity: (data['quantity'] ?? 0).toDouble(),
      pricePerKg: (data['pricePerKg'] ?? 0).toDouble(),
      unit: data['unit'] ?? 'kg',
      location: data['location'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      isAvailable: data['isAvailable'] ?? true,
      isOrganic: data['isOrganic'] ?? false,
      harvestDate: (data['harvestDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiryDate: (data['expiryDate'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 30)),
      qualityGrade: data['qualityGrade'] ?? 'A',
      specifications: Map<String, dynamic>.from(data['specifications'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'farmerId': farmerId,
      'farmerName': farmerName,
      'name': name,
      'category': category,
      'description': description,
      'quantity': quantity,
      'pricePerKg': pricePerKg,
      'unit': unit,
      'location': location,
      'imageUrls': imageUrls,
      'isAvailable': isAvailable,
      'isOrganic': isOrganic,
      'harvestDate': Timestamp.fromDate(harvestDate),
      'expiryDate': Timestamp.fromDate(expiryDate),
      'qualityGrade': qualityGrade,
      'specifications': specifications,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  double get totalValue => quantity * pricePerKg;
  
  bool get isExpired => DateTime.now().isAfter(expiryDate);
  
  bool get isExpiringSoon => !isExpired && 
      DateTime.now().add(const Duration(days: 7)).isAfter(expiryDate);

  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  Product copyWith({
    String? id,
    String? farmerId,
    String? farmerName,
    String? name,
    String? category,
    String? description,
    double? quantity,
    double? pricePerKg,
    String? unit,
    String? location,
    List<String>? imageUrls,
    bool? isAvailable,
    bool? isOrganic,
    DateTime? harvestDate,
    DateTime? expiryDate,
    String? qualityGrade,
    Map<String, dynamic>? specifications,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      farmerName: farmerName ?? this.farmerName,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      unit: unit ?? this.unit,
      location: location ?? this.location,
      imageUrls: imageUrls ?? this.imageUrls,
      isAvailable: isAvailable ?? this.isAvailable,
      isOrganic: isOrganic ?? this.isOrganic,
      harvestDate: harvestDate ?? this.harvestDate,
      expiryDate: expiryDate ?? this.expiryDate,
      qualityGrade: qualityGrade ?? this.qualityGrade,
      specifications: specifications ?? this.specifications,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, farmerId: $farmerId, quantity: $quantity, pricePerKg: $pricePerKg)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}