import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user.dart';
import '../../models/research_paper.dart';
import '../../utils/formatters.dart';

class ResearchProfileScreen extends StatefulWidget {
  const ResearchProfileScreen({super.key});

  @override
  State<ResearchProfileScreen> createState() => _ResearchProfileScreenState();
}

class _ResearchProfileScreenState extends State<ResearchProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isEditing = false;
  
  // Controllers for editing
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _affiliationController = TextEditingController();
  final _researchInterestsController = TextEditingController();
  
  // Dummy data for publications
  final List<ResearchPaper> _dummyPublications = [
    ResearchPaper(
      id: '1',
      researcherId: 'researcher1',
      researcherName: 'Dr. John Smith',
      title: 'Sustainable Rice Farming Techniques in Bangladesh',
      abstract: 'This study explores innovative rice farming techniques that reduce water usage by 40% while increasing yield by 15%. The research was conducted over three growing seasons in the Barisal region.',
      content: '',
      authors: ['Dr. John Smith', 'Dr. Jane Doe'],
      category: 'Crop Science',
      keywords: ['rice', 'sustainable', 'water management'],
      status: 'published',
      submittedAt: DateTime.now().subtract(const Duration(days: 90)),
      updatedAt: DateTime.now().subtract(const Duration(days: 30)),
      views: 245,
      downloads: 45,
    ),
    ResearchPaper(
      id: '2',
      researcherId: 'researcher1',
      researcherName: 'Dr. John Smith',
      title: 'Climate Change Impact on Wheat Production',
      abstract: 'Analysis of changing climate patterns and their effects on wheat production in northern Bangladesh. Includes temperature data from the last decade and predictive models for future scenarios.',
      content: '',
      authors: ['Dr. John Smith', 'Prof. Ahmed Khan'],
      category: 'Climate Adaptation',
      keywords: ['climate', 'wheat', 'adaptation'],
      status: 'published',
      submittedAt: DateTime.now().subtract(const Duration(days: 120)),
      updatedAt: DateTime.now().subtract(const Duration(days: 60)),
      views: 189,
      downloads: 32,
    ),
    ResearchPaper(
      id: '3',
      researcherId: 'researcher1',
      researcherName: 'Dr. John Smith',
      title: 'Organic Fertilizer Effects on Soil Health',
      abstract: 'Comparative study of organic vs. chemical fertilizers on soil health metrics including pH, nitrogen content, and microbial activity over a two-year period.',
      content: '',
      authors: ['Dr. John Smith'],
      category: 'Soil Management',
      keywords: ['organic', 'fertilizer', 'soil health'],
      status: 'under_review',
      submittedAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      views: 156,
      downloads: 28,
    ),
    ResearchPaper(
      id: '4',
      researcherId: 'researcher1',
      researcherName: 'Dr. John Smith',
      title: 'Pest Management in Organic Agriculture',
      abstract: 'Evaluation of natural pest control methods including companion planting and biological controls in organic vegetable farming systems.',
      content: '',
      authors: ['Dr. John Smith', 'Dr. Sarah Johnson'],
      category: 'Pest Control',
      keywords: ['pest', 'organic', 'biological control'],
      status: 'draft',
      submittedAt: DateTime.now().subtract(const Duration(days: 15)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      views: 78,
      downloads: 12,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    _affiliationController.dispose();
    _researchInterestsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Researcher Profile'),
        backgroundColor: const Color(0xFF673AB7),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () => setState(() {
              if (_isEditing) {
                _saveProfile();
              }
              _isEditing = !_isEditing;
            }),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
              const PopupMenuItem(value: 'export', child: Text('Export Profile')),
              const PopupMenuItem(value: 'share', child: Text('Share Profile')),
            ],
            onSelected: _handleMenuAction,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.person)),
            Tab(text: 'Publications', icon: Icon(Icons.library_books)),
            Tab(text: 'Analytics', icon: Icon(Icons.analytics)),
            Tab(text: 'Network', icon: Icon(Icons.people)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildPublicationsTab(),
          _buildAnalyticsTab(),
          _buildNetworkTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        if (user == null) return const Center(child: Text('User not found'));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildProfileHeader(user),
              const SizedBox(height: 20),
              _buildPersonalInfo(user),
              const SizedBox(height: 20),
              _buildResearchInterests(),
              const SizedBox(height: 20),
              _buildAchievements(),
              const SizedBox(height: 20),
              _buildRecentActivity(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(AppUser user) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF673AB7), Color(0xFF512DA8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'R',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF673AB7),
                    ),
                  ),
                ),
                if (_isEditing)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, size: 16, color: Color(0xFF673AB7)),
                        onPressed: _changeProfilePicture,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _isEditing
                ? TextField(
                    controller: _nameController..text = user.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white70),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                  )
                : Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
            const SizedBox(height: 8),
            Text(
              'Agricultural Researcher',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatColumn('Papers', _dummyPublications.length.toString(), Icons.article),
                _buildStatColumn('Citations', '45', Icons.format_quote),
                _buildStatColumn('H-Index', '8', Icons.trending_up),
              ],
            ),
            const SizedBox(height: 16),
            if (!_isEditing)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _shareProfile,
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF673AB7),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _downloadCV,
                    icon: const Icon(Icons.download),
                    label: const Text('Download CV'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfo(AppUser user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Email', user.email, Icons.email),
            _buildInfoRow('Division', user.division, Icons.location_on),
            if (user.phone != null)
              _buildInfoRow('Phone', user.phone!, Icons.phone),
            if (user.address != null)
              _buildInfoRow('Address', user.address!, Icons.home),
            _buildInfoRow('Member Since', AppFormatters.formatDate(user.createdAt), Icons.calendar_today),
            const SizedBox(height: 16),
            const Text(
              'Bio',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _isEditing
                ? TextField(
                    controller: _bioController..text = 'Agricultural researcher with 5+ years of experience in sustainable farming practices.',
                    maxLines: 3,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Tell us about yourself...',
                    ),
                  )
                : const Text(
                    'Agricultural researcher with 5+ years of experience in sustainable farming practices and crop optimization. Passionate about developing innovative solutions for food security and environmental sustainability.',
                    style: TextStyle(color: Colors.grey),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildResearchInterests() {
    final interests = [
      'Sustainable Agriculture',
      'Crop Genetics',
      'Soil Health',
      'Climate Adaptation',
      'Precision Farming',
      'Organic Farming',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Research Interests',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (_isEditing)
                  TextButton(
                    onPressed: _editResearchInterests,
                    child: const Text('Edit'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: interests.map((interest) => Chip(
                label: Text(interest),
                backgroundColor: const Color(0xFF673AB7).withOpacity(0.1),
                labelStyle: const TextStyle(color: Color(0xFF673AB7)),
                deleteIcon: _isEditing ? const Icon(Icons.close, size: 18) : null,
                onDeleted: _isEditing ? () => _removeInterest(interest) : null,
              )).toList(),
            ),
            if (_isEditing)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  onPressed: _addResearchInterest,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Interest'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievements() {
    final achievements = [
      {
        'title': 'Best Research Paper Award',
        'year': '2024',
        'description': 'Outstanding contribution to sustainable farming practices',
        'icon': Icons.emoji_events,
        'color': Colors.amber,
      },
      {
        'title': 'Young Researcher Fellowship',
        'year': '2023',
        'description': 'Recognition for innovative agricultural research',
        'icon': Icons.school,
        'color': Colors.blue,
      },
      {
        'title': 'Community Impact Award',
        'year': '2022',
        'description': 'For improving farmer livelihoods through research',
        'icon': Icons.people,
        'color': Colors.green,
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Achievements & Awards',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...achievements.map((achievement) => _buildAchievementItem(achievement)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementItem(Map<String, dynamic> achievement) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: (achievement['color'] as Color).withOpacity(0.1),
            child: Icon(
              achievement['icon'] as IconData,
              color: achievement['color'] as Color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement['title'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  achievement['year'] as String,
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  achievement['description'] as String,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    final activities = [
      {
        'type': 'paper',
        'title': 'Published "Sustainable Rice Farming Techniques"',
        'time': '2 days ago',
        'icon': Icons.publish,
        'color': Colors.green,
      },
      {
        'type': 'collaboration',
        'title': 'Started collaboration with Dr. Ahmed',
        'time': '1 week ago',
        'icon': Icons.people,
        'color': Colors.blue,
      },
      {
        'type': 'review',
        'title': 'Completed peer review for 2 papers',
        'time': '2 weeks ago',
        'icon': Icons.rate_review,
        'color': Colors.orange,
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...activities.map((activity) => _buildActivityItem(activity)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: (activity['color'] as Color).withOpacity(0.1),
            child: Icon(
              activity['icon'] as IconData,
              size: 16,
              color: activity['color'] as Color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['title'] as String,
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  activity['time'] as String,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublicationsTab() {
    // Using dummy data instead of Consumer<ResearchProvider>
    final userPapers = _dummyPublications;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildPublicationStats(userPapers),
          const SizedBox(height: 20),
          _buildPublicationFilters(),
          const SizedBox(height: 16),
          if (userPapers.isEmpty)
            _buildEmptyPublications()
          else
            ...userPapers.map((paper) => _buildPublicationCard(paper)).toList(),
        ],
      ),
    );
  }

  Widget _buildPublicationStats(List<ResearchPaper> papers) {
    final published = papers.where((p) => p.status == 'published').length;
    final underReview = papers.where((p) => p.status == 'under_review').length;
    final drafts = papers.where((p) => p.status == 'draft').length;
    final totalViews = papers.fold<int>(0, (sum, paper) => sum + paper.views);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Publication Statistics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatCard('Published', published.toString(), Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Under Review', underReview.toString(), Colors.orange)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStatCard('Drafts', drafts.toString(), Colors.grey)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Total Views', totalViews.toString(), Colors.blue)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPublicationFilters() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(),
            ),
            items: ['All', 'Published', 'Under Review', 'Draft']
                .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                .toList(),
            onChanged: (value) {},
            value: 'All',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
            ),
            items: ['All', 'Crop Science', 'Soil Management', 'Climate Adaptation']
                .map((category) => DropdownMenuItem(value: category, child: Text(category)))
                .toList(),
            onChanged: (value) {},
            value: 'All',
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyPublications() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.library_books,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Publications Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start writing your first research paper',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.add),
            label: const Text('Publish Research'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF673AB7),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublicationCard(ResearchPaper paper) {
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
                  child: Text(
                    paper.title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  label: Text(paper.status),
                  backgroundColor: _getStatusColor(paper.status),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              paper.abstract,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.category, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(paper.category, style: const TextStyle(fontSize: 12)),
                const Spacer(),
                Text('${paper.views} views'),
                const SizedBox(width: 16),
                Text('${paper.downloads} downloads'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildAnalyticsOverview(),
          const SizedBox(height: 20),
          _buildViewsChart(),
          const SizedBox(height: 20),
          _buildGeographicDistribution(),
          const SizedBox(height: 20),
          _buildTopPapers(),
        ],
      ),
    );
  }

  Widget _buildAnalyticsOverview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analytics Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _buildAnalyticsCard('Total Views', '1.2K', Icons.visibility, Colors.blue, '+15%'),
                _buildAnalyticsCard('Downloads', '456', Icons.download, Colors.green, '+8%'),
                _buildAnalyticsCard('Citations', '89', Icons.format_quote, Colors.orange, '+12%'),
                _buildAnalyticsCard('Profile Views', '234', Icons.person, Colors.purple, '+25%'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color, String change) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Text(
                change,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildViewsChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Views Over Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  'Chart Placeholder\n(Views over last 30 days)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeographicDistribution() {
    final countries = [
      {'name': 'Bangladesh', 'views': 456, 'percentage': 65},
      {'name': 'India', 'views': 123, 'percentage': 18},
      {'name': 'Pakistan', 'views': 89, 'percentage': 12},
      {'name': 'Others', 'views': 35, 'percentage': 5},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Geographic Distribution',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...countries.map((country) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(country['name'] as String),
                  ),
                  Expanded(
                    flex: 2,
                    child: LinearProgressIndicator(
                      value: (country['percentage'] as int) / 100,
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF673AB7)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${country['views']}'),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopPapers() {
    final topPapers = [
      {
        'title': 'Sustainable Rice Farming Techniques',
        'views': 245,
        'downloads': 45,
      },
      {
        'title': 'Climate Change Impact on Wheat',
        'views': 189,
        'downloads': 32,
      },
      {
        'title': 'Organic Fertilizer Effects',
        'views': 156,
        'downloads': 28,
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Performing Papers',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...topPapers.asMap().entries.map((entry) {
              final index = entry.key;
              final paper = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFF673AB7),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            paper['title'] as String,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${paper['views']} views • ${paper['downloads']} downloads',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildNetworkStats(),
          const SizedBox(height: 20),
          _buildCollaborators(),
          const SizedBox(height: 20),
          _buildFollowers(),
          const SizedBox(height: 20),
          _buildRecommendedConnections(),
        ],
      ),
    );
  }

  Widget _buildNetworkStats() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Network Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildNetworkStatCard('Collaborators', '15', Icons.handshake, Colors.blue)),
                const SizedBox(width: 12),
                Expanded(child: _buildNetworkStatCard('Followers', '89', Icons.people, Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _buildNetworkStatCard('Following', '45', Icons.person_add, Colors.orange)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCollaborators() {
    final collaborators = [
      {
        'name': 'Dr. Fatima Rahman',
        'expertise': 'Soil Science',
        'papers': 3,
        'avatar': 'F',
      },
      {
        'name': 'Prof. Abdul Karim',
        'expertise': 'Plant Pathology',
        'papers': 2,
        'avatar': 'A',
      },
      {
        'name': 'Dr. Nasreen Ahmed',
        'expertise': 'Agricultural Economics',
        'papers': 1,
        'avatar': 'N',
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Research Collaborators',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _findCollaborators,
                  child: const Text('Find More'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...collaborators.map((collaborator) => _buildCollaboratorCard(collaborator)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCollaboratorCard(Map<String, dynamic> collaborator) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF673AB7),
            child: Text(
              collaborator['avatar'] as String,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  collaborator['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  collaborator['expertise'] as String,
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  '${collaborator['papers']} joint papers',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => _viewCollaboratorProfile(collaborator),
            child: const Text('View'),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowers() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Followers',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your research is being followed by 89 agricultural professionals worldwide.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _viewAllFollowers,
              icon: const Icon(Icons.people),
              label: const Text('View All Followers'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF673AB7),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedConnections() {
    final recommendations = [
      {
        'name': 'Dr. Hassan Ali',
        'expertise': 'Irrigation Systems',
        'mutualConnections': 5,
        'avatar': 'H',
      },
      {
        'name': 'Prof. Salma Begum',
        'expertise': 'Crop Genetics',
        'mutualConnections': 3,
        'avatar': 'S',
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recommended Connections',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...recommendations.map((person) => _buildRecommendationCard(person)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> person) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.grey[400],
            child: Text(
              person['avatar'] as String,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  person['expertise'] as String,
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  '${person['mutualConnections']} mutual connections',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _connectWithPerson(person),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF673AB7),
              foregroundColor: Colors.white,
              minimumSize: const Size(80, 32),
            ),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'published':
        return Colors.green.withOpacity(0.2);
      case 'under_review':
        return Colors.orange.withOpacity(0.2);
      case 'draft':
        return Colors.grey.withOpacity(0.2);
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'settings':
        _showProfileSettings();
        break;
      case 'export':
        _exportProfile();
        break;
      case 'share':
        _shareProfile();
        break;
    }
  }

  void _saveProfile() {
    // Save profile changes
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
  }

  void _changeProfilePicture() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Take Photo'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from Gallery'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Remove Photo'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _shareProfile() {
    // Implement profile sharing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile link copied to clipboard')),
    );
  }

  void _downloadCV() {
    // Implement CV download
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('CV download started')),
    );
  }

  void _editResearchInterests() {
    // Show dialog to edit research interests
  }

  void _removeInterest(String interest) {
    // Remove research interest
  }

  void _addResearchInterest() {
    // Add new research interest
  }

  void _findCollaborators() {
    // Navigate to collaborator search
  }

  void _viewCollaboratorProfile(Map<String, dynamic> collaborator) {
    // View collaborator profile
  }

  void _viewAllFollowers() {
    // Show all followers
  }

  void _connectWithPerson(Map<String, dynamic> person) {
    // Send connection request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Connection request sent to ${person['name']}')),
    );
  }

  void _showProfileSettings() {
    // Show profile settings dialog
  }

  void _exportProfile() {
    // Export profile data
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile exported successfully')),
    );
  }
}