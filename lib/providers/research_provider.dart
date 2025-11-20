import 'package:flutter/foundation.dart';
import '../models/research_paper.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';

class ResearchProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<ResearchPaper> _papers = [];
  List<ResearchPaper> _userPapers = [];
  List<ResearchPaper> _allPapers = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedCategory;
  String? _selectedStatus;
  
  List<ResearchPaper> get papers => _papers;
  List<ResearchPaper> get userPapers => _userPapers;
  List<ResearchPaper> get userResearchPapers => _userPapers;
  List<ResearchPaper> get allResearchPapers => _allPapers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedCategory => _selectedCategory;
  String? get selectedStatus => _selectedStatus;
  
  List<ResearchPaper> get approvedPapers => _papers
      .where((paper) => paper.status == AppConstants.paperStatusApproved)
      .toList();
  
  List<ResearchPaper> get pendingPapers => _papers
      .where((paper) => paper.status == AppConstants.paperStatusUnderReview)
      .toList();
  
  List<ResearchPaper> get rejectedPapers => _papers
      .where((paper) => paper.status == AppConstants.paperStatusRejected)
      .toList();

  // Stream user papers
  void streamUserPapers(String researcherId) {
    _firestoreService.getResearchPapersStream(researcherId: researcherId).listen(
      (papers) {
        _userPapers = papers;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Stream user research papers (alias for compatibility)
  void streamUserResearchPapers(String userId) {
    streamUserPapers(userId);
  }

  // Stream all research papers
  void streamAllResearchPapers() {
    _firestoreService.getResearchPapersStream().listen(
      (papers) {
        _allPapers = papers;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Stream all papers with filters
  void streamPapers({String? category, String? status}) {
    _selectedCategory = category;
    _selectedStatus = status;
    
    _firestoreService.getResearchPapersStream(
      category: category,
      status: status,
    ).listen(
      (papers) {
        _papers = papers;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        notifyListeners();
      },
    );
  }

  // Stream approved papers for public viewing
  void streamApprovedPapers({String? category}) {
    streamPapers(category: category, status: AppConstants.paperStatusApproved);
  }

  // Create research paper
  Future<bool> createResearchPaper({
    required String researcherId,
    required String researcherName,
    required String title,
    required String abstract,
    required String content,
    required List<String> keywords,
    required List<String> authors,
    required String category,
    String? fileUrl,
    String? fileName,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final paper = ResearchPaper(
        id: '', // Will be set by Firestore
        researcherId: researcherId,
        researcherName: researcherName,
        title: title,
        abstract: abstract,
        content: content,
        keywords: keywords,
        authors: authors,
        category: category,
        status: AppConstants.paperStatusUnderReview,
        fileUrl: fileUrl,
        fileName: fileName,
        views: 0,
        downloads: 0,
        submittedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestoreService.createResearchPaper(paper);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update research paper
  Future<bool> updateResearchPaper({
    required String paperId,
    String? title,
    String? abstract,
    String? content,
    List<String>? keywords,
    String? category,
    String? fileUrl,
    String? fileName,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final paper = _userPapers.firstWhere((p) => p.id == paperId);
      final updatedPaper = paper.copyWith(
        title: title ?? paper.title,
        abstract: abstract ?? paper.abstract,
        content: content ?? paper.content,
        keywords: keywords ?? paper.keywords,
        category: category ?? paper.category,
        fileUrl: fileUrl ?? paper.fileUrl,
        fileName: fileName ?? paper.fileName,
        status: AppConstants.paperStatusUnderReview, // Reset to under review
        updatedAt: DateTime.now(),
      );

      await _firestoreService.updateResearchPaper(updatedPaper);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Review research paper (admin)
  Future<bool> reviewResearchPaper({
    required String paperId,
    required String status,
    required String adminId,
    String? feedback,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final paper = _papers.firstWhere((p) => p.id == paperId);
      final updatedPaper = paper.copyWith(
        status: status,
        adminFeedback: feedback,
        adminId: adminId,
        reviewedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestoreService.updateResearchPaper(updatedPaper);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Approve research paper
  Future<bool> approveResearchPaper({
    required String paperId,
    required String adminId,
    String? feedback,
  }) async {
    return await reviewResearchPaper(
      paperId: paperId,
      status: AppConstants.paperStatusApproved,
      adminId: adminId,
      feedback: feedback,
    );
  }

  // Reject research paper
  Future<bool> rejectResearchPaper({
    required String paperId,
    required String adminId,
    required String feedback,
  }) async {
    return await reviewResearchPaper(
      paperId: paperId,
      status: AppConstants.paperStatusRejected,
      adminId: adminId,
      feedback: feedback,
    );
  }

  // Request revision
  Future<bool> requestRevision({
    required String paperId,
    required String adminId,
    required String feedback,
  }) async {
    return await reviewResearchPaper(
      paperId: paperId,
      status: AppConstants.paperStatusNeedsRevision,
      adminId: adminId,
      feedback: feedback,
    );
  }

  // Increment paper views
  Future<void> incrementViews(String paperId) async {
    try {
      await _firestoreService.incrementPaperViews(paperId);
    } catch (e) {
      // Ignore errors for view increments
    }
  }

  // Increment paper views (alias for compatibility)
  Future<void> incrementPaperViews(String paperId) async {
    await incrementViews(paperId);
  }

  // Increment paper downloads
  Future<void> incrementDownloads(String paperId) async {
    try {
      await _firestoreService.incrementPaperDownloads(paperId);
    } catch (e) {
      // Ignore errors for download increments
    }
  }

  // Get paper by ID
  ResearchPaper? getPaperById(String paperId) {
    try {
      return _papers.firstWhere((paper) => paper.id == paperId);
    } catch (e) {
      try {
        return _userPapers.firstWhere((paper) => paper.id == paperId);
      } catch (e) {
        return null;
      }
    }
  }

  // Get papers by category
  List<ResearchPaper> getPapersByCategory(String category) {
    return _papers.where((paper) => paper.category == category).toList();
  }

  // Get papers by status
  List<ResearchPaper> getPapersByStatus(String status) {
    return _papers.where((paper) => paper.status == status).toList();
  }

  // Get research statistics
  Map<String, int> getResearchStatistics() {
    return {
      'total': _papers.length,
      'underReview': _papers.where((p) => p.status == AppConstants.paperStatusUnderReview).length,
      'approved': _papers.where((p) => p.status == AppConstants.paperStatusApproved).length,
      'rejected': _papers.where((p) => p.status == AppConstants.paperStatusRejected).length,
      'needsRevision': _papers.where((p) => p.status == AppConstants.paperStatusNeedsRevision).length,
    };
  }

  // Get category statistics
  Map<String, int> getCategoryStatistics() {
    final Map<String, int> categoryStats = {};
    for (final paper in _papers) {
      categoryStats[paper.category] = (categoryStats[paper.category] ?? 0) + 1;
    }
    return categoryStats;
  }

  // Search papers
  List<ResearchPaper> searchPapers(String query) {
    if (query.isEmpty) return _papers;
    
    final lowerQuery = query.toLowerCase();
    return _papers.where((paper) =>
      paper.title.toLowerCase().contains(lowerQuery) ||
      paper.abstract.toLowerCase().contains(lowerQuery) ||
      paper.researcherName.toLowerCase().contains(lowerQuery) ||
      paper.keywords.any((keyword) => keyword.toLowerCase().contains(lowerQuery)) ||
      paper.category.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  // Search user papers
  List<ResearchPaper> searchUserPapers(String query) {
    if (query.isEmpty) return _userPapers;
    
    final lowerQuery = query.toLowerCase();
    return _userPapers.where((paper) =>
      paper.title.toLowerCase().contains(lowerQuery) ||
      paper.abstract.toLowerCase().contains(lowerQuery) ||
      paper.keywords.any((keyword) => keyword.toLowerCase().contains(lowerQuery)) ||
      paper.category.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  // Filter papers by category
  void setCategoryFilter(String? category) {
    _selectedCategory = category;
    streamPapers(category: category, status: _selectedStatus);
  }

  // Filter papers by status
  void setStatusFilter(String? status) {
    _selectedStatus = status;
    streamPapers(category: _selectedCategory, status: status);
  }

  // Clear filters
  void clearFilters() {
    _selectedCategory = null;
    _selectedStatus = null;
    streamPapers();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}