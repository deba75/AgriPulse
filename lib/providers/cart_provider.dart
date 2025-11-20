import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/order_item.dart';

class CartItem {
  final Product product;
  double quantity;
  final String? notes;

  CartItem({
    required this.product,
    required this.quantity,
    this.notes,
  });

  double get totalPrice => product.pricePerKg * quantity;

  CartItem copyWith({
    Product? product,
    double? quantity,
    String? notes,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }

  OrderItem toOrderItem() {
    return OrderItem(
      productId: product.id,
      productName: product.name,
      category: product.category,
      quantity: quantity,
      unit: product.unit,
      pricePerKg: product.pricePerKg,
      totalPrice: totalPrice,
      imageUrl: product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
      qualityGrade: product.qualityGrade,
      isOrganic: product.isOrganic,
    );
  }
}

class CartProvider with ChangeNotifier {
  // Map of farmerId to list of cart items
  final Map<String, List<CartItem>> _cartsByFarmer = {};
  String? _error;

  Map<String, List<CartItem>> get cartsByFarmer => _cartsByFarmer;
  String? get error => _error;

  // Get all farmers with items in cart
  List<String> get farmerIds => _cartsByFarmer.keys.toList();

  // Get total number of items in cart across all farmers
  int get totalItemCount {
    return _cartsByFarmer.values.fold(0, (sum, items) => sum + items.length);
  }

  // Get total amount across all farmers
  double get totalAmount {
    double total = 0;
    for (final items in _cartsByFarmer.values) {
      total += items.fold(0, (sum, item) => sum + item.totalPrice);
    }
    return total;
  }

  // Get items for a specific farmer
  List<CartItem> getCartItems(String farmerId) {
    return _cartsByFarmer[farmerId] ?? [];
  }

  // Get total amount for a specific farmer
  double getFarmerTotal(String farmerId) {
    final items = getCartItems(farmerId);
    return items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  // Get item count for a specific farmer
  int getFarmerItemCount(String farmerId) {
    return getCartItems(farmerId).length;
  }

  // Add product to cart
  void addToCart(Product product, double quantity, {String? notes}) {
    try {
      _error = null;
      
      // Check if enough quantity is available
      if (quantity > product.quantity) {
        _error = 'Not enough stock available. Available: ${product.quantity} ${product.unit}';
        notifyListeners();
        return;
      }

      final farmerId = product.farmerId;
      
      // Initialize farmer's cart if it doesn't exist
      if (!_cartsByFarmer.containsKey(farmerId)) {
        _cartsByFarmer[farmerId] = [];
      }

      // Check if product already exists in cart
      final existingItemIndex = _cartsByFarmer[farmerId]!
          .indexWhere((item) => item.product.id == product.id);

      if (existingItemIndex != -1) {
        // Update existing item quantity
        final existingItem = _cartsByFarmer[farmerId]![existingItemIndex];
        final newQuantity = existingItem.quantity + quantity;
        
        if (newQuantity > product.quantity) {
          _error = 'Cannot add more. Available: ${product.quantity} ${product.unit}, Already in cart: ${existingItem.quantity} ${product.unit}';
          notifyListeners();
          return;
        }
        
        _cartsByFarmer[farmerId]![existingItemIndex] = existingItem.copyWith(
          quantity: newQuantity,
          notes: notes ?? existingItem.notes,
        );
      } else {
        // Add new item
        _cartsByFarmer[farmerId]!.add(CartItem(
          product: product,
          quantity: quantity,
          notes: notes,
        ));
      }

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Update item quantity
  void updateQuantity(String farmerId, String productId, double quantity) {
    try {
      _error = null;
      
      if (!_cartsByFarmer.containsKey(farmerId)) return;

      final itemIndex = _cartsByFarmer[farmerId]!
          .indexWhere((item) => item.product.id == productId);

      if (itemIndex != -1) {
        final item = _cartsByFarmer[farmerId]![itemIndex];
        
        if (quantity <= 0) {
          removeFromCart(farmerId, productId);
          return;
        }

        if (quantity > item.product.quantity) {
          _error = 'Not enough stock available. Available: ${item.product.quantity} ${item.product.unit}';
          notifyListeners();
          return;
        }

        _cartsByFarmer[farmerId]![itemIndex] = item.copyWith(quantity: quantity);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Remove item from cart
  void removeFromCart(String farmerId, String productId) {
    if (!_cartsByFarmer.containsKey(farmerId)) return;

    _cartsByFarmer[farmerId]!.removeWhere((item) => item.product.id == productId);
    
    // Remove farmer's cart if empty
    if (_cartsByFarmer[farmerId]!.isEmpty) {
      _cartsByFarmer.remove(farmerId);
    }

    notifyListeners();
  }

  // Clear cart for a specific farmer
  void clearFarmerCart(String farmerId) {
    _cartsByFarmer.remove(farmerId);
    notifyListeners();
  }

  // Clear all carts
  void clearAllCarts() {
    _cartsByFarmer.clear();
    notifyListeners();
  }

  // Check if product is in cart
  bool isInCart(String farmerId, String productId) {
    if (!_cartsByFarmer.containsKey(farmerId)) return false;
    return _cartsByFarmer[farmerId]!.any((item) => item.product.id == productId);
  }

  // Get cart item for a product
  CartItem? getCartItem(String farmerId, String productId) {
    if (!_cartsByFarmer.containsKey(farmerId)) return null;
    try {
      return _cartsByFarmer[farmerId]!
          .firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}