import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment.dart';
import '../utils/constants.dart';

class PaymentProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Payment> _payments = [];
  bool _isLoading = false;
  String? _error;
  
  List<Payment> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Payment methods
  static const List<String> paymentMethods = [
    'bKash',
    'Nagad',
    'Bank Transfer',
    'Cash',
  ];

  // Stream payments for user
  void streamUserPayments(String userId, String userRole) {
    String fieldName = userRole == AppConstants.roleFarmer ? 'farmerId' : 'sellerId';
    
    _firestore
        .collection('payments')
        .where(fieldName, isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _payments = snapshot.docs.map((doc) => Payment.fromFirestore(doc)).toList();
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Create payment when order is confirmed
  Future<String?> createPayment({
    required String orderId,
    required String farmerId,
    required String farmerName,
    required String sellerId,
    required String sellerName,
    required double amount,
    required String method,
    String? notes,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final payment = Payment(
        id: '', // Will be set by Firestore
        orderId: orderId,
        farmerId: farmerId,
        farmerName: farmerName,
        sellerId: sellerId,
        sellerName: sellerName,
        amount: amount,
        method: method,
        status: 'pending',
        createdAt: DateTime.now(),
        notes: notes,
      );

      final docRef = await _firestore.collection('payments').add(payment.toFirestore());
      return docRef.id;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Complete payment
  Future<bool> completePayment({
    required String paymentId,
    required String transactionId,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firestore.collection('payments').doc(paymentId).update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
        'transactionId': transactionId,
      });

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fail payment
  Future<bool> failPayment({
    required String paymentId,
    String? reason,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _firestore.collection('payments').doc(paymentId).update({
        'status': 'failed',
        'notes': reason,
        'completedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get payments by status
  List<Payment> getPaymentsByStatus(String status) {
    return _payments.where((payment) => payment.status == status).toList();
  }

  // Get total earnings for farmer
  double getFarmerEarnings(String farmerId) {
    return _payments
        .where((payment) => payment.farmerId == farmerId && payment.isCompleted)
        .fold(0.0, (sum, payment) => sum + payment.amount);
  }

  // Get total spending for seller
  double getSellerSpending(String sellerId) {
    return _payments
        .where((payment) => payment.sellerId == sellerId && payment.isCompleted)
        .fold(0.0, (sum, payment) => sum + payment.amount);
  }

  // Get payments statistics
  Map<String, int> getPaymentsStatistics() {
    return {
      'total': _payments.length,
      'completed': _payments.where((p) => p.isCompleted).length,
      'pending': _payments.where((p) => p.isPending).length,
      'failed': _payments.where((p) => p.isFailed).length,
    };
  }

  // Delete payments by order ID (for cancelled orders)
  Future<bool> deletePaymentsByOrderId(String orderId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Get all payments for this order
      final snapshot = await _firestore
          .collection('payments')
          .where('orderId', isEqualTo: orderId)
          .get();

      // Delete each payment
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Remove from local list immediately
      _payments.removeWhere((payment) => payment.orderId == orderId);

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}