import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/complaint_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dashboard_widgets.dart';
import '../../utils/formatters.dart';
import '../../models/complaint.dart';

class ComplaintListScreen extends StatefulWidget {
  const ComplaintListScreen({super.key});

  @override
  State<ComplaintListScreen> createState() => _ComplaintListScreenState();
}

class _ComplaintListScreenState extends State<ComplaintListScreen> {
  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  void _loadComplaints() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final complaintProvider = Provider.of<ComplaintProvider>(context, listen: false);
    
    if (authProvider.user != null) {
      // Load user's own complaints
      complaintProvider.streamUserComplaints(authProvider.user!.id);
      
      // If user is a farmer, also load complaints targeted to them
      if (authProvider.isFarmer) {
        complaintProvider.streamTargetedComplaints(authProvider.user!.id);
      }
      
      // If user is a seller, load farmers list for targeting complaints
      if (authProvider.isSeller) {
        complaintProvider.loadFarmers();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          appBar: const CustomAppBar(
            title: 'Support & Complaints',
          ),
          body: Consumer<ComplaintProvider>(
            builder: (context, complaintProvider, child) {
              // Combine user complaints and targeted complaints for farmers
              List<Complaint> allComplaints = [];
              if (authProvider.isFarmer) {
                allComplaints = [
                  ...complaintProvider.userComplaints,
                  ...complaintProvider.targetedComplaints,
                ];
              } else {
                allComplaints = complaintProvider.userComplaints;
              }

              if (complaintProvider.isLoading) {
                return const LoadingWidget(message: 'Loading complaints...');
              }

              if (allComplaints.isEmpty) {
                return EmptyState(
                  title: 'No Complaints',
                  message: authProvider.isFarmer 
                    ? 'No complaints found. This includes both your submitted complaints and those directed to you.'
                    : 'You haven\'t submitted any complaints yet',
                  icon: Icons.support_agent,
                  actionText: 'Submit Complaint',
                  onAction: () {
                    _showCreateComplaintDialog();
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _loadComplaints();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: allComplaints.length,
                  itemBuilder: (context, index) {
                    final complaint = allComplaints[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        complaint.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (complaint.isTargetedComplaint && authProvider.isFarmer) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'From: ${complaint.userName}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue[600],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                      if (complaint.isTargetedComplaint && !authProvider.isFarmer) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'To: ${complaint.targetUserName ?? 'Unknown Farmer'}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.green[600],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(complaint.status).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    complaint.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _getStatusColor(complaint.status),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              complaint.description,
                              style: TextStyle(color: Colors.grey[700]),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Submitted: ${AppFormatters.formatDate(complaint.createdAt)}',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                            if (complaint.adminResponse != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Admin Response:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      complaint.adminResponse!,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    if (complaint.resolvedAt != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Resolved: ${AppFormatters.formatDate(complaint.resolvedAt!)}',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    _showComplaintDetails(complaint);
                                  },
                                  child: const Text('View Details'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showCreateComplaintDialog,
            backgroundColor: Colors.green,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  void _showCreateComplaintDialog() {
    final subjectController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedFarmerId;
    String? selectedFarmerName;

    // Load farmers if user is seller
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final complaintProvider = Provider.of<ComplaintProvider>(context, listen: false);
    
    if (authProvider.isSeller) {
      complaintProvider.loadFarmers();
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Consumer2<AuthProvider, ComplaintProvider>(
          builder: (context, authProvider, complaintProvider, child) {
            return AlertDialog(
              title: Text(
                authProvider.isSeller ? 'Send Complaint to Farmer' : 'Submit Complaint',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Show farmer dropdown only for sellers
                  if (authProvider.isSeller) ...[
                    if (complaintProvider.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Loading farmers...'),
                          ],
                        ),
                      )
                    else if (complaintProvider.farmers.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.warning, color: Colors.orange, size: 16),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'No farmers available',
                                style: TextStyle(color: Colors.orange, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Select Farmer',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.agriculture),
                        ),
                        value: selectedFarmerId,
                        items: complaintProvider.farmers.map((farmer) {
                          return DropdownMenuItem<String>(
                            value: farmer.id,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.green,
                                  radius: 12,
                                  child: Text(
                                    farmer.name.isNotEmpty ? farmer.name[0].toUpperCase() : 'F',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    farmer.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedFarmerId = value;
                            if (value != null) {
                              selectedFarmerName = complaintProvider.farmers
                                  .firstWhere((farmer) => farmer.id == value)
                                  .name;
                            }
                          });
                        },
                      ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(
                      labelText: 'Subject',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: complaintProvider.isLoading || 
                      (authProvider.isSeller && selectedFarmerId == null)
                      ? null
                      : () async {
                          if (subjectController.text.trim().isEmpty ||
                              descriptionController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill all fields'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (authProvider.isSeller && selectedFarmerId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select a farmer'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (authProvider.user == null) return;

                          final success = await complaintProvider.createComplaint(
                            userId: authProvider.user!.id,
                            userName: authProvider.user!.name,
                            userRole: authProvider.user!.role,
                            title: subjectController.text.trim(),
                            description: descriptionController.text.trim(),
                            category: authProvider.isSeller ? 'Farmer Complaint' : 'General',
                            targetUserId: selectedFarmerId,
                            targetUserName: selectedFarmerName,
                          );

                          if (success && context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  authProvider.isSeller && selectedFarmerName != null
                                      ? 'Complaint sent to $selectedFarmerName successfully!'
                                      : 'Complaint submitted successfully!'
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(complaintProvider.error ?? 'Failed to submit complaint'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: complaintProvider.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showComplaintDetails(Complaint complaint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(complaint.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Status: ${complaint.status.toUpperCase()}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(complaint.status),
                ),
              ),
              const SizedBox(height: 8),
              if (complaint.isTargetedComplaint) ...[
                Text(
                  complaint.targetUserId == Provider.of<AuthProvider>(context, listen: false).user?.id
                      ? 'From: ${complaint.userName}'
                      : 'To: ${complaint.targetUserName ?? 'Unknown Farmer'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: complaint.targetUserId == Provider.of<AuthProvider>(context, listen: false).user?.id
                        ? Colors.blue[600]
                        : Colors.green[600],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                'Submitted: ${AppFormatters.formatDate(complaint.createdAt)}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              const Text(
                'Description:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(complaint.description),
              if (complaint.adminResponse != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Admin Response:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(complaint.adminResponse!),
                if (complaint.resolvedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Resolved: ${AppFormatters.formatDate(complaint.resolvedAt!)}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
