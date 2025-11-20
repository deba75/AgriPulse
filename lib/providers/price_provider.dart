import 'package:flutter/foundation.dart';
import '../models/crop_price.dart';
import '../services/firestore_service.dart';

class PriceProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<CropPrice> _prices = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedDivision;
  String? _selectedCropType;
  
  PriceProvider() {
    _initializeDummyData();
  }
  
  void _initializeDummyData() {
    _prices = [
      CropPrice(
        id: '1',
        cropType: 'Rice',
        division: 'Dhaka',
        district: 'Dhaka',
        price: 45.0,
        minPrice: 42.0,
        maxPrice: 48.0,
        unit: 'kg',
        marketName: 'Kawran Bazar',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 2)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
      CropPrice(
        id: '2',
        cropType: 'Wheat',
        division: 'Dhaka',
        district: 'Dhaka',
        price: 38.0,
        minPrice: 35.0,
        maxPrice: 40.0,
        unit: 'kg',
        marketName: 'Kawran Bazar',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 1)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
      CropPrice(
        id: '3',
        cropType: 'Potato',
        division: 'Dhaka',
        district: 'Manikganj',
        price: 25.0,
        minPrice: 22.0,
        maxPrice: 28.0,
        unit: 'kg',
        marketName: 'Manikganj Bazar',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 3)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
      CropPrice(
        id: '4',
        cropType: 'Onion',
        division: 'Chittagong',
        district: 'Chittagong',
        price: 55.0,
        minPrice: 50.0,
        maxPrice: 60.0,
        unit: 'kg',
        marketName: 'Khatunganj',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 4)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
      CropPrice(
        id: '5',
        cropType: 'Tomato',
        division: 'Sylhet',
        district: 'Sylhet',
        price: 65.0,
        minPrice: 60.0,
        maxPrice: 70.0,
        unit: 'kg',
        marketName: 'Sylhet Sadar Bazar',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 5)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
      CropPrice(
        id: '6',
        cropType: 'Corn',
        division: 'Rajshahi',
        district: 'Rajshahi',
        price: 32.0,
        minPrice: 30.0,
        maxPrice: 35.0,
        unit: 'kg',
        marketName: 'Rajshahi Bazar',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 6)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
      CropPrice(
        id: '7',
        cropType: 'Lentils',
        division: 'Khulna',
        district: 'Khulna',
        price: 120.0,
        minPrice: 115.0,
        maxPrice: 125.0,
        unit: 'kg',
        marketName: 'Khulna Sadar Bazar',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 7)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
      CropPrice(
        id: '8',
        cropType: 'Carrot',
        division: 'Rangpur',
        district: 'Rangpur',
        price: 42.0,
        minPrice: 38.0,
        maxPrice: 45.0,
        unit: 'kg',
        marketName: 'Rangpur Bazar',
        lastUpdated: DateTime.now().subtract(const Duration(hours: 8)),
        updatedBy: 'Market Admin',
        isAvailable: true,
      ),
    ];
  }
  
  List<CropPrice> get prices => _prices;
  List<CropPrice> get cropPrices => _prices; // Alias for backward compatibility
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedDivision => _selectedDivision;
  String? get selectedCropType => _selectedCropType;
  
  List<CropPrice> get availablePrices => _prices
      .where((price) => price.isAvailable)
      .toList();
  
  List<CropPrice> get outdatedPrices => _prices
      .where((price) => price.isOutdated)
      .toList();

  // Stream crop prices with filters
  void streamCropPrices({String? division, String? cropType}) {
    streamPrices(division: division, cropType: cropType);
  }

  void streamPrices({String? division, String? cropType}) {
    _selectedDivision = division;
    _selectedCropType = cropType;
    
    _firestoreService.getCropPricesStream(
      division: division,
      cropType: cropType,
    ).listen(
      (prices) {
        _prices = prices;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Update crop price
  Future<bool> updateCropPrice({
    required String cropType,
    required String division,
    required String district,
    required double price,
    required double minPrice,
    required double maxPrice,
    required String marketName,
    required String updatedBy,
    String unit = 'kg',
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final cropPrice = CropPrice(
        id: '', // Will be generated by Firestore
        cropType: cropType,
        division: division,
        district: district,
        price: price,
        minPrice: minPrice,
        maxPrice: maxPrice,
        unit: unit,
        marketName: marketName,
        lastUpdated: DateTime.now(),
        updatedBy: updatedBy,
        isAvailable: true,
      );

      await _firestoreService.updateCropPrice(cropPrice);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get price by crop type and location
  CropPrice? getPriceByLocation({
    required String cropType,
    required String division,
    String? district,
  }) {
    try {
      return _prices.firstWhere((price) =>
        price.cropType == cropType &&
        price.division == division &&
        (district == null || price.district == district)
      );
    } catch (e) {
      return null;
    }
  }

  // Get prices by division
  List<CropPrice> getPricesByDivision(String division) {
    return _prices.where((price) => price.division == division).toList();
  }

  // Get prices by crop type
  List<CropPrice> getPricesByCropType(String cropType) {
    return _prices.where((price) => price.cropType == cropType).toList();
  }

  // Get average price for crop type
  double getAveragePrice(String cropType) {
    final cropPrices = getPricesByCropType(cropType);
    if (cropPrices.isEmpty) return 0.0;
    
    final totalPrice = cropPrices.fold(0.0, (sum, price) => sum + price.price);
    return totalPrice / cropPrices.length;
  }

  // Get price range for crop type
  Map<String, double> getPriceRange(String cropType) {
    final cropPrices = getPricesByCropType(cropType);
    if (cropPrices.isEmpty) {
      return {'min': 0.0, 'max': 0.0};
    }
    
    final prices = cropPrices.map((p) => p.price).toList();
    return {
      'min': prices.reduce((a, b) => a < b ? a : b),
      'max': prices.reduce((a, b) => a > b ? a : b),
    };
  }

  // Get market prices comparison
  List<CropPrice> getMarketComparison({
    required String cropType,
    required String division,
  }) {
    return _prices
        .where((price) => 
          price.cropType == cropType && 
          price.division == division &&
          price.isAvailable
        )
        .toList()
      ..sort((a, b) => a.price.compareTo(b.price));
  }

  // Get price trend data (mock data - in real app, you'd store historical data)
  List<Map<String, dynamic>> getPriceTrend(String cropType) {
    // This is mock data - in a real app, you'd store and retrieve historical prices
    final currentPrices = getPricesByCropType(cropType);
    if (currentPrices.isEmpty) return [];
    
    final currentPrice = getAveragePrice(cropType);
    return [
      {'date': DateTime.now().subtract(const Duration(days: 30)), 'price': currentPrice * 0.9},
      {'date': DateTime.now().subtract(const Duration(days: 15)), 'price': currentPrice * 0.95},
      {'date': DateTime.now(), 'price': currentPrice},
    ];
  }

  // Search prices
  List<CropPrice> searchPrices(String query) {
    if (query.isEmpty) return _prices;
    
    final lowerQuery = query.toLowerCase();
    return _prices.where((price) =>
      price.cropType.toLowerCase().contains(lowerQuery) ||
      price.division.toLowerCase().contains(lowerQuery) ||
      price.district.toLowerCase().contains(lowerQuery) ||
      price.marketName.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  // Filter prices by division
  void setDivisionFilter(String? division) {
    _selectedDivision = division;
    streamPrices(division: division, cropType: _selectedCropType);
  }

  // Filter prices by crop type
  void setCropTypeFilter(String? cropType) {
    _selectedCropType = cropType;
    streamPrices(division: _selectedDivision, cropType: cropType);
  }

  // Clear filters
  void clearFilters() {
    _selectedDivision = null;
    _selectedCropType = null;
    streamPrices();
  }

  // Get price statistics
  Map<String, dynamic> getPriceStatistics() {
    if (_prices.isEmpty) {
      return {
        'totalPrices': 0,
        'availablePrices': 0,
        'outdatedPrices': 0,
        'averagePrice': 0.0,
        'divisionsCount': 0,
        'cropTypesCount': 0,
      };
    }

    final availablePrices = _prices.where((p) => p.isAvailable).toList();
    final outdatedPrices = _prices.where((p) => p.isOutdated).toList();
    final divisions = _prices.map((p) => p.division).toSet();
    final cropTypes = _prices.map((p) => p.cropType).toSet();
    final totalPrice = _prices.fold(0.0, (sum, price) => sum + price.price);

    return {
      'totalPrices': _prices.length,
      'availablePrices': availablePrices.length,
      'outdatedPrices': outdatedPrices.length,
      'averagePrice': totalPrice / _prices.length,
      'divisionsCount': divisions.length,
      'cropTypesCount': cropTypes.length,
    };
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}