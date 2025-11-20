import 'package:cloud_firestore/cloud_firestore.dart';

class CropPrice {
  final String id;
  final String cropType;
  final String division;
  final String district;
  final double price; // per kg
  final double minPrice;
  final double maxPrice;
  final String unit;
  final String marketName;
  final DateTime lastUpdated;
  final String updatedBy;
  final bool isAvailable;

  CropPrice({
    required this.id,
    required this.cropType,
    required this.division,
    required this.district,
    required this.price,
    required this.minPrice,
    required this.maxPrice,
    required this.unit,
    required this.marketName,
    required this.lastUpdated,
    required this.updatedBy,
    required this.isAvailable,
  });

  factory CropPrice.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CropPrice(
      id: doc.id,
      cropType: data['cropType'] ?? '',
      division: data['division'] ?? '',
      district: data['district'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      minPrice: (data['minPrice'] ?? 0).toDouble(),
      maxPrice: (data['maxPrice'] ?? 0).toDouble(),
      unit: data['unit'] ?? 'kg',
      marketName: data['marketName'] ?? '',
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedBy: data['updatedBy'] ?? '',
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'cropType': cropType,
      'division': division,
      'district': district,
      'price': price,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'unit': unit,
      'marketName': marketName,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
      'isAvailable': isAvailable,
    };
  }

  bool get isOutdated {
    final daysSinceUpdate = DateTime.now().difference(lastUpdated).inDays;
    return daysSinceUpdate > 7; // Consider outdated if not updated for 7 days
  }

  CropPrice copyWith({
    String? id,
    String? cropType,
    String? division,
    String? district,
    double? price,
    double? minPrice,
    double? maxPrice,
    String? unit,
    String? marketName,
    DateTime? lastUpdated,
    String? updatedBy,
    bool? isAvailable,
  }) {
    return CropPrice(
      id: id ?? this.id,
      cropType: cropType ?? this.cropType,
      division: division ?? this.division,
      district: district ?? this.district,
      price: price ?? this.price,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      unit: unit ?? this.unit,
      marketName: marketName ?? this.marketName,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}