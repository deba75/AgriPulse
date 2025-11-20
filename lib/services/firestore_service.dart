import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/tender.dart';
import '../models/order.dart' as order_model;
import '../models/complaint.dart';
import '../models/research_paper.dart';
import '../models/crop_price.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Users
  Future<List<AppUser>> getUsers({String? role}) async {
    try {
      Query query = _firestore.collection(AppConstants.usersCollection);
      
      if (role != null) {
        query = query.where('role', isEqualTo: role);
      }
      
      final QuerySnapshot snapshot = await query.get();
      return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get users: $e');
    }
  }

  Future<void> updateUser(AppUser user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .update(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  // Tenders
  Stream<List<Tender>> getTendersStream({String? division, String? cropType}) {
    Query query = _firestore
        .collection(AppConstants.tendersCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true);
    
    if (division != null) {
      query = query.where('division', isEqualTo: division);
    }
    
    if (cropType != null) {
      query = query.where('cropType', isEqualTo: cropType);
    }
    
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Tender.fromFirestore(doc)).toList());
  }

  Stream<List<Tender>> getTendersByFarmerStream(String farmerId) {
    return _firestore
        .collection(AppConstants.tendersCollection)
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => 
            snapshot.docs.map((doc) => Tender.fromFirestore(doc)).toList());
  }

  Future<List<Tender>> getTendersByFarmer(String farmerId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(AppConstants.tendersCollection)
          .where('farmerId', isEqualTo: farmerId)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) => Tender.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get farmer tenders: $e');
    }
  }

  Future<String> createTender(Tender tender) async {
    try {
      final DocumentReference doc = await _firestore
          .collection(AppConstants.tendersCollection)
          .add(tender.toFirestore());
      return doc.id;
    } catch (e) {
      throw Exception('Failed to create tender: $e');
    }
  }

  Future<void> updateTender(Tender tender) async {
    try {
      await _firestore
          .collection(AppConstants.tendersCollection)
          .doc(tender.id)
          .update(tender.toFirestore());
    } catch (e) {
      throw Exception('Failed to update tender: $e');
    }
  }

  Future<void> deleteTender(String tenderId) async {
    try {
      await _firestore
          .collection(AppConstants.tendersCollection)
          .doc(tenderId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete tender: $e');
    }
  }

  // Orders
  Stream<List<order_model.Order>> getOrdersStream({String? userId, String? userRole}) {
    Query query = _firestore
        .collection(AppConstants.ordersCollection)
        .orderBy('createdAt', descending: true);
    
    if (userId != null && userRole != null) {
      if (userRole == AppConstants.roleFarmer) {
        query = query.where('farmerId', isEqualTo: userId);
      } else if (userRole == AppConstants.roleSeller) {
        query = query.where('sellerId', isEqualTo: userId);
      }
    }
    
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => order_model.Order.fromFirestore(doc)).toList());
  }

  Future<String> createOrder(order_model.Order order) async {
    try {
      final DocumentReference doc = await _firestore
          .collection(AppConstants.ordersCollection)
          .add(order.toFirestore());
      return doc.id;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  Future<void> updateOrder(order_model.Order order) async {
    try {
      await _firestore
          .collection(AppConstants.ordersCollection)
          .doc(order.id)
          .update(order.toFirestore());
    } catch (e) {
      throw Exception('Failed to update order: $e');
    }
  }

  // Complaints
  Stream<List<Complaint>> getComplaintsStream({String? userId, String? targetUserId}) {
    Query query = _firestore
        .collection(AppConstants.complaintsCollection)
        .orderBy('createdAt', descending: true);
    
    if (userId != null) {
      query = query.where('userId', isEqualTo: userId);
    }
    
    if (targetUserId != null) {
      query = query.where('targetUserId', isEqualTo: targetUserId);
    }
    
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Complaint.fromFirestore(doc)).toList());
  }

  Future<String> createComplaint(Complaint complaint) async {
    try {
      final DocumentReference doc = await _firestore
          .collection(AppConstants.complaintsCollection)
          .add(complaint.toFirestore());
      return doc.id;
    } catch (e) {
      throw Exception('Failed to create complaint: $e');
    }
  }

  Future<void> updateComplaint(Complaint complaint) async {
    try {
      await _firestore
          .collection(AppConstants.complaintsCollection)
          .doc(complaint.id)
          .update(complaint.toFirestore());
    } catch (e) {
      throw Exception('Failed to update complaint: $e');
    }
  }

  // Research Papers
  Stream<List<ResearchPaper>> getResearchPapersStream({
    String? researcherId,
    String? status,
    String? category,
  }) {
    Query query = _firestore
        .collection(AppConstants.researchPapersCollection)
        .orderBy('submittedAt', descending: true);
    
    if (researcherId != null) {
      query = query.where('researcherId', isEqualTo: researcherId);
    }
    
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ResearchPaper.fromFirestore(doc)).toList());
  }

  Future<String> createResearchPaper(ResearchPaper paper) async {
    try {
      final DocumentReference doc = await _firestore
          .collection(AppConstants.researchPapersCollection)
          .add(paper.toFirestore());
      return doc.id;
    } catch (e) {
      throw Exception('Failed to create research paper: $e');
    }
  }

  Future<void> updateResearchPaper(ResearchPaper paper) async {
    try {
      await _firestore
          .collection(AppConstants.researchPapersCollection)
          .doc(paper.id)
          .update(paper.toFirestore());
    } catch (e) {
      throw Exception('Failed to update research paper: $e');
    }
  }

  Future<void> incrementPaperViews(String paperId) async {
    try {
      await _firestore
          .collection(AppConstants.researchPapersCollection)
          .doc(paperId)
          .update({'views': FieldValue.increment(1)});
    } catch (e) {
      throw Exception('Failed to increment paper views: $e');
    }
  }

  Future<void> incrementPaperDownloads(String paperId) async {
    try {
      await _firestore
          .collection(AppConstants.researchPapersCollection)
          .doc(paperId)
          .update({'downloads': FieldValue.increment(1)});
    } catch (e) {
      throw Exception('Failed to increment paper downloads: $e');
    }
  }

  // Crop Prices
  Stream<List<CropPrice>> getCropPricesStream({String? division, String? cropType}) {
    Query query = _firestore
        .collection(AppConstants.cropPricesCollection)
        .where('isAvailable', isEqualTo: true)
        .orderBy('lastUpdated', descending: true);
    
    if (division != null) {
      query = query.where('division', isEqualTo: division);
    }
    
    if (cropType != null) {
      query = query.where('cropType', isEqualTo: cropType);
    }
    
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => CropPrice.fromFirestore(doc)).toList());
  }

  Future<void> updateCropPrice(CropPrice cropPrice) async {
    try {
      // Use a compound ID based on crop type, division, and district
      final String docId = '${cropPrice.cropType}_${cropPrice.division}_${cropPrice.district}'
          .toLowerCase()
          .replaceAll(' ', '_');
      
      await _firestore
          .collection(AppConstants.cropPricesCollection)
          .doc(docId)
          .set(cropPrice.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update crop price: $e');
    }
  }

  // Analytics and Statistics
  Future<Map<String, int>> getDashboardStats() async {
    try {
      final futures = await Future.wait([
        _firestore.collection(AppConstants.usersCollection).get(),
        _firestore.collection(AppConstants.tendersCollection).where('isActive', isEqualTo: true).get(),
        _firestore.collection(AppConstants.ordersCollection).get(),
        _firestore.collection(AppConstants.complaintsCollection).where('status', isEqualTo: 'pending').get(),
        _firestore.collection(AppConstants.researchPapersCollection).where('status', isEqualTo: 'under_review').get(),
      ]);

      return {
        'totalUsers': futures[0].docs.length,
        'activeTenders': futures[1].docs.length,
        'totalOrders': futures[2].docs.length,
        'pendingComplaints': futures[3].docs.length,
        'pendingPapers': futures[4].docs.length,
      };
    } catch (e) {
      throw Exception('Failed to get dashboard stats: $e');
    }
  }

  Future<Map<String, dynamic>> getUserRoleStats() async {
    try {
      final snapshot = await _firestore.collection(AppConstants.usersCollection).get();
      final Map<String, int> roleStats = {};
      
      for (final doc in snapshot.docs) {
        final role = doc.data()['role'] as String? ?? 'unknown';
        roleStats[role] = (roleStats[role] ?? 0) + 1;
      }
      
      return roleStats;
    } catch (e) {
      throw Exception('Failed to get user role stats: $e');
    }
  }
}