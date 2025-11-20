import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../providers/auth_provider.dart';
import '../../utils/formatters.dart';
import '../auth/login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  // Mock data for demo purposes
  final Map<String, dynamic> _mockStats = {
    'totalUsers': 1250,
    'farmers': 650,
    'sellers': 350,
    'researchers': 250,
    'activeTenders': 45,
    'pendingComplaints': 12,
    'researchPapers': 89,
    'monthlyRevenue': 25000.0,
  };

  final List<Map<String, dynamic>> _mockUsers = [
    {'name': 'John Smith', 'email': 'john@example.com', 'role': 'Farmer', 'status': 'Active', 'joinDate': '2024-01-15'},
    {'name': 'Sarah Johnson', 'email': 'sarah@example.com', 'role': 'Seller', 'status': 'Active', 'joinDate': '2024-02-03'},
    {'name': 'Dr. Michael Brown', 'email': 'michael@example.com', 'role': 'Researcher', 'status': 'Pending', 'joinDate': '2024-03-10'},
    {'name': 'Emily Davis', 'email': 'emily@example.com', 'role': 'Farmer', 'status': 'Suspended', 'joinDate': '2024-01-28'},
  ];

  final List<Map<String, dynamic>> _mockComplaints = [
    {'id': 'C001', 'user': 'John Smith', 'subject': 'Payment Issue', 'priority': 'High', 'status': 'Open', 'date': '2024-03-15'},
    {'id': 'C002', 'user': 'Sarah Johnson', 'subject': 'App Bug Report', 'priority': 'Medium', 'status': 'In Progress', 'date': '2024-03-14'},
    {'id': 'C003', 'user': 'Emily Davis', 'subject': 'Account Suspension Appeal', 'priority': 'High', 'status': 'Open', 'date': '2024-03-13'},
  ];

  final List<Map<String, dynamic>> _mockTenders = [
    {'id': 'T001', 'farmer': 'John Smith', 'crop': 'Rice', 'quantity': '500 kg', 'price': '৳25/kg', 'status': 'Active'},
    {'id': 'T002', 'farmer': 'Ahmed Hassan', 'crop': 'Wheat', 'quantity': '300 kg', 'price': '৳30/kg', 'status': 'Pending'},
    {'id': 'T003', 'farmer': 'Rashida Begum', 'crop': 'Corn', 'quantity': '200 kg', 'price': '৳28/kg', 'status': 'Expired'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0 ? AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              _showNotifications(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard)),
            Tab(text: 'Users', icon: Icon(Icons.people)),
            Tab(text: 'Complaints', icon: Icon(Icons.report_problem)),
            Tab(text: 'Tenders', icon: Icon(Icons.business_center)),
          ],
        ),
      ) : AppBar(
        title: Text(_getAppBarTitle()),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              _showNotifications(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: _selectedIndex == 0 
        ? TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(),
              _buildUsersTab(),
              _buildComplaintsTab(),
              _buildTendersTab(),
            ],
          )
        : _buildSelectedPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4CAF50),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
          BottomNavigationBarItem(icon: Icon(Icons.help), label: 'Help'),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 1:
        return 'Analytics';
      case 2:
        return 'Settings';
      case 3:
        return 'Help & Support';
      default:
        return 'Admin Dashboard';
    }
  }

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: () async {
        // Simulate refresh
        await Future.delayed(const Duration(seconds: 1));
        setState(() {});
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 20),
            _buildStatsGrid(),
            const SizedBox(height: 20),
            _buildQuickActions(),
            const SizedBox(height: 20),
            _buildRecentActivity(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white,
              child: Icon(Icons.admin_panel_settings, size: 30, color: Color(0xFF4CAF50)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome back, Admin!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Today is ${AppFormatters.formatDate(DateTime.now())}',
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildStatCard('Total Users', _mockStats['totalUsers'].toString(), Icons.people, Colors.blue),
        _buildStatCard('Active Tenders', _mockStats['activeTenders'].toString(), Icons.business_center, Colors.orange),
        _buildStatCard('Complaints', _mockStats['pendingComplaints'].toString(), Icons.report_problem, Colors.red),
        _buildStatCard('Research Papers', _mockStats['researchPapers'].toString(), Icons.science, Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildActionButton('Add User', Icons.person_add, Colors.green, () => _showAddUserDialog()),
                _buildActionButton('View Reports', Icons.analytics, Colors.blue, () => _showReportsDialog()),
                _buildActionButton('System Settings', Icons.settings, Colors.orange, () => _showSettingsDialog()),
                _buildActionButton('Send Notification', Icons.notifications, Colors.purple, () => _showNotificationDialog()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => _showAllActivity(),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: [
                _buildActivityItem('New user registered: John Doe', Icons.person_add, '2 min ago'),
                _buildActivityItem('Complaint resolved: Payment Issue', Icons.check_circle, '1 hour ago'),
                _buildActivityItem('New tender posted: Rice 500kg', Icons.business_center, '3 hours ago'),
                _buildActivityItem('Research paper approved', Icons.science, '5 hours ago'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String activity, IconData icon, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF4CAF50).withOpacity(0.1),
            child: Icon(icon, size: 16, color: const Color(0xFF4CAF50)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity, style: const TextStyle(fontSize: 14)),
                Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _showAddUserDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add User'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _mockUsers.length,
            itemBuilder: (context, index) {
              final user = _mockUsers[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(user['status']),
                    child: Text(user['name'][0], style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(user['name']),
                  subtitle: Text('${user['email']} • ${user['role']}'),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'suspend', child: Text('Suspend')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                    onSelected: (value) => _handleUserAction(value, user),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildComplaintsTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search complaints...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: 'All',
                items: ['All', 'Open', 'In Progress', 'Closed'].map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {},
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _mockComplaints.length,
            itemBuilder: (context, index) {
              final complaint = _mockComplaints[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getPriorityColor(complaint['priority']),
                    child: Text(complaint['id'].substring(1), style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(complaint['subject']),
                  subtitle: Text('${complaint['user']} • ${complaint['date']}'),
                  trailing: Chip(
                    label: Text(complaint['status']),
                    backgroundColor: _getStatusColor(complaint['status']),
                  ),
                  onTap: () => _showComplaintDetails(complaint),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTendersTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search tenders...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: 'All',
                items: ['All', 'Active', 'Pending', 'Expired'].map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {},
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _mockTenders.length,
            itemBuilder: (context, index) {
              final tender = _mockTenders[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF4CAF50),
                    child: const Icon(Icons.agriculture, color: Colors.white),
                  ),
                  title: Text('${tender['crop']} - ${tender['quantity']}'),
                  subtitle: Text('${tender['farmer']} • ${tender['price']}'),
                  trailing: Chip(
                    label: Text(tender['status']),
                    backgroundColor: _getStatusColor(tender['status']),
                  ),
                  onTap: () => _showTenderDetails(tender),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'open':
        return Colors.green;
      case 'pending':
      case 'in progress':
        return Colors.orange;
      case 'suspended':
      case 'expired':
      case 'closed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifications'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.warning, color: Colors.orange),
              title: Text('System maintenance scheduled'),
              subtitle: Text('Tomorrow at 2:00 AM'),
            ),
            ListTile(
              leading: Icon(Icons.info, color: Colors.blue),
              title: Text('New user registrations: 15'),
              subtitle: Text('Today'),
            ),
          ],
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

  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New User'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Full Name')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Email')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Phone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Add')),
        ],
      ),
    );
  }

  void _showReportsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Reports'),
        content: const Text('Choose the type of report you want to generate.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('User Report')),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Activity Report')),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Financial Report')),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Settings'),
        content: const Text('Configure system-wide settings.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showNotificationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Notification'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Title')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Message'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Send')),
        ],
      ),
    );
  }

  void _showAllActivity() {
    // Navigate to detailed activity screen
  }

  void _handleUserAction(String action, Map<String, dynamic> user) {
    // Handle user actions (edit, suspend, delete)
  }

  void _showComplaintDetails(Map<String, dynamic> complaint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(complaint['subject']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('From: ${complaint['user']}'),
            Text('Priority: ${complaint['priority']}'),
            Text('Status: ${complaint['status']}'),
            Text('Date: ${complaint['date']}'),
            const SizedBox(height: 12),
            const Text('Description:'),
            const Text('Sample complaint description would appear here...'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Resolve')),
        ],
      ),
    );
  }

  void _showTenderDetails(Map<String, dynamic> tender) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${tender['crop']} Tender'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Farmer: ${tender['farmer']}'),
            Text('Quantity: ${tender['quantity']}'),
            Text('Price: ${tender['price']}'),
            Text('Status: ${tender['status']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          if (tender['status'] == 'Pending')
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Approve')),
        ],
      ),
    );
  }

  Widget _buildSelectedPage() {
    switch (_selectedIndex) {
      case 1:
        return _buildAnalyticsPage();
      case 2:
        return _buildSettingsPage();
      case 3:
        return _buildHelpPage();
      default:
        return _buildOverviewTab();
    }
  }

  Widget _buildAnalyticsPage() {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1)); 
        setState(() {});
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnalyticsOverview(),
            const SizedBox(height: 20),
            _buildUserGrowthChart(),
            const SizedBox(height: 20),
            _buildActivityChart(),
            const SizedBox(height: 20),
            _buildRevenueChart(),
            const SizedBox(height: 20),
            _buildAnalyticsStats(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsOverview() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Platform Analytics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildAnalyticsCard('Total Revenue', '৳${AppFormatters.formatCurrency(_mockStats['monthlyRevenue'])}', Icons.monetization_on, Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAnalyticsCard('Active Sessions', '342', Icons.people_outline, Colors.blue),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildAnalyticsCard('Avg. Response Time', '2.3s', Icons.timer, Colors.orange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAnalyticsCard('Success Rate', '94.7%', Icons.check_circle, Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserGrowthChart() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'User Growth (Last 6 Months)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              child: CustomPaint(
                size: const Size(double.infinity, 200),
                painter: LineChartPainter([120, 150, 180, 220, 280, 350]),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text('Jan', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Feb', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Mar', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Apr', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('May', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Jun', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityChart() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'User Activity Distribution',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 150,
                    child: CustomPaint(
                      size: const Size(150, 150),
                      painter: PieChartPainter(),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLegendItem('Farmers', '52%', const Color(0xFF4CAF50)),
                      _buildLegendItem('Sellers', '28%', const Color(0xFF2196F3)),
                      _buildLegendItem('Researchers', '20%', const Color(0xFFFF9800)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, String percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text('$label ($percentage)'),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Revenue Trend',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              height: 180,
              child: CustomPaint(
                size: const Size(double.infinity, 180),
                painter: BarChartPainter([15000, 18000, 22000, 25000, 28000, 25000]),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text('Jan', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Feb', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Mar', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Apr', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('May', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Jun', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsStats() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Key Performance Indicators',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildKPIItem('Daily Active Users', '892', Icons.person_outline, Colors.blue)),
                Expanded(child: _buildKPIItem('Orders Today', '47', Icons.shopping_cart, Colors.green)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildKPIItem('Conversion Rate', '3.2%', Icons.trending_up, Colors.orange)),
                Expanded(child: _buildKPIItem('User Satisfaction', '4.7/5', Icons.star, Colors.amber)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKPIItem(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSystemSettings(),
          const SizedBox(height: 20),
          _buildUserManagementSettings(),
          const SizedBox(height: 20),
          _buildNotificationSettings(),
          const SizedBox(height: 20),
          _buildSecuritySettings(),
          const SizedBox(height: 20),
          _buildAppConfiguration(),
        ],
      ),
    );
  }

  Widget _buildSystemSettings() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'System Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSettingsItem(
              'Database Management',
              'Configure database connections and backups',
              Icons.storage,
              () => _showDatabaseSettings(),
            ),
            _buildSettingsItem(
              'Server Configuration',
              'Manage server settings and performance',
              Icons.settings_applications,
              () => _showServerSettings(),
            ),
            _buildSettingsItem(
              'System Maintenance',
              'Schedule maintenance and updates',
              Icons.build,
              () => _showMaintenanceSettings(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserManagementSettings() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'User Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSettingsItem(
              'Role Permissions',
              'Configure user roles and permissions',
              Icons.admin_panel_settings,
              () => _showRoleSettings(),
            ),
            _buildSettingsItem(
              'Account Policies',
              'Set account creation and verification policies',
              Icons.policy,
              () => _showAccountPolicies(),
            ),
            _buildSettingsItem(
              'User Verification',
              'Manage user verification requirements',
              Icons.verified_user,
              () => _showVerificationSettings(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notification Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildToggleSettingsItem(
              'Push Notifications',
              'Enable system-wide push notifications',
              Icons.notifications,
              true,
              (value) => setState(() {}),
            ),
            _buildToggleSettingsItem(
              'Email Notifications',
              'Enable email notifications for users',
              Icons.email,
              true,
              (value) => setState(() {}),
            ),
            _buildToggleSettingsItem(
              'SMS Notifications',
              'Enable SMS notifications for critical updates',
              Icons.sms,
              false,
              (value) => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySettings() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Security Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSettingsItem(
              'Two-Factor Authentication',
              'Configure 2FA requirements for admin users',
              Icons.security,
              () => _show2FASettings(),
            ),
            _buildSettingsItem(
              'Password Policies',
              'Set password complexity requirements',
              Icons.lock,
              () => _showPasswordPolicies(),
            ),
            _buildSettingsItem(
              'Session Management',
              'Configure session timeouts and security',
              Icons.timer,
              () => _showSessionSettings(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppConfiguration() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'App Configuration',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSettingsItem(
              'App Features',
              'Enable/disable app features and modules',
              Icons.featured_play_list,
              () => _showFeatureSettings(),
            ),
            _buildSettingsItem(
              'Market Rates',
              'Configure crop price update frequency',
              Icons.attach_money,
              () => _showMarketSettings(),
            ),
            _buildSettingsItem(
              'Content Moderation',
              'Set content filtering and moderation rules',
              Icons.content_paste,
              () => _showModerationSettings(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF4CAF50)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildToggleSettingsItem(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF4CAF50)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF4CAF50),
        ),
      ),
    );
  }

  Widget _buildHelpPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHelpOverview(),
          const SizedBox(height: 20),
          _buildFAQSection(),
          const SizedBox(height: 20),
          _buildSupportOptions(),
          const SizedBox(height: 20),
          _buildDocumentation(),
          const SizedBox(height: 20),
          _buildSystemStatus(),
        ],
      ),
    );
  }

  Widget _buildHelpOverview() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.help_outline, size: 40, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Admin Help Center',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Get help with admin tasks and system management',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQSection() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Frequently Asked Questions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildFAQItem(
              'How do I manage user accounts?',
              'Navigate to the Users tab to view, edit, suspend, or delete user accounts. You can also set user roles and permissions.',
            ),
            _buildFAQItem(
              'How do I handle complaints?',
              'Go to the Complaints tab to view all user complaints. You can filter by status, priority, and respond to each complaint.',
            ),
            _buildFAQItem(
              'How do I monitor system performance?',
              'Use the Analytics page to view system metrics, user activity, and performance indicators. Check the System Status for real-time monitoring.',
            ),
            _buildFAQItem(
              'How do I backup system data?',
              'Access Database Management in Settings to schedule automated backups or perform manual backups of critical data.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title: Text(question, style: const TextStyle(fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(answer, style: const TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }

  Widget _buildSupportOptions() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact Support',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSupportCard(
                    'Technical Support',
                    'Get help with technical issues',
                    Icons.build,
                    Colors.blue,
                    () => _contactTechnicalSupport(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSupportCard(
                    'Live Chat',
                    'Chat with support team',
                    Icons.chat,
                    Colors.green,
                    () => _startLiveChat(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSupportCard(
                    'Report Bug',
                    'Report system bugs',
                    Icons.bug_report,
                    Colors.red,
                    () => _reportBug(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSupportCard(
                    'Feature Request',
                    'Request new features',
                    Icons.lightbulb,
                    Colors.orange,
                    () => _requestFeature(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      color: color.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentation() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Documentation & Guides',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildDocItem(
              'Admin User Guide',
              'Complete guide for admin operations',
              Icons.book,
              () => _openAdminGuide(),
            ),
            _buildDocItem(
              'API Documentation',
              'Technical API reference and examples',
              Icons.code,
              () => _openAPIDoc(),
            ),
            _buildDocItem(
              'System Architecture',
              'Overview of system components and design',
              Icons.architecture,
              () => _openSystemDoc(),
            ),
            _buildDocItem(
              'Troubleshooting Guide',
              'Common issues and solutions',
              Icons.healing,
              () => _openTroubleshootingGuide(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF4CAF50)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSystemStatus() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'System Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatusItem('Database', 'Operational', Colors.green, Icons.check_circle),
            _buildStatusItem('API Services', 'Operational', Colors.green, Icons.check_circle),
            _buildStatusItem('File Storage', 'Operational', Colors.green, Icons.check_circle),
            _buildStatusItem('Notification Service', 'Maintenance', Colors.orange, Icons.warning),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _refreshSystemStatus(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh Status'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(String service, String status, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(service)),
          Text(
            status,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // Settings dialog methods
  void _showDatabaseSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Database Management'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.backup),
              title: Text('Backup Database'),
              subtitle: Text('Create a backup of all data'),
            ),
            ListTile(
              leading: Icon(Icons.restore),
              title: Text('Restore Database'),
              subtitle: Text('Restore from a previous backup'),
            ),
            ListTile(
              leading: Icon(Icons.cleaning_services),
              title: Text('Clean Database'),
              subtitle: Text('Remove old and unused data'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showServerSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Server Configuration'),
        content: const Text('Server configuration options would be displayed here.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showMaintenanceSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Maintenance'),
        content: const Text('Schedule maintenance windows and system updates.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showRoleSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Role Permissions'),
        content: const Text('Configure user roles and their permissions.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showAccountPolicies() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Account Policies'),
        content: const Text('Set policies for account creation and verification.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showVerificationSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Database Management'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Fix user verification issues that prevent sign-in:'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _fixUserVerificationIssues(),
              icon: const Icon(Icons.build_circle),
              label: const Text('Fix All Users (Set isVerified = true)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This will update all users with isVerified=false to isVerified=true, allowing them to sign in.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Text('Initialize sample data for testing:'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _initializeSampleData(),
              icon: const Icon(Icons.add_box),
              label: const Text('Add Sample Products'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This will add sample products to test the marketplace functionality.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _createSampleUsers(),
              icon: const Icon(Icons.person_add),
              label: const Text('Create Sample Users'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Creates test farmer, seller, and researcher accounts with credentials.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _fixUserVerificationIssues() async {
    try {
      // Import Firestore
      final firestore = FirebaseFirestore.instance;
      
      // Get all users with isVerified = false
      final QuerySnapshot unverifiedUsers = await firestore
          .collection('users')
          .where('isVerified', isEqualTo: false)
          .get();

      if (unverifiedUsers.docs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No users found with verification issues. All users are already verified!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        return;
      }

      // Update each user to set isVerified = true
      for (QueryDocumentSnapshot doc in unverifiedUsers.docs) {
        await doc.reference.update({
          'isVerified': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully updated ${unverifiedUsers.docs.length} users! All users can now sign in.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Close the dialog
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error fixing verification issues: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _initializeSampleData() async {
    try {
      final firestore = FirebaseFirestore.instance;
      
      // Add sample products
      final sampleProducts = [
        {
          'farmerId': 'sample_farmer_1',
          'farmerName': 'John Smith',
          'name': 'Organic Rice',
          'category': 'Grains & Cereals',
          'description': 'High quality organic rice from sustainable farming',
          'quantity': 500.0,
          'pricePerKg': 45.0,
          'unit': 'kg',
          'location': 'Dhaka',
          'imageUrls': [],
          'isAvailable': true,
          'isOrganic': true,
          'harvestDate': FieldValue.serverTimestamp(),
          'expiryDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 60))),
          'qualityGrade': 'A',
          'specifications': {'variety': 'Basmati', 'moisture': '12%'},
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        {
          'farmerId': 'sample_farmer_2',
          'farmerName': 'Ahmed Hassan',
          'name': 'Fresh Tomatoes',
          'category': 'Vegetables',
          'description': 'Fresh, juicy tomatoes perfect for cooking',
          'quantity': 200.0,
          'pricePerKg': 25.0,
          'unit': 'kg',
          'location': 'Chittagong',
          'imageUrls': [],
          'isAvailable': true,
          'isOrganic': false,
          'harvestDate': FieldValue.serverTimestamp(),
          'expiryDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 14))),
          'qualityGrade': 'A',
          'specifications': {'variety': 'Roma', 'size': 'Medium'},
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        {
          'farmerId': 'sample_farmer_3',
          'farmerName': 'Rashida Begum',
          'name': 'Premium Wheat',
          'category': 'Grains & Cereals',
          'description': 'Premium quality wheat grain for flour production',
          'quantity': 1000.0,
          'pricePerKg': 32.0,
          'unit': 'kg',
          'location': 'Sylhet',
          'imageUrls': [],
          'isAvailable': true,
          'isOrganic': true,
          'harvestDate': FieldValue.serverTimestamp(),
          'expiryDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 90))),
          'qualityGrade': 'A',
          'specifications': {'protein': '12.5%', 'gluten': 'High'},
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      ];

      for (var product in sampleProducts) {
        await firestore.collection('products').add(product);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully added ${sampleProducts.length} sample products!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding sample data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createSampleUsers() async {
    try {
      final auth = firebase_auth.FirebaseAuth.instance;
      final firestore = FirebaseFirestore.instance;
      
      // Sample users with credentials
      final sampleUsers = [
        {
          'email': 'farmer@test.com',
          'password': 'farmer123',
          'fullName': 'John Smith',
          'phoneNumber': '+8801712345678',
          'userType': 'farmer',
          'division': 'Dhaka',
          'address': '123 Farm Road, Dhaka'
        },
        {
          'email': 'seller@test.com',
          'password': 'seller123',
          'fullName': 'Ahmed Hassan',
          'phoneNumber': '+8801787654321',
          'userType': 'seller',
          'division': 'Chittagong',
          'address': '456 Market Street, Chittagong'
        },
        {
          'email': 'researcher@test.com',
          'password': 'research123',
          'fullName': 'Dr. Rashida Begum',
          'phoneNumber': '+8801634567890',
          'userType': 'researcher',
          'division': 'Sylhet',
          'address': '789 University Avenue, Sylhet'
        }
      ];

      int createdCount = 0;
      List<String> credentials = [];

      for (var userData in sampleUsers) {
        try {
          // Check if user already exists
          final existingUsers = await firestore
              .collection('users')
              .where('email', isEqualTo: userData['email'])
              .get();

          if (existingUsers.docs.isEmpty) {
            // Create Firebase Auth user
            final userCredential = await auth.createUserWithEmailAndPassword(
              email: userData['email']!,
              password: userData['password']!,
            );

            // Create user profile in Firestore
            await firestore.collection('users').doc(userCredential.user!.uid).set({
              'uid': userCredential.user!.uid,
              'email': userData['email'],
              'fullName': userData['fullName'],
              'phoneNumber': userData['phoneNumber'],
              'userType': userData['userType'],
              'profileImageUrl': '',
              'address': userData['address'],
              'city': userData['division'],
              'state': '',
              'pinCode': '',
              'isVerified': true,
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            });

            // Update display name
            await userCredential.user!.updateDisplayName(userData['fullName']!);

            createdCount++;
            credentials.add('${userData['userType']?.toUpperCase()}: ${userData['email']} / ${userData['password']}');
          }
        } catch (e) {
          print('Error creating user ${userData['email']}: $e');
        }
      }

      if (mounted) {
        if (createdCount > 0) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Sample Users Created ($createdCount)'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Test credentials:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...credentials.map((cred) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(cred, style: const TextStyle(fontFamily: 'monospace')),
                  )),
                  const SizedBox(height: 12),
                  const Text('You can now use these credentials to test login functionality.', 
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sample users already exist or failed to create'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        Navigator.pop(context);
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating sample users: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _show2FASettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Two-Factor Authentication'),
        content: const Text('Configure 2FA settings for enhanced security.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showPasswordPolicies() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Password Policies'),
        content: const Text('Set password complexity and security requirements.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showSessionSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Session Management'),
        content: const Text('Configure session timeouts and security policies.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showFeatureSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('App Features'),
        content: const Text('Enable or disable specific app features and modules.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showMarketSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Market Rate Settings'),
        content: const Text('Configure crop price update frequency and sources.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showModerationSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Content Moderation'),
        content: const Text('Set content filtering and moderation rules.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  // Help support methods
  void _contactTechnicalSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Technical Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Email: admin-support@agripulse.com'),
            SizedBox(height: 8),
            Text('Phone: +880-1234-567890'),
            SizedBox(height: 8),
            Text('Hours: 24/7 Support Available'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Send Email')),
        ],
      ),
    );
  }

  void _startLiveChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Live Chat'),
        content: const Text('Starting chat session with support team...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }

  void _reportBug() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Bug'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Bug Title')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Description'), maxLines: 3),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Steps to Reproduce'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Submit')),
        ],
      ),
    );
  }

  void _requestFeature() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Feature Request'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Feature Title')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Description'), maxLines: 3),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Business Justification'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Submit')),
        ],
      ),
    );
  }

  void _openAdminGuide() {
    // In a real app, this would open a web view or PDF viewer
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin User Guide'),
        content: const Text('Opening admin user guide...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _openAPIDoc() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API Documentation'),
        content: const Text('Opening API documentation...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _openSystemDoc() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Architecture'),
        content: const Text('Opening system architecture documentation...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _openTroubleshootingGuide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Troubleshooting Guide'),
        content: const Text('Opening troubleshooting guide...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _refreshSystemStatus() {
    // Simulate refreshing system status
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Status'),
        content: const Text('Refreshing system status...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

// Custom painters for charts
class LineChartPainter extends CustomPainter {
  final List<double> data;

  LineChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height - (data[i] / 400 * size.height);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // Draw points
    final pointPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height - (data[i] / 400 * size.height);
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PieChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    final paint1 = Paint()..color = const Color(0xFF4CAF50);
    final paint2 = Paint()..color = const Color(0xFF2196F3);
    final paint3 = Paint()..color = const Color(0xFFFF9800);

    // Farmers: 52% (187.2 degrees)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -90 * 3.14159 / 180,
      187.2 * 3.14159 / 180,
      true,
      paint1,
    );

    // Sellers: 28% (100.8 degrees) 
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      97.2 * 3.14159 / 180,
      100.8 * 3.14159 / 180,
      true,
      paint2,
    );

    // Researchers: 20% (72 degrees)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      198 * 3.14159 / 180,
      72 * 3.14159 / 180,
      true,
      paint3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BarChartPainter extends CustomPainter {
  final List<double> data;

  BarChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF4CAF50);
    final barWidth = size.width / data.length - 10;

    for (int i = 0; i < data.length; i++) {
      final x = i * (size.width / data.length) + 5;
      final barHeight = (data[i] / 30000) * size.height;
      final y = size.height - barHeight;

      canvas.drawRect(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}