import 'package:flutter/foundation.dart';
import '../models/complaint.dart';
import '../models/user.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';

class ComplaintProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<Complaint> _complaints = [];
  List<Complaint> _userComplaints = [];
  List<Complaint> _targetedComplaints = [];
  List<AppUser> _farmers = [];
  bool _isLoading = false;
  String? _error;
  
  List<Complaint> get complaints => _complaints;
  List<Complaint> get userComplaints => _userComplaints;
  List<Complaint> get targetedComplaints => _targetedComplaints;
  List<AppUser> get farmers => _farmers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<Complaint> get pendingComplaints => _complaints
      .where((complaint) => complaint.status == AppConstants.complaintStatusPending)
      .toList();
  
  List<Complaint> get inProgressComplaints => _complaints
      .where((complaint) => complaint.status == AppConstants.complaintStatusInProgress)
      .toList();
  
  List<Complaint> get resolvedComplaints => _complaints
      .where((complaint) => complaint.isResolved)
      .toList();

  // Stream user complaints
  void streamUserComplaints(String userId) {
    _firestoreService.getComplaintsStream(userId: userId).listen(
      (complaints) {
        _userComplaints = complaints;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Stream targeted complaints (for farmers)
  void streamTargetedComplaints(String targetUserId) {
    _firestoreService.getComplaintsStream(targetUserId: targetUserId).listen(
      (complaints) {
        _targetedComplaints = complaints;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Get farmers list
  Future<void> loadFarmers() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _farmers = await _firestoreService.getUsers(role: AppConstants.roleFarmer);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stream all complaints (for admin)
  void streamAllComplaints() {
    _firestoreService.getComplaintsStream().listen(
      (complaints) {
        _complaints = complaints;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Create complaint
  Future<bool> createComplaint({
    required String userId,
    required String userName,
    required String userRole,
    required String title,
    required String description,
    required String category,
    String? targetUserId,
    String? targetUserName,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final complaint = Complaint(
        id: '', // Will be set by Firestore
        userId: userId,
        userName: userName,
        userRole: userRole,
        title: title,
        description: description,
        category: category,
        status: AppConstants.complaintStatusPending,
        targetUserId: targetUserId,
        targetUserName: targetUserName,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestoreService.createComplaint(complaint);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update complaint status
  Future<bool> updateComplaintStatus({
    required String complaintId,
    required String status,
    String? adminResponse,
    String? adminId,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final complaint = _complaints.firstWhere((c) => c.id == complaintId);
      final updatedComplaint = complaint.copyWith(
        status: status,
        adminResponse: adminResponse ?? complaint.adminResponse,
        adminId: adminId ?? complaint.adminId,
        resolvedAt: status == AppConstants.complaintStatusResolved ||
                   status == AppConstants.complaintStatusClosed
            ? DateTime.now()
            : complaint.resolvedAt,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.updateComplaint(updatedComplaint);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Respond to complaint
  Future<bool> respondToComplaint({
    required String complaintId,
    required String response,
    required String adminId,
  }) async {
    return await updateComplaintStatus(
      complaintId: complaintId,
      status: AppConstants.complaintStatusInProgress,
      adminResponse: response,
      adminId: adminId,
    );
  }

  // Resolve complaint
  Future<bool> resolveComplaint({
    required String complaintId,
    required String adminId,
    String? finalResponse,
  }) async {
    return await updateComplaintStatus(
      complaintId: complaintId,
      status: AppConstants.complaintStatusResolved,
      adminResponse: finalResponse,
      adminId: adminId,
    );
  }

  // Close complaint
  Future<bool> closeComplaint({
    required String complaintId,
    required String adminId,
  }) async {
    return await updateComplaintStatus(
      complaintId: complaintId,
      status: AppConstants.complaintStatusClosed,
      adminId: adminId,
    );
  }

  // Get complaint by ID
  Complaint? getComplaintById(String complaintId) {
    try {
      return _complaints.firstWhere((complaint) => complaint.id == complaintId);
    } catch (e) {
      try {
        return _userComplaints.firstWhere((complaint) => complaint.id == complaintId);
      } catch (e) {
        return null;
      }
    }
  }

  // Get complaints by category
  List<Complaint> getComplaintsByCategory(String category) {
    return _complaints.where((complaint) => complaint.category == category).toList();
  }

  // Get complaints by status
  List<Complaint> getComplaintsByStatus(String status) {
    return _complaints.where((complaint) => complaint.status == status).toList();
  }

  // Get complaints statistics
  Map<String, int> getComplaintsStatistics() {
    return {
      'total': _complaints.length,
      'pending': _complaints.where((c) => c.status == AppConstants.complaintStatusPending).length,
      'inProgress': _complaints.where((c) => c.status == AppConstants.complaintStatusInProgress).length,
      'resolved': _complaints.where((c) => c.status == AppConstants.complaintStatusResolved).length,
      'closed': _complaints.where((c) => c.status == AppConstants.complaintStatusClosed).length,
    };
  }

  // Get category statistics
  Map<String, int> getCategoryStatistics() {
    final Map<String, int> categoryStats = {};
    for (final complaint in _complaints) {
      categoryStats[complaint.category] = (categoryStats[complaint.category] ?? 0) + 1;
    }
    return categoryStats;
  }

  // Search complaints
  List<Complaint> searchComplaints(String query) {
    if (query.isEmpty) return _complaints;
    
    final lowerQuery = query.toLowerCase();
    return _complaints.where((complaint) =>
      complaint.title.toLowerCase().contains(lowerQuery) ||
      complaint.description.toLowerCase().contains(lowerQuery) ||
      complaint.userName.toLowerCase().contains(lowerQuery) ||
      complaint.category.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  // Search user complaints
  List<Complaint> searchUserComplaints(String query) {
    if (query.isEmpty) return _userComplaints;
    
    final lowerQuery = query.toLowerCase();
    return _userComplaints.where((complaint) =>
      complaint.title.toLowerCase().contains(lowerQuery) ||
      complaint.description.toLowerCase().contains(lowerQuery) ||
      complaint.category.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}