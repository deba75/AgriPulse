import 'package:flutter/foundation.dart';
import '../models/tender.dart';
import '../services/firestore_service.dart';

class TenderProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<Tender> _tenders = [];
  List<Tender> _userTenders = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedDivision;
  String? _selectedCropType;
  
  List<Tender> get tenders => _tenders;
  List<Tender> get userTenders => _userTenders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedDivision => _selectedDivision;
  String? get selectedCropType => _selectedCropType;
  
  List<Tender> get activeTenders => _tenders
      .where((tender) => tender.isAvailable)
      .toList();
  
  List<Tender> get expiredTenders => _tenders
      .where((tender) => tender.isExpired)
      .toList();

  // Stream tenders with filters
  void streamTenders({String? division, String? cropType}) {
    _selectedDivision = division;
    _selectedCropType = cropType;
    
    _firestoreService.getTendersStream(
      division: division,
      cropType: cropType,
    ).listen(
      (tenders) {
        _tenders = tenders;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Stream user tenders
  void streamUserTenders(String farmerId) {
    _firestoreService.getTendersByFarmerStream(farmerId).listen(
      (tenders) {
        _userTenders = tenders;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Get tenders by farmer
  Future<void> loadFarmerTenders(String farmerId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _userTenders = await _firestoreService.getTendersByFarmer(farmerId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create tender
  Future<bool> createTender({
    required String farmerId,
    required String farmerName,
    required String cropType,
    required String description,
    required double quantity,
    required double pricePerKg,
    required String division,
    required String district,
    required DateTime harvestDate,
    required DateTime expiryDate,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final tender = Tender(
        id: '', // Will be set by Firestore
        farmerId: farmerId,
        farmerName: farmerName,
        cropType: cropType,
        description: description,
        quantity: quantity,
        pricePerKg: pricePerKg,
        division: division,
        district: district,
        harvestDate: harvestDate,
        expiryDate: expiryDate,
        isActive: true,
        remainingQuantity: quantity,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestoreService.createTender(tender);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update tender
  Future<bool> updateTender(Tender tender) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firestoreService.updateTender(
        tender.copyWith(updatedAt: DateTime.now()),
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Deactivate tender
  Future<bool> deactivateTender(String tenderId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final tender = _tenders.firstWhere((t) => t.id == tenderId);
      await _firestoreService.updateTender(
        tender.copyWith(
          isActive: false,
          updatedAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete tender
  Future<bool> deleteTender(String tenderId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firestoreService.deleteTender(tenderId);
      _userTenders.removeWhere((tender) => tender.id == tenderId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update tender quantity after order
  Future<bool> updateTenderQuantity(String tenderId, double orderedQuantity) async {
    try {
      final tender = _tenders.firstWhere((t) => t.id == tenderId);
      final newRemainingQuantity = tender.remainingQuantity - orderedQuantity;
      
      await _firestoreService.updateTender(
        tender.copyWith(
          remainingQuantity: newRemainingQuantity,
          isActive: newRemainingQuantity > 0,
          updatedAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  // Search tenders
  List<Tender> searchTenders(String query) {
    if (query.isEmpty) return _tenders;
    
    final lowerQuery = query.toLowerCase();
    return _tenders.where((tender) =>
      tender.cropType.toLowerCase().contains(lowerQuery) ||
      tender.description.toLowerCase().contains(lowerQuery) ||
      tender.farmerName.toLowerCase().contains(lowerQuery) ||
      tender.division.toLowerCase().contains(lowerQuery) ||
      tender.district.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  // Filter tenders by division
  void setDivisionFilter(String? division) {
    _selectedDivision = division;
    streamTenders(division: division, cropType: _selectedCropType);
  }

  // Filter tenders by crop type
  void setCropTypeFilter(String? cropType) {
    _selectedCropType = cropType;
    streamTenders(division: _selectedDivision, cropType: cropType);
  }

  // Clear filters
  void clearFilters() {
    _selectedDivision = null;
    _selectedCropType = null;
    streamTenders();
  }

  // Get tender by ID
  Tender? getTenderById(String tenderId) {
    try {
      return _tenders.firstWhere((tender) => tender.id == tenderId);
    } catch (e) {
      return null;
    }
  }

  // Get tenders by division
  List<Tender> getTendersByDivision(String division) {
    return _tenders.where((tender) => tender.division == division).toList();
  }

  // Get tenders by crop type
  List<Tender> getTendersByCropType(String cropType) {
    return _tenders.where((tender) => tender.cropType == cropType).toList();
  }

  // Filter methods for seller dashboard
  void filterByDivision(String? division) {
    setDivisionFilter(division);
  }

  void filterByCropType(String? cropType) {
    setCropTypeFilter(cropType);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}