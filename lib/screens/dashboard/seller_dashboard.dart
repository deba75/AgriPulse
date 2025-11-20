import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/payment.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/payment_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/dashboard_widgets.dart';
import '../../utils/formatters.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';
import '../products/browse_products_screen.dart';

class SellerDashboard extends StatefulWidget {
  const SellerDashboard({super.key});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard> {
  int _selectedIndex = 0;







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
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        // Initialize order stream if needed
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (authProvider.user != null) {
          orderProvider.streamSellerOrders(authProvider.user!.id);
        }
        
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: _selectedIndex == 0 ? AppBar(
            title: const Text('Seller Dashboard'),
            backgroundColor: const Color(0xFF1976D2),
            foregroundColor: Colors.white,
            elevation: 2,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                tooltip: 'Sign Out',
                onPressed: () async {
                  final authProvider = Provider.of<AuthProvider>(context, listen: false);
                  await authProvider.signOut();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ) : null,
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              _buildDashboardOverview(orderProvider),
              _buildProductBrowsing(),
              _buildOrderManagement(orderProvider),
              _buildPaymentHistory(),
              _buildComplaintsTab(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF4CAF50),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Products'),
              BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Orders'),
              BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Payments'),
              BottomNavigationBarItem(icon: Icon(Icons.support), label: 'Support'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDashboardOverview(OrderProvider orderProvider) {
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
            _buildStatsGrid(orderProvider),
            const SizedBox(height: 20),
            _buildQuickActions(),
            const SizedBox(height: 20),
            _buildRecentOrders(orderProvider),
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
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Find the best crops for your business',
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

  Widget _buildStatsGrid(OrderProvider orderProvider) {
    final totalOrders = orderProvider.orders.length;
    final completedOrders = orderProvider.completedOrders.length;
    final pendingOrders = orderProvider.pendingOrders.length;
    final totalSpent = orderProvider.orders.fold<double>(0, (sum, order) => sum + order.totalAmount);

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
                    title: 'Browse Products',
                    subtitle: 'Find products to purchase',
                    icon: Icons.shopping_bag,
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

  Widget _buildRecentOrders(OrderProvider orderProvider) {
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
              children: orderProvider.orders
                  .where((order) => order.status != AppConstants.orderStatusCancelled)
                  .take(3)
                  .map((order) => _buildOrderItemFromModel(order))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemFromModel(order) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _getOrderStatusColor(order.status),
            child: const Icon(Icons.shopping_cart, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.cropType} - ${order.quantity}kg', 
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 2),
                // Farmer name with icon for better visibility
                Row(
                  children: [
                    Icon(Icons.person, size: 12, color: Colors.blue[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Farmer: ${order.farmerName}',
                        style: TextStyle(
                          fontSize: 12, 
                          color: Colors.blue[700],
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                Text(
                  order.createdAt.toString().split(' ')[0], 
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '৳${AppFormatters.formatCurrency(order.totalAmount)}', 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  order.status, 
                  style: TextStyle(fontSize: 11, color: _getOrderStatusColor(order.status)),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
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
              children: [const Center(child: Text('Tender data will be loaded from TenderProvider', style: TextStyle(color: Colors.grey)))],
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildProductBrowsing() {
    return const BrowseProductsScreen();
  }

  Widget _buildOrderManagement(OrderProvider orderProvider) {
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
        child: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : orderProvider.orders.where((order) => order.status != AppConstants.orderStatusCancelled).isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No orders yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Your orders will appear here', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orderProvider.orders.where((order) => order.status != AppConstants.orderStatusCancelled).length,
          itemBuilder: (context, index) {
            final filteredOrders = orderProvider.orders.where((order) => order.status != AppConstants.orderStatusCancelled).toList();
            final order = filteredOrders[index];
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
                          backgroundColor: _getOrderStatusColor(order.status),
                          child: const Icon(Icons.shopping_cart, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order ${order.id}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                '${order.cropType} - ${order.quantity}kg',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              const SizedBox(height: 2),
                              // Farmer name with icon for better visibility
                              Row(
                                children: [
                                  Icon(Icons.person, size: 14, color: Colors.blue[600]),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      'Farmer: ${order.farmerName}',
                                      style: TextStyle(
                                        color: Colors.blue[700],
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '৳${AppFormatters.formatCurrency(order.totalAmount)}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _getOrderStatusColor(order.status),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  order.status,
                                  style: const TextStyle(fontSize: 10, color: Colors.white),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Order Date: ${order.createdAt.toString().split(' ')[0]}',
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            order.status == AppConstants.orderStatusDelivered 
                              ? 'Delivered: ${order.deliveryDate?.toString().split(' ')[0] ?? 'N/A'}'
                              : 'Status: ${order.status}',
                            style: const TextStyle(fontSize: 12),
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showOrderDetailsFromModel(order),
                            child: const Text('View Details'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (order.status == AppConstants.orderStatusPending)
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _cancelOrderFromProvider(order, orderProvider),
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
    return Consumer<PaymentProvider>(
      builder: (context, paymentProvider, child) {
        // Initialize payment stream if needed
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (authProvider.user != null && paymentProvider.payments.isEmpty) {
          paymentProvider.streamUserPayments(authProvider.user!.id, AppConstants.roleSeller);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Payment History'),
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
          ),
          body: paymentProvider.isLoading && paymentProvider.payments.isEmpty
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF4CAF50)))
              : paymentProvider.payments.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.payment_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No payments yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      SizedBox(height: 8),
                      Text('Your payment history will appear here', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF4CAF50),
                  onRefresh: () async {
                    if (authProvider.user != null) {
                      paymentProvider.streamUserPayments(authProvider.user!.id, AppConstants.roleSeller);
                    }
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: paymentProvider.payments.length,
                    itemBuilder: (context, index) {
                      final payment = paymentProvider.payments[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getPaymentStatusColor(payment.status),
                            child: const Icon(Icons.payment, color: Colors.white),
                          ),
                          title: Text('Payment ${payment.id.substring(0, 8)}...'),
                          subtitle: Text(
                            'To: ${payment.farmerName} • ${payment.method} • ${payment.createdAt.toString().split(' ')[0]}',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                          trailing: SizedBox(
                            width: 120,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '৳${AppFormatters.formatCurrency(payment.amount)}',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getPaymentStatusColor(payment.status),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    payment.status,
                                    style: const TextStyle(fontSize: 10, color: Colors.white),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          onTap: () => _showRealPaymentDetails(payment),
                        ),
                      );
                    },
                  ),
                ),
        );
      },
    );
  }

  Widget _buildComplaintsTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support & Complaints'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.grey[100],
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
                  child: const Icon(Icons.report_problem, color: Colors.blue),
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

  // Profile tab removed - sign out moved to main AppBar

  Color _getOrderStatusColor(String status) {
    switch (status) {
      case AppConstants.orderStatusDelivered:
        return Colors.green;
      case AppConstants.orderStatusShipped:
        return Colors.blue;
      case AppConstants.orderStatusPaid:
        return Colors.blue.shade300;
      case AppConstants.orderStatusPending:
        return Colors.orange;
      case AppConstants.orderStatusCancelled:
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







  void _showOrderDetailsFromModel(order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order ${order.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Farmer: ${order.farmerName}'),
            Text('Crop: ${order.cropType}'),
            Text('Quantity: ${order.quantity}kg'),
            Text('Total: ৳${AppFormatters.formatCurrency(order.totalAmount)}'),
            Text('Status: ${order.status}'),
            Text('Order Date: ${order.createdAt.toString().split(' ')[0]}'),
            if (order.status == AppConstants.orderStatusDelivered && order.deliveryDate != null)
              Text('Delivered: ${order.deliveryDate!.toString().split(' ')[0]}')
            else if (order.status != AppConstants.orderStatusDelivered)
              Text('Status: ${order.status}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showRealPaymentDetails(Payment payment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Payment ${payment.id.substring(0, 8)}...'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Payment ID', payment.id),
            _buildDetailRow('Farmer', payment.farmerName),
            _buildDetailRow('Amount', '৳${AppFormatters.formatCurrency(payment.amount)}'),
            _buildDetailRow('Method', payment.method),
            _buildDetailRow('Status', payment.status),
            _buildDetailRow('Date', payment.createdAt.toString().split(' ')[0]),
            if (payment.transactionId != null && payment.transactionId!.isNotEmpty)
              _buildDetailRow('Transaction ID', payment.transactionId!),
            if (payment.notes != null && payment.notes!.isNotEmpty)
              _buildDetailRow('Notes', payment.notes!),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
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



  void _cancelOrderFromProvider(order, OrderProvider orderProvider) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: Text('Are you sure you want to cancel order ${order.id}?\n\nThis will:\n• Restore product quantities to inventory\n• Remove payment records\n• Cancel the order'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (shouldCancel == true) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
      
      final success = await orderProvider.cancelOrder(
        order.id,
        restoreProductQuantities: productProvider.restoreProductQuantities,
        deletePaymentsByOrderId: paymentProvider.deletePaymentsByOrderId,
      );
      
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Order cancelled successfully. Products restored to inventory and payments removed.'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to cancel order: ${orderProvider.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}