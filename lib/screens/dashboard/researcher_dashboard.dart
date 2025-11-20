import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dashboard_widgets.dart';
import '../../utils/formatters.dart';
import '../auth/login_screen.dart';
import '../research/research_publish_screen.dart';
import '../research/research_profile_screen.dart';

class ResearcherDashboard extends StatefulWidget {
  const ResearcherDashboard({super.key});

  @override
  State<ResearcherDashboard> createState() => _ResearcherDashboardState();
}

class _ResearcherDashboardState extends State<ResearcherDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  // Mock data for demo purposes
  final List<Map<String, dynamic>> _mockResearchPapers = [
    {
      'id': 'RP001',
      'title': 'Sustainable Rice Farming Techniques in Bangladesh',
      'abstract': 'This research explores various sustainable farming techniques for rice cultivation in the context of Bangladesh agriculture.',
      'category': 'Crop Science',
      'status': 'published',
      'authors': ['Dr. Rahman', 'Prof. Ahmed'],
      'views': 245,
      'downloads': 45,
      'submittedAt': '2024-02-15',
      'keywords': ['rice', 'sustainable farming', 'Bangladesh'],
    },
    {
      'id': 'RP002',
      'title': 'Impact of Climate Change on Wheat Production',
      'abstract': 'An analysis of how climate change affects wheat production and possible adaptation strategies.',
      'category': 'Climate Change',
      'status': 'under_review',
      'authors': ['Dr. Sultana', 'Mr. Karim'],
      'views': 89,
      'downloads': 12,
      'submittedAt': '2024-03-01',
      'keywords': ['wheat', 'climate change', 'adaptation'],
    },
    {
      'id': 'RP003',
      'title': 'Organic Fertilizer Effects on Soil Health',
      'abstract': 'Study on the long-term effects of organic fertilizers on soil health and crop yield.',
      'category': 'Soil Science',
      'status': 'draft',
      'authors': ['Dr. Hassan'],
      'views': 0,
      'downloads': 0,
      'submittedAt': '2024-03-10',
      'keywords': ['organic fertilizer', 'soil health', 'crop yield'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Research Dashboard'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _showNotifications(),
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
            Tab(text: 'My Papers', icon: Icon(Icons.science)),
            Tab(text: 'Browse', icon: Icon(Icons.search)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildMyPapersTab(),
          _buildBrowseTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          _handleBottomNavigation(index);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4CAF50),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Publish'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPublishPaperDialog(),
        backgroundColor: const Color(0xFF4CAF50),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildOverviewTab() {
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
            _buildWelcomeCard(),
            const SizedBox(height: 20),
            _buildStatsGrid(),
            const SizedBox(height: 20),
            _buildQuickActions(),
            const SizedBox(height: 20),
            _buildRecentPapers(),
            const SizedBox(height: 20),
            _buildResearchCategories(),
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
            colors: [Color(0xFF673AB7), Color(0xFF512DA8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white,
              child: Icon(Icons.science, size: 30, color: Color(0xFF673AB7)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${user?.name ?? 'Researcher'}!',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Share your research with the agricultural community',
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

  Widget _buildStatsGrid() {
    final publishedPapers = _mockResearchPapers.where((p) => p['status'] == 'published').length;
    final pendingPapers = _mockResearchPapers.where((p) => p['status'] == 'under_review').length;
    final totalViews = _mockResearchPapers.fold<int>(0, (sum, paper) => sum + (paper['views'] as int));
    final totalDownloads = _mockResearchPapers.fold<int>(0, (sum, paper) => sum + (paper['downloads'] as int));

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        StatsCard(
          title: 'Published',
          value: publishedPapers.toString(),
          icon: Icons.publish,
          color: Colors.green,
        ),
        StatsCard(
          title: 'Under Review',
          value: pendingPapers.toString(),
          icon: Icons.pending,
          color: Colors.orange,
        ),
        StatsCard(
          title: 'Total Views',
          value: AppFormatters.formatNumber(totalViews),
          icon: Icons.visibility,
          color: Colors.blue,
        ),
        StatsCard(
          title: 'Downloads',
          value: AppFormatters.formatNumber(totalDownloads),
          icon: Icons.download,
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
                  child: _buildQuickActionCard(
                    'Publish Research',
                    'Share your research',
                    Icons.publish,
                    Colors.green,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ResearchPublishScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    'Browse Papers',
                    'Explore other research',
                    Icons.search,
                    Colors.blue,
                    () => _tabController.animateTo(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    'Analytics',
                    'View paper statistics',
                    Icons.analytics,
                    Colors.orange,
                    () => _showAnalyticsDialog(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    'Collaboration',
                    'Connect with researchers',
                    Icons.people,
                    Colors.purple,
                    () => _showCollaborationDialog(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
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
    );
  }

  Widget _buildRecentPapers() {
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
                  'Recent Papers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => _tabController.animateTo(1),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: _mockResearchPapers.take(3).map((paper) => _buildPaperItem(paper)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaperItem(Map<String, dynamic> paper) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _getStatusColor(paper['status']),
            child: Icon(_getStatusIcon(paper['status']), size: 16, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paper['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${paper['category']} • ${AppFormatters.formatDate(DateTime.parse(paper['submittedAt']))}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${paper['views']} views', style: const TextStyle(fontSize: 12)),
              Chip(
                label: Text(paper['status']),
                backgroundColor: _getStatusColor(paper['status']),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResearchCategories() {
    final categories = [
      {'name': 'Crop Science', 'count': 25, 'color': Colors.green},
      {'name': 'Climate Change', 'count': 18, 'color': Colors.blue},
      {'name': 'Soil Science', 'count': 15, 'color': Colors.brown},
      {'name': 'Agricultural Engineering', 'count': 12, 'color': Colors.orange},
    ];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Research Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((category) => Chip(
                avatar: CircleAvatar(
                  backgroundColor: category['color'] as Color,
                  child: Text(
                    (category['count'] as int).toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                label: Text(category['name'] as String),
                backgroundColor: (category['color'] as Color).withOpacity(0.1),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyPapersTab() {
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
                    hintText: 'Search your papers...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: 'All Status',
                items: ['All Status', 'Published', 'Under Review', 'Draft'].map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {},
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
              itemCount: _mockResearchPapers.length,
              itemBuilder: (context, index) {
                final paper = _mockResearchPapers[index];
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
                                    paper['title'],
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'By: ${(paper['authors'] as List).join(', ')}',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(paper['status']),
                              backgroundColor: _getStatusColor(paper['status']),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          paper['abstract'],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.category, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(paper['category'], style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 16),
                            Icon(Icons.date_range, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              AppFormatters.formatDate(DateTime.parse(paper['submittedAt'])),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text('${paper['views']} views'),
                            const SizedBox(width: 16),
                            Text('${paper['downloads']} downloads'),
                            const Spacer(),
                            TextButton(
                              onPressed: () => _showPaperDetails(paper),
                              child: const Text('View'),
                            ),
                            TextButton(
                              onPressed: () => _showEditPaperDialog(paper),
                              child: const Text('Edit'),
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
    );
  }

  Widget _buildBrowseTab() {
    // Mock data for browsing other researchers' papers
    final browseablePapers = [
      {
        'title': 'Advanced Irrigation Systems for Small-Scale Farmers',
        'author': 'Dr. Fatima Rahman',
        'category': 'Agricultural Engineering',
        'views': 342,
        'rating': 4.5,
        'submittedAt': '2024-02-20',
      },
      {
        'title': 'Pest Control Using Biological Methods',
        'author': 'Prof. Abdul Karim',
        'category': 'Plant Pathology',
        'views': 289,
        'rating': 4.2,
        'submittedAt': '2024-02-18',
      },
      {
        'title': 'Economic Analysis of Organic Farming',
        'author': 'Dr. Nasreen Ahmed',
        'category': 'Agricultural Economics',
        'views': 195,
        'rating': 4.0,
        'submittedAt': '2024-02-15',
      },
    ];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search research papers...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButton<String>(
                      value: 'All Categories',
                      isExpanded: true,
                      items: ['All Categories', 'Crop Science', 'Climate Change', 'Soil Science'].map((String value) {
                        return DropdownMenuItem<String>(value: value, child: Text(value));
                      }).toList(),
                      onChanged: (value) {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButton<String>(
                      value: 'Latest',
                      isExpanded: true,
                      items: ['Latest', 'Most Viewed', 'Highest Rated'].map((String value) {
                        return DropdownMenuItem<String>(value: value, child: Text(value));
                      }).toList(),
                      onChanged: (value) {},
                    ),
                  ),
                ],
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
              itemCount: browseablePapers.length,
              itemBuilder: (context, index) {
                final paper = browseablePapers[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          paper['title'] as String,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.blue,
                              child: Text(
                                (paper['author'] as String)[0],
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('By ${paper['author']}'),
                                  Text(
                                    '${paper['category']} • ${AppFormatters.formatDate(DateTime.parse(paper['submittedAt'] as String))}',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.visibility, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text('${paper['views']} views'),
                            const SizedBox(width: 16),
                            Icon(Icons.star, size: 16, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text('${paper['rating']}'),
                            const Spacer(),
                            ElevatedButton(
                              onPressed: () => _showBrowsePaperDetails(paper),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4CAF50),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                              child: const Text('Read'),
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
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'published':
        return Colors.green;
      case 'under_review':
        return Colors.orange;
      case 'draft':
        return Colors.grey;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'published':
        return Icons.check_circle;
      case 'under_review':
        return Icons.pending;
      case 'draft':
        return Icons.edit;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.article;
    }
  }

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifications'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Paper approved'),
              subtitle: Text('Your paper "Sustainable Rice Farming" has been approved'),
            ),
            ListTile(
              leading: Icon(Icons.comment, color: Colors.blue),
              title: Text('New review'),
              subtitle: Text('Dr. Ahmed commented on your research'),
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

  void _showPublishPaperDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Publish New Research Paper'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(decoration: InputDecoration(labelText: 'Title')),
              SizedBox(height: 12),
              TextField(decoration: InputDecoration(labelText: 'Authors (comma separated)')),
              SizedBox(height: 12),
              TextField(decoration: InputDecoration(labelText: 'Abstract'), maxLines: 3),
              SizedBox(height: 12),
              TextField(decoration: InputDecoration(labelText: 'Keywords (comma separated)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save Draft')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Submit')),
        ],
      ),
    );
  }

  void _showAnalyticsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paper Analytics'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.visibility, color: Colors.blue),
              title: Text('Total Views'),
              trailing: Text('334', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: Icon(Icons.download, color: Colors.green),
              title: Text('Downloads'),
              trailing: Text('57', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: Icon(Icons.share, color: Colors.orange),
              title: Text('Shares'),
              trailing: Text('12', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showCollaborationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Research Collaboration'),
        content: const Text('Connect with other researchers in your field and collaborate on projects.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Find Collaborators')),
        ],
      ),
    );
  }

  void _showPaperDetails(Map<String, dynamic> paper) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paper['title']),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Authors: ${(paper['authors'] as List).join(', ')}'),
              const SizedBox(height: 8),
              Text('Category: ${paper['category']}'),
              const SizedBox(height: 8),
              Text('Status: ${paper['status']}'),
              const SizedBox(height: 8),
              Text('Views: ${paper['views']}'),
              const SizedBox(height: 8),
              Text('Downloads: ${paper['downloads']}'),
              const SizedBox(height: 12),
              const Text('Abstract:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(paper['abstract']),
              const SizedBox(height: 12),
              Text('Keywords: ${(paper['keywords'] as List).join(', ')}'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Edit')),
        ],
      ),
    );
  }

  void _showEditPaperDialog(Map<String, dynamic> paper) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Research Paper'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Title'),
                controller: TextEditingController(text: paper['title']),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(labelText: 'Authors (comma separated)'),
                controller: TextEditingController(text: (paper['authors'] as List).join(', ')),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(labelText: 'Abstract'),
                maxLines: 3,
                controller: TextEditingController(text: paper['abstract']),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }

  void _showBrowsePaperDetails(Map<String, dynamic> paper) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paper['title'] as String),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Author: ${paper['author']}'),
            const SizedBox(height: 8),
            Text('Category: ${paper['category']}'),
            const SizedBox(height: 8),
            Text('Views: ${paper['views']}'),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Rating: '),
                ...List.generate(5, (index) => Icon(
                  index < (paper['rating'] as double).floor() ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 16,
                )),
                const SizedBox(width: 4),
                Text('${paper['rating']}'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Download')),
        ],
      ),
    );
  }

  void _handleBottomNavigation(int index) {
    switch (index) {
      case 0:
        // Home - Already on dashboard, do nothing
        break;
      case 1:
        // Publish - Navigate to publish screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ResearchPublishScreen()),
        );
        break;
      case 2:
        // Profile - Navigate to profile screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ResearchProfileScreen()),
        );
        break;
    }
  }
}