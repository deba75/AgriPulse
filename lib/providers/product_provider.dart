import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Product> _products = [];
  List<Product> _farmerProducts = [];
  bool _isLoading = false;
  String? _error;
  
  List<Product> get products => _products;
  List<Product> get farmerProducts => _farmerProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<Product> get availableProducts => _products
      .where((product) => product.isAvailable && !product.isExpired)
      .toList();
  
  List<Product> get organicProducts => _products
      .where((product) => product.isOrganic && product.isAvailable && !product.isExpired)
      .toList();

  // Get all products for sellers to browse
  Future<void> fetchAllProducts() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      QuerySnapshot snapshot;
      try {
        // Try with orderBy first
        snapshot = await _firestore
            .collection('products')
            .where('isAvailable', isEqualTo: true)
            .orderBy('createdAt', descending: true)
            .get();
      } catch (e) {
        // If orderBy fails due to missing index, try without orderBy
        print('Falling back to query without orderBy: $e');
        snapshot = await _firestore
            .collection('products')
            .where('isAvailable', isEqualTo: true)
            .get();
      }

      _products = snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();

      // Sort manually if no orderBy was used
      _products.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    } catch (e) {
      print('Error fetching products: $e');
      if (e.toString().contains('requires an index')) {
        _error = 'Database setup required. Please check Firebase configuration.';
      } else {
        _error = e.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get products by farmer
  Future<void> fetchFarmerProducts(String farmerId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      QuerySnapshot snapshot;
      try {
        // Try with orderBy first
        snapshot = await _firestore
            .collection('products')
            .where('farmerId', isEqualTo: farmerId)
            .orderBy('createdAt', descending: true)
            .get();
      } catch (e) {
        // If orderBy fails due to missing index, try without orderBy
        print('Falling back to query without orderBy: $e');
        snapshot = await _firestore
            .collection('products')
            .where('farmerId', isEqualTo: farmerId)
            .get();
      }

      _farmerProducts = snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();

      // Sort manually if no orderBy was used
      _farmerProducts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    } catch (e) {
      print('Error fetching farmer products: $e');
      if (e.toString().contains('requires an index')) {
        _error = 'Database setup required. Please check Firebase configuration.';
      } else {
        _error = e.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stream all products (real-time updates)
  void streamAllProducts() {
    // Try with orderBy first, fallback to without orderBy if index is missing
    _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            _products = snapshot.docs
                .map((doc) => Product.fromFirestore(doc))
                .toList();
            _error = null;
            _isLoading = false;
            notifyListeners();
          },
          onError: (error) {
            print('Error with ordered query, trying fallback: $error');
            // Fallback to query without orderBy
            _streamAllProductsFallback();
          },
        );
  }

  // Fallback method without orderBy
  void _streamAllProductsFallback() {
    _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .listen(
          (snapshot) {
            _products = snapshot.docs
                .map((doc) => Product.fromFirestore(doc))
                .toList();
            
            // Sort manually since we can't use orderBy
            _products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            
            _error = null;
            _isLoading = false;
            notifyListeners();
          },
          onError: (error) {
            print('Error streaming products (fallback): $error');
            _error = 'Failed to load products: ${error.toString()}';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  // Stream farmer products (real-time updates)
  void streamFarmerProducts(String farmerId) {
    // Try with orderBy first, fallback to without orderBy if index is missing
    _firestore
        .collection('products')
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            _farmerProducts = snapshot.docs
                .map((doc) => Product.fromFirestore(doc))
                .toList();
            _error = null;
            _isLoading = false;
            notifyListeners();
          },
          onError: (error) {
            print('Error with ordered farmer query, trying fallback: $error');
            // Fallback to query without orderBy
            _streamFarmerProductsFallback(farmerId);
          },
        );
  }

  // Fallback method for farmer products without orderBy
  void _streamFarmerProductsFallback(String farmerId) {
    _firestore
        .collection('products')
        .where('farmerId', isEqualTo: farmerId)
        .snapshots()
        .listen(
          (snapshot) {
            _farmerProducts = snapshot.docs
                .map((doc) => Product.fromFirestore(doc))
                .toList();
            
            // Sort manually since we can't use orderBy
            _farmerProducts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            
            _error = null;
            _isLoading = false;
            notifyListeners();
          },
          onError: (error) {
            print('Error streaming farmer products (fallback): $error');
            _error = 'Failed to load products: ${error.toString()}';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  // Add new product (for farmers)
  Future<String?> addProduct({
    required String farmerId,
    required String farmerName,
    required String name,
    required String category,
    required String description,
    required double quantity,
    required double pricePerKg,
    required String location,
    String unit = 'kg',
    List<String> imageUrls = const [],
    bool isOrganic = false,
    DateTime? harvestDate,
    DateTime? expiryDate,
    String qualityGrade = 'A',
    Map<String, dynamic> specifications = const {},
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final now = DateTime.now();
      final product = Product(
        id: '', // Will be set by Firestore
        farmerId: farmerId,
        farmerName: farmerName,
        name: name,
        category: category,
        description: description,
        quantity: quantity,
        pricePerKg: pricePerKg,
        unit: unit,
        location: location,
        imageUrls: imageUrls,
        isAvailable: true,
        isOrganic: isOrganic,
        harvestDate: harvestDate ?? now,
        expiryDate: expiryDate ?? now.add(const Duration(days: 30)),
        qualityGrade: qualityGrade,
        specifications: specifications,
        createdAt: now,
        updatedAt: now,
      );

      final DocumentReference docRef = await _firestore
          .collection('products')
          .add(product.toFirestore());

      return docRef.id;

    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update product
  Future<bool> updateProduct(String productId, Map<String, dynamic> updates) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      updates['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('products')
          .doc(productId)
          .update(updates);

      return true;

    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete product
  Future<bool> deleteProduct(String productId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firestore
          .collection('products')
          .doc(productId)
          .delete();

      return true;

    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update product availability
  Future<bool> updateProductAvailability(String productId, bool isAvailable) async {
    return updateProduct(productId, {'isAvailable': isAvailable});
  }

  // Update product quantity (when sold)
  Future<bool> updateProductQuantity(String productId, double newQuantity) async {
    // If quantity is 0 or less, delete the product automatically
    if (newQuantity <= 0) {
      return await deleteProduct(productId);
    }
    
    final updates = {
      'quantity': newQuantity,
      'isAvailable': newQuantity > 0,
    };
    return updateProduct(productId, updates);
  }

  // Restore product quantities (when order is cancelled)
  Future<bool> restoreProductQuantities(List<Map<String, dynamic>> orderItems) async {
    try {
      for (final item in orderItems) {
        final productId = item['productId'] as String;
        final quantityToRestore = (item['quantity'] as num).toDouble();
        
        // Get current product
        final productDoc = await _firestore.collection('products').doc(productId).get();
        if (productDoc.exists) {
          final currentProduct = Product.fromFirestore(productDoc);
          final newQuantity = currentProduct.quantity + quantityToRestore;
          
          // Update product quantity (won't delete since we're adding quantity)
          final updates = {
            'quantity': newQuantity,
            'isAvailable': newQuantity > 0,
          };
          await updateProduct(productId, updates);
        }
        // Note: If product doesn't exist (was deleted due to 0 quantity), 
        // we can't restore it as we don't have the original product data
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  // Search products
  List<Product> searchProducts(String query) {
    if (query.isEmpty) return availableProducts;
    
    final lowercaseQuery = query.toLowerCase();
    return availableProducts.where((product) {
      return product.name.toLowerCase().contains(lowercaseQuery) ||
             product.category.toLowerCase().contains(lowercaseQuery) ||
             product.description.toLowerCase().contains(lowercaseQuery) ||
             product.farmerName.toLowerCase().contains(lowercaseQuery) ||
             product.location.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Filter products by category
  List<Product> getProductsByCategory(String category) {
    return availableProducts
        .where((product) => product.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  // Filter products by price range
  List<Product> getProductsByPriceRange(double minPrice, double maxPrice) {
    return availableProducts
        .where((product) => product.pricePerKg >= minPrice && product.pricePerKg <= maxPrice)
        .toList();
  }

  // Get products by farmer
  List<Product> getProductsByFarmer(String farmerId) {
    return _products
        .where((product) => product.farmerId == farmerId)
        .toList();
  }

  // Clean up products with zero quantity (delete them automatically)
  Future<void> cleanupUnavailableProducts({String? farmerId}) async {
    try {
      Query query = _firestore.collection('products');
      
      // If farmerId is provided, only cleanup that farmer's products
      if (farmerId != null) {
        query = query.where('farmerId', isEqualTo: farmerId);
      }
      
      // Get products with quantity 0 or less
      query = query.where('quantity', isLessThanOrEqualTo: 0);
      
      final snapshot = await query.get();
      
      // Delete each product with 0 quantity
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
      
      print('Cleaned up ${snapshot.docs.length} unavailable products');
      
    } catch (e) {
      print('Error cleaning up products: $e');
      // Don't set _error here as this is a background operation
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Create order from cart items (multiple products from same farmer)
  Future<String?> createOrderFromCart(
    String farmerId,
    String farmerName,
    String sellerId,
    String sellerName,
    List<Map<String, dynamic>> cartItems, // {productId, quantity, notes}
    String? deliveryAddress,
    String? notes,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      List<Map<String, dynamic>> orderItems = [];
      double totalAmount = 0;
      List<String> productUpdates = [];

      // Process each cart item
      for (final cartItem in cartItems) {
        final productId = cartItem['productId'] as String;
        final quantity = cartItem['quantity'] as double;
        
        // Get product details
        final productDoc = await _firestore.collection('products').doc(productId).get();
        if (!productDoc.exists) {
          _error = 'Product $productId not found';
          return null;
        }

        final product = Product.fromFirestore(productDoc);
        
        // Check if enough quantity is available
        if (product.quantity < quantity) {
          _error = 'Not enough quantity available for ${product.name}. Available: ${product.quantity} ${product.unit}';
          return null;
        }

        final itemTotal = quantity * product.pricePerKg;
        totalAmount += itemTotal;

        // Add to order items
        orderItems.add({
          'productId': productId,
          'productName': product.name,
          'category': product.category,
          'quantity': quantity,
          'unit': product.unit,
          'pricePerKg': product.pricePerKg,
          'totalPrice': itemTotal,
          'imageUrl': product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
          'qualityGrade': product.qualityGrade,
          'isOrganic': product.isOrganic,
        });

        productUpdates.add(productId);
      }

      // Create order in orders collection
      final order = {
        'farmerId': farmerId,
        'farmerName': farmerName,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'items': orderItems,
        'totalAmount': totalAmount,
        'status': 'pending',
        'deliveryAddress': deliveryAddress,
        'notes': notes,
        'orderDate': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        // Legacy fields for backward compatibility (use first item if single item)
        if (orderItems.length == 1) ...{
          'productId': orderItems.first['productId'],
          'cropType': orderItems.first['productName'],
          'category': orderItems.first['category'],
          'quantity': orderItems.first['quantity'],
          'pricePerKg': orderItems.first['pricePerKg'],
        },
      };

      final orderRef = await _firestore.collection('orders').add(order);

      // Update product quantities
      for (int i = 0; i < productUpdates.length; i++) {
        final productId = productUpdates[i];
        final quantity = cartItems[i]['quantity'] as double;
        
        final productDoc = await _firestore.collection('products').doc(productId).get();
        final product = Product.fromFirestore(productDoc);
        final newQuantity = product.quantity - quantity;
        
        await updateProductQuantity(productId, newQuantity);
      }

      return orderRef.id;

    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Legacy method for single product purchase (backward compatibility)
  Future<String?> purchaseProduct({
    required String productId,
    required String sellerId,
    required String sellerName,
    required double purchaseQuantity,
    String? deliveryAddress,
    String? notes,
  }) async {
    // Get product to determine farmer
    final productDoc = await _firestore.collection('products').doc(productId).get();
    if (!productDoc.exists) {
      _error = 'Product not found';
      return null;
    }
    
    final product = Product.fromFirestore(productDoc);
    
    // Use the new multi-item method with single item
    return createOrderFromCart(
      product.farmerId,
      product.farmerName,
      sellerId,
      sellerName,
      [{'productId': productId, 'quantity': purchaseQuantity, 'notes': notes}],
      deliveryAddress,
      notes,
    );
  }
}