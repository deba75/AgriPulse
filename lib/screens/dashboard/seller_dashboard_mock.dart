import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dashboard_widgets.dart';
import '../../utils/formatters.dart';
import '../auth/login_screen.dart';

class SellerDashboard extends StatefulWidget {
  const SellerDashboard({super.key});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard> {
  int _selectedIndex = 0;

  // Mock data for demo purposes
  final List<Map<String, dynamic>> _mockTenders = [
    {
      'id': 'T001',
      'farmerName': 'John Smith',
      'cropType': 'Rice',
      'quantity': 500.0,
      'pricePerKg': 25.0,
      'location': 'Dhaka',
      'expiryDate': '2024-03-25',
      'description': 'High quality rice from organic farming'
    },
    {
      'id': 'T002',
      'farmerName': 'Ahmed Hassan',
      'cropType': 'Wheat',
      'quantity': 300.0,
      'pricePerKg': 30.0,
      'location': 'Chittagong',
      'expiryDate': '2024-03-27',
      'description': 'Premium wheat grain'
    },
    {
      'id': 'T003',
      'farmerName': 'Rashida Begum',
      'cropType': 'Corn',
      'quantity': 200.0,
      'pricePerKg': 28.0,
      'location': 'Sylhet',
      'expiryDate': '2024-03-30',
      'description': 'Fresh corn harvest'
    },
  ];

  final List<Map<String, dynamic>> _mockOrders = [
    {
      'id': 'O001',
      'farmerName': 'John Smith',
      'cropType': 'Rice',
      'quantity': 100.0,
      'totalAmount': 2500.0,
      'status': 'delivered',
      'orderDate': '2024-03-08',
      'deliveryDate': '2024-03-12'
    },
    {
      'id': 'O002',
      'farmerName': 'Ahmed Hassan',
      'cropType': 'Wheat',
      'quantity': 50.0,
      'totalAmount': 1500.0,
      'status': 'processing',
      'orderDate': '2024-03-14',
      'expectedDelivery': '2024-03-18'
    },
    {
      'id': 'O003',
      'farmerName': 'Rashida Begum',
      'cropType': 'Corn',
      'quantity': 75.0,
      'totalAmount': 2100.0,
      'status': 'pending',
      'orderDate': '2024-03-15',
      'expectedDelivery': '2024-03-20'
    },
  ];

  final List<Map<String, dynamic>> _mockPayments = [
    {
      'id': 'P001',
      'orderId': 'O001',
      'amount': 2500.0,
      'method': 'bKash',
      'status': 'completed',
      'date': '2024-03-12'
    },
    {
      'id': 'P002',
      'orderId': 'O002',
      'amount': 1500.0,
      'method': 'Bank Transfer',
      'status': 'pending',
      'date': '2024-03-14'
    },
  ];

  final List<Map<String, dynamic>> _mockComplaints = [
    {
      'id': 'C001',
      'title': 'Quality Issue',
      'description': 'Received damaged goods in order O001',
      'status': 'resolved',
      'createdAt': '2024-03-10',
      'resolvedAt': '2024-03-13',
      'category': 'Quality'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardOverview(),
          _buildTenderBrowsing(),
          _buildOrderManagement(),
          _buildPaymentHistory(),
          _buildComplaintsTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4CAF50),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Browse'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Payments'),
          BottomNavigationBarItem(icon: Icon(Icons.support), label: 'Support'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDashboardOverview() {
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
            const SizedBox(height: 40),
            _buildWelcomeCard(),
            const SizedBox(height: 20),
            _buildStatsGrid(),
            const SizedBox(height: 20),
            _buildQuickActions(),
            const SizedBox(height: 20),
            _buildRecentOrders(),
            const SizedBox(height: 20),
            _buildAvailableTenders(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white,
              child: Icon(Icons.business, size: 30, color: Color(0xFF2196F3)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, ${user?.name ?? 'Seller'}!',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Find the best crops for your business',
                    style: const TextStyle(fontSize: 14, color: Colors.green),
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
    final totalOrders = _mockOrders.length;
    final completedOrders = _mockOrders.where((o) => o['status'] == 'delivered').length;
    final pendingOrders = _mockOrders.where((o) => o['status'] == 'pending').length;
    final totalSpent = _mockPayments.fold<double>(0, (sum, payment) => sum + payment['amount']);

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        StatsCard(
          title: 'Total Orders',
          value: totalOrders.toString(),
          icon: Icons.shopping_cart,
          color: Colors.blue,
        ),
        StatsCard(
          title: 'Completed',
          value: completedOrders.toString(),
          icon: Icons.check_circle,
          color: Colors.green,
        ),
        StatsCard(
          title: 'Pending',
          value: pendingOrders.toString(),
          icon: Icons.pending,
          color: Colors.orange,
        ),
        StatsCard(
          title: 'Total Spent',
          value: '৳${AppFormatters.formatCurrency(totalSpent)}',
          icon: Icons.account_balance_wallet,
          color: Colors.purple,
        ),
      ],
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
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    title: 'Browse Tenders',
                    subtitle: 'Find crops to purchase',
                    icon: Icons.search,
                    color: Colors.blue,
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionCard(
                    title: 'My Orders',
                    subtitle: 'View and manage orders',
                    icon: Icons.list_alt,
                    color: Colors.green,
                    onTap: () => setState(() => _selectedIndex = 2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    title: 'Payment History',
                    subtitle: 'View transaction history',
                    icon: Icons.payment,
                    color: Colors.purple,
                    onTap: () => setState(() => _selectedIndex = 3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionCard(
                    title: 'Get Support',
                    subtitle: 'Report issues or get help',
                    icon: Icons.help,
                    color: Colors.red,
                    onTap: () => setState(() => _selectedIndex = 4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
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
                  'Recent Orders',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedIndex = 2),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: _mockOrders.take(3).map((order) => _buildOrderItem(order)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> order) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _getOrderStatusColor(order['status']),
            child: const Icon(Icons.shopping_cart, size: 16, color: Colors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${order['cropType']} - ${order['quantity']}kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${order['farmerName']} • ${order['orderDate']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('৳${AppFormatters.formatCurrency(order['totalAmount'])}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(order['status'], style: TextStyle(fontSize: 12, color: _getOrderStatusColor(order['status']))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableTenders() {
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
                  'Available Tenders',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedIndex = 1),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: _mockTenders.take(3).map((tender) => _buildTenderItem(tender)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTenderItem(Map<String, dynamic> tender) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.agriculture, color: Color(0xFF4CAF50)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${tender['cropType']} - ${tender['quantity']}kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${tender['farmerName']} • ${tender['location']}', style: const TextStyle(fontSize: 12, color: Colors.blue)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('৳${tender['pricePerKg']}/kg', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              Text('Expires: ${tender['expiryDate']}', style: const TextStyle(fontSize: 10, color: Colors.red)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTenderBrowsing() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Tenders'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search crops...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showFilterDialog(),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.delayed(const Duration(seconds: 1));
                setState(() {});
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _mockTenders.length,
                itemBuilder: (context, index) {
                  final tender = _mockTenders[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.agriculture, color: Color(0xFF4CAF50)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${tender['cropType']} - ${tender['quantity']}kg',
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    Text('By ${tender['farmerName']}'),
                                    Text('${tender['location']} • Expires: ${tender['expiryDate']}'),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '৳${tender['pricePerKg']}/kg',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
                                  Text('Total: ৳${AppFormatters.formatCurrency(tender['quantity'] * tender['pricePerKg'])}'),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(tender['description']),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _showTenderDetails(tender),
                                  child: const Text('View Details'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _showOrderDialog(tender),
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50)),
                                  child: const Text('Order Now'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderManagement() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
          setState(() {});
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _mockOrders.length,
          itemBuilder: (context, index) {
            final order = _mockOrders[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _getOrderStatusColor(order['status']),
                          child: const Icon(Icons.shopping_cart, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order ${order['id']}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text('${order['cropType']} - ${order['quantity']}kg'),
                              Text('From ${order['farmerName']}'),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '৳${AppFormatters.formatCurrency(order['totalAmount'])}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Chip(
                              label: Text(order['status']),
                              backgroundColor: _getOrderStatusColor(order['status']),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Order Date: ${order['orderDate']}'),
                        const Spacer(),
                        if (order['status'] == 'delivered')
                          Text('Delivered: ${order['deliveryDate']}')
                        else
                          Text('Expected: ${order['expectedDelivery']}'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showOrderDetails(order),
                            child: const Text('View Details'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (order['status'] == 'pending')
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _cancelOrder(order),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              child: const Text('Cancel'),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaymentHistory() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment History'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
          setState(() {});
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _mockPayments.length,
          itemBuilder: (context, index) {
            final payment = _mockPayments[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getPaymentStatusColor(payment['status']),
                  child: const Icon(Icons.payment, color: Colors.white),
                ),
                title: Text('Payment ${payment['id']}'),
                subtitle: Text('Order ${payment['orderId']} • ${payment['method']} • ${payment['date']}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '৳${AppFormatters.formatCurrency(payment['amount'])}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Chip(
                      label: Text(payment['status']),
                      backgroundColor: _getPaymentStatusColor(payment['status']),
                    ),
                  ],
                ),
                onTap: () => _showPaymentDetails(payment),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildComplaintsTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support & Complaints'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateComplaintDialog(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
          setState(() {});
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _mockComplaints.length,
          itemBuilder: (context, index) {
            final complaint = _mockComplaints[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getComplaintStatusColor(complaint['status']),
                  child: const Icon(Icons.report_problem, color: Colors.white),
                ),
                title: Text(complaint['title']),
                subtitle: Text('${complaint['category']} • ${complaint['createdAt']}'),
                trailing: Chip(
                  label: Text(complaint['status']),
                  backgroundColor: _getComplaintStatusColor(complaint['status']),
                ),
                onTap: () => _showComplaintDetails(complaint),
              ),
            );
          },
        ),
      ),
    );
       }

  Widget _buildProfileTab() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      backgroundColor: Color(0xFF2196F3),
                      child: Icon(Icons.business, size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'Seller Name',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.email ?? 'seller@example.com',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit),
                    title: const Text('Edit Profile'),
                    subtitle: const Text('Update your profile details'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _showEditProfileDialog(),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.email),
                    title: const Text('Email'),
                    subtitle: Text(user?.email ?? 'seller@example.com'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.location_on),
                    title: const Text('Address'),
                    subtitle: Text(user?.address ?? 'Dhaka, Bangladesh'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.phone),
                    title: const Text('Phone'),
                    subtitle: Text(user?.phone ?? '+880123456789'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getOrderStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'processing':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getPaymentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getComplaintStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Tenders'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Crop Type')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Location')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Max Price')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Clear')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Apply')),
        ],
      ),
    );
  }

  void _showTenderDetails(Map<String, dynamic> tender) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${tender['cropType']} Tender'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Farmer: ${tender['farmerName']}'),
            Text('Quantity: ${tender['quantity']}kg'),
            Text('Price: ৳${tender['pricePerKg']}/kg'),
            Text('Location: ${tender['location']}'),
            Text('Expires: ${tender['expiryDate']}'),
            const SizedBox(height: 12),
            Text('Description: ${tender['description']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () {
            Navigator.pop(context);
            _showOrderDialog(tender);
          }, child: const Text('Order')),
        ],
      ),
    );
  }

  void _showOrderDialog(Map<String, dynamic> tender) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order ${tender['cropType']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Available: ${tender['quantity']}kg'),
            Text('Price: ৳${tender['pricePerKg']}/kg'),
            const SizedBox(height: 12),
            const TextField(
              decoration: InputDecoration(labelText: 'Quantity to order (kg)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Place Order')),
        ],
      ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order ${order['id']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Farmer: ${order['farmerName']}'),
            Text('Crop: ${order['cropType']}'),
            Text('Quantity: ${order['quantity']}kg'),
            Text('Total: ৳${order['totalAmount']}'),
            Text('Status: ${order['status']}'),
            Text('Order Date: ${order['orderDate']}'),
            if (order['status'] == 'delivered')
              Text('Delivered: ${order['deliveryDate']}')
            else
              Text('Expected: ${order['expectedDelivery']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showPaymentDetails(Map<String, dynamic> payment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Payment ${payment['id']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order: ${payment['orderId']}'),
            Text('Amount: ৳${payment['amount']}'),
            Text('Method: ${payment['method']}'),
            Text('Status: ${payment['status']}'),
            Text('Date: ${payment['date']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showCreateComplaintDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Complaint'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Subject')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Description'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Submit')),
        ],
      ),
    );
  }

  void _showComplaintDetails(Map<String, dynamic> complaint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(complaint['title']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${complaint['category']}'),
            Text('Status: ${complaint['status']}'),
            Text('Created: ${complaint['createdAt']}'),
            if (complaint['resolvedAt'] != null)
              Text('Resolved: ${complaint['resolvedAt']}'),
            const SizedBox(height: 12),
            Text('Description: ${complaint['description']}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Company Name')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Phone')),
            SizedBox(height: 12),
            TextField(decoration: InputDecoration(labelText: 'Address')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }

  void _cancelOrder(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: Text('Are you sure you want to cancel order ${order['id']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
}