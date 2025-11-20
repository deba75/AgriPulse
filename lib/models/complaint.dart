import 'package:cloud_firestore/cloud_firestore.dart';

class Complaint {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final String title;
  final String description;
  final String category;
  final String status;
  final String? adminResponse;
  final String? adminId;
  final String? targetUserId; // ID of the farmer the complaint is targeted to
  final String? targetUserName; // Name of the farmer the complaint is targeted to
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;

  Complaint({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    this.adminResponse,
    this.adminId,
    this.targetUserId,
    this.targetUserName,
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
  });

  factory Complaint.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Complaint(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userRole: data['userRole'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      status: data['status'] ?? 'pending',
      adminResponse: data['adminResponse'],
      adminId: data['adminId'],
      targetUserId: data['targetUserId'],
      targetUserName: data['targetUserName'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      resolvedAt: (data['resolvedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userRole': userRole,
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'adminResponse': adminResponse,
      'adminId': adminId,
      'targetUserId': targetUserId,
      'targetUserName': targetUserName,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
    };
  }

  bool get isResolved => status == 'resolved' || status == 'closed';
  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isTargetedComplaint => targetUserId != null;

  Complaint copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userRole,
    String? title,
    String? description,
    String? category,
    String? status,
    String? adminResponse,
    String? adminId,
    String? targetUserId,
    String? targetUserName,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
  }) {
    return Complaint(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userRole: userRole ?? this.userRole,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      adminResponse: adminResponse ?? this.adminResponse,
      adminId: adminId ?? this.adminId,
      targetUserId: targetUserId ?? this.targetUserId,
      targetUserName: targetUserName ?? this.targetUserName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  static const List<String> categories = [
    'Payment Issue',
    'Order Problem',
    'Technical Issue',
    'Account Problem',
    'Quality Issue',
    'Delivery Issue',
    'Other',
  ];
}