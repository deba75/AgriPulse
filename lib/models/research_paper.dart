import 'package:cloud_firestore/cloud_firestore.dart';

class ResearchPaper {
  final String id;
  final String researcherId;
  final String researcherName;
  final String title;
  final String abstract;
  final String content;
  final List<String> keywords;
  final List<String> authors;
  final String category;
  final String status;
  final String? fileUrl;
  final String? fileName;
  final String? adminFeedback;
  final String? adminId;
  final int views;
  final int downloads;
  final DateTime submittedAt;
  final DateTime updatedAt;
  final DateTime? reviewedAt;

  ResearchPaper({
    required this.id,
    required this.researcherId,
    required this.researcherName,
    required this.title,
    required this.abstract,
    required this.content,
    required this.keywords,
    required this.authors,
    required this.category,
    required this.status,
    this.fileUrl,
    this.fileName,
    this.adminFeedback,
    this.adminId,
    required this.views,
    required this.downloads,
    required this.submittedAt,
    required this.updatedAt,
    this.reviewedAt,
  });

  factory ResearchPaper.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ResearchPaper(
      id: doc.id,
      researcherId: data['researcherId'] ?? '',
      researcherName: data['researcherName'] ?? '',
      title: data['title'] ?? '',
      abstract: data['abstract'] ?? '',
      content: data['content'] ?? '',
      keywords: List<String>.from(data['keywords'] ?? []),
      authors: List<String>.from(data['authors'] ?? []),
      category: data['category'] ?? '',
      status: data['status'] ?? 'under_review',
      fileUrl: data['fileUrl'],
      fileName: data['fileName'],
      adminFeedback: data['adminFeedback'],
      adminId: data['adminId'],
      views: data['views'] ?? 0,
      downloads: data['downloads'] ?? 0,
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reviewedAt: (data['reviewedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'researcherId': researcherId,
      'researcherName': researcherName,
      'title': title,
      'abstract': abstract,
      'content': content,
      'keywords': keywords,
      'authors': authors,
      'category': category,
      'status': status,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'adminFeedback': adminFeedback,
      'adminId': adminId,
      'views': views,
      'downloads': downloads,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
    };
  }

  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get needsRevision => status == 'needs_revision';
  bool get isUnderReview => status == 'under_review';

  ResearchPaper copyWith({
    String? id,
    String? researcherId,
    String? researcherName,
    String? title,
    String? abstract,
    String? content,
    List<String>? keywords,
    List<String>? authors,
    String? category,
    String? status,
    String? fileUrl,
    String? fileName,
    String? adminFeedback,
    String? adminId,
    int? views,
    int? downloads,
    DateTime? submittedAt,
    DateTime? updatedAt,
    DateTime? reviewedAt,
  }) {
    return ResearchPaper(
      id: id ?? this.id,
      researcherId: researcherId ?? this.researcherId,
      researcherName: researcherName ?? this.researcherName,
      title: title ?? this.title,
      abstract: abstract ?? this.abstract,
      content: content ?? this.content,
      keywords: keywords ?? this.keywords,
      authors: authors ?? this.authors,
      category: category ?? this.category,
      status: status ?? this.status,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
      adminFeedback: adminFeedback ?? this.adminFeedback,
      adminId: adminId ?? this.adminId,
      views: views ?? this.views,
      downloads: downloads ?? this.downloads,
      submittedAt: submittedAt ?? this.submittedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }

  static const List<String> categories = [
    'Crop Science',
    'Soil Science',
    'Plant Pathology',
    'Agricultural Engineering',
    'Agricultural Economics',
    'Horticulture',
    'Animal Science',
    'Sustainable Agriculture',
    'Climate Change',
    'Other',
  ];
}