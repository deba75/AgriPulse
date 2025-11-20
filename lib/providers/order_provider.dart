import 'package:flutter/foundation.dart';
import '../models/order.dart' as order_model;
import '../services/firestore_service.dart';
import '../utils/constants.dart';

class OrderProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<order_model.Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  
  List<order_model.Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<order_model.Order> get pendingOrders => _orders
      .where((order) => order.status == AppConstants.orderStatusPending)
      .toList();
  
  List<order_model.Order> get paidOrders => _orders
      .where((order) => order.isPaid)
      .toList();
  
  List<order_model.Order> get completedOrders => _orders
      .where((order) => order.isCompleted)
      .toList();

  // Stream orders for user
  void streamUserOrders(String userId, String userRole) {
    _firestoreService.getOrdersStream(
      userId: userId,
      userRole: userRole,
    ).listen(
      (orders) {
        _orders = orders;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Stream orders for seller
  void streamSellerOrders(String sellerId) {
    streamUserOrders(sellerId, AppConstants.roleSeller);
  }

  // Stream orders for farmer
  void streamFarmerOrders(String farmerId) {
    streamUserOrders(farmerId, AppConstants.roleFarmer);
  }

  // Stream all orders (for admin)
  void streamAllOrders() {
    _firestoreService.getOrdersStream().listen(
      (orders) {
        _orders = orders;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }



  // Update order status
  Future<bool> updateOrderStatus({
    required String orderId,
    required String status,
    String? paymentIntentId,
    DateTime? paymentDate,
    DateTime? deliveryDate,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final order = _orders.firstWhere((o) => o.id == orderId);
      final updatedOrder = order.copyWith(
        status: status,
        paymentIntentId: paymentIntentId ?? order.paymentIntentId,
        paymentDate: paymentDate ?? order.paymentDate,
        deliveryDate: deliveryDate ?? order.deliveryDate,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.updateOrder(updatedOrder);
      
      // Update local orders list immediately for instant UI feedback
      final orderIndex = _orders.indexWhere((o) => o.id == orderId);
      if (orderIndex != -1) {
        _orders[orderIndex] = updatedOrder;
      }
      
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mark order as paid
  Future<bool> markOrderAsPaid({
    required String orderId,
    required String paymentIntentId,
  }) async {
    return await updateOrderStatus(
      orderId: orderId,
      status: AppConstants.orderStatusPaid,
      paymentIntentId: paymentIntentId,
      paymentDate: DateTime.now(),
    );
  }

  // Mark order as shipped
  Future<bool> markOrderAsShipped(String orderId) async {
    return await updateOrderStatus(
      orderId: orderId,
      status: AppConstants.orderStatusShipped,
    );
  }

  // Mark order as delivered
  Future<bool> markOrderAsDelivered(String orderId) async {
    return await updateOrderStatus(
      orderId: orderId,
      status: AppConstants.orderStatusDelivered,
      deliveryDate: DateTime.now(),
    );
  }

  // Cancel order with cleanup (restore inventory and delete payments)
  Future<bool> cancelOrder(String orderId, {
    required Function(List<Map<String, dynamic>>) restoreProductQuantities,
    required Function(String) deletePaymentsByOrderId,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Get the order to be cancelled
      final order = _orders.firstWhere((o) => o.id == orderId);
      
      // Restore product quantities to inventory
      await restoreProductQuantities(order.items.map((item) => {
        'productId': item.productId,
        'quantity': item.quantity,
      }).toList());
      
      // Delete associated payment records
      await deletePaymentsByOrderId(orderId);
      
      // Update order status to cancelled
      final success = await updateOrderStatus(
        orderId: orderId,
        status: AppConstants.orderStatusCancelled,
      );
      
      return success;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Legacy cancel order method for backward compatibility
  Future<bool> cancelOrderSimple(String orderId) async {
    return await updateOrderStatus(
      orderId: orderId,
      status: AppConstants.orderStatusCancelled,
    );
  }

  // Get order by ID
  order_model.Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }



  // Get farmer's earnings
  double getFarmerEarnings(String farmerId) {
    return _orders
        .where((order) => order.farmerId == farmerId && order.isPaid)
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // Get seller's spending
  double getSellerSpending(String sellerId) {
    return _orders
        .where((order) => order.sellerId == sellerId && order.isPaid)
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // Get orders statistics
  Map<String, int> getOrdersStatistics() {
    return {
      'total': _orders.length,
      'pending': _orders.where((o) => o.status == AppConstants.orderStatusPending).length,
      'paid': _orders.where((o) => o.status == AppConstants.orderStatusPaid).length,
      'shipped': _orders.where((o) => o.status == AppConstants.orderStatusShipped).length,
      'delivered': _orders.where((o) => o.status == AppConstants.orderStatusDelivered).length,
      'cancelled': _orders.where((o) => o.status == AppConstants.orderStatusCancelled).length,
    };
  }

  // Search orders
  List<order_model.Order> searchOrders(String query) {
    if (query.isEmpty) return _orders;
    
    final lowerQuery = query.toLowerCase();
    return _orders.where((order) =>
      order.mainProductName.toLowerCase().contains(lowerQuery) ||
      order.farmerName.toLowerCase().contains(lowerQuery) ||
      order.sellerName.toLowerCase().contains(lowerQuery) ||
      order.id.toLowerCase().contains(lowerQuery) ||
      order.items.any((item) => item.productName.toLowerCase().contains(lowerQuery))
    ).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}