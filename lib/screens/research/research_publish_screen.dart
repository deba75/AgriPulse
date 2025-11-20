import 'package:flutter/material.dart';
import '../../models/research_paper.dart';
import 'research_paper_form_screen.dart';

class ResearchPublishScreen extends StatefulWidget {
  const ResearchPublishScreen({super.key});

  @override
  State<ResearchPublishScreen> createState() => _ResearchPublishScreenState();
}

class _ResearchPublishScreenState extends State<ResearchPublishScreen> {
  // Dummy data for drafts
  final List<ResearchPaper> _dummyDrafts = [
    ResearchPaper(
      id: '1',
      researcherId: 'researcher1',
      researcherName: 'Dr. John Smith',
      title: 'Impact of Climate Change on Rice Production',
      abstract: 'This study analyzes the effects of changing climate patterns on rice yields in Bangladesh...',
      content: '',
      authors: ['Dr. John Smith', 'Dr. Jane Doe'],
      category: 'Climate Adaptation',
      keywords: ['climate', 'rice', 'production'],
      status: 'draft',
      submittedAt: DateTime.now().subtract(const Duration(days: 5)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      views: 0,
      downloads: 0,
    ),
    ResearchPaper(
      id: '2',
      researcherId: 'researcher1',
      researcherName: 'Dr. John Smith',
      title: 'Sustainable Pest Management in Organic Farming',
      abstract: 'An investigation into natural pest control methods for organic agriculture...',
      content: '',
      authors: ['Dr. John Smith'],
      category: 'Pest Control',
      keywords: ['organic', 'pest', 'management'],
      status: 'draft',
      submittedAt: DateTime.now().subtract(const Duration(days: 10)),
      updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      views: 0,
      downloads: 0,
    ),
    ResearchPaper(
      id: '3',
      researcherId: 'researcher1',
      researcherName: 'Dr. John Smith',
      title: 'Soil Nutrient Analysis for Wheat Cultivation',
      abstract: 'Comprehensive study of soil nutrients and their impact on wheat production...',
      content: '',
      authors: ['Dr. John Smith', 'Prof. Ahmed Khan'],
      category: 'Soil Management',
      keywords: ['soil', 'nutrients', 'wheat'],
      status: 'draft',
      submittedAt: DateTime.now().subtract(const Duration(days: 15)),
      updatedAt: DateTime.now().subtract(const Duration(days: 7)),
      views: 0,
      downloads: 0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Publish Research'),
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Column(
          children: [
            // Tab Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: TabBar(
                isScrollable: true,
                indicatorColor: const Color(0xFF4CAF50),
                labelColor: const Color(0xFF4CAF50),
                unselectedLabelColor: Colors.grey[600],
                tabs: const [
                  Tab(text: 'New Paper', icon: Icon(Icons.add)),
                  Tab(text: 'Drafts', icon: Icon(Icons.drafts)),
                  Tab(text: 'Templates', icon: Icon(Icons.library_books)),
                  Tab(text: 'Guidelines', icon: Icon(Icons.help_outline)),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildNewPaperTab(),
                  _buildDraftsTab(),
                  _buildTemplatesTab(),
                  _buildGuidelinesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewPaperTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Start Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF388E3C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.create, size: 40, color: Colors.white),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Start Writing',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Share your agricultural research with the community',
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Paper Type Selection
          const Text(
            'Choose Paper Type',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildPaperTypeCard(
                'Research Paper',
                'Full research article with methodology and results',
                Icons.science,
                Colors.blue,
                () => _navigateToForm('research'),
              ),
              _buildPaperTypeCard(
                'Review Paper',
                'Literature review or systematic review',
                Icons.rate_review,
                Colors.purple,
                () => _navigateToForm('review'),
              ),
              _buildPaperTypeCard(
                'Case Study',
                'Detailed analysis of specific agricultural case',
                Icons.assignment,
                Colors.orange,
                () => _navigateToForm('case_study'),
              ),
              _buildPaperTypeCard(
                'Short Communication',
                'Brief report of preliminary findings',
                Icons.message,
                Colors.teal,
                () => _navigateToForm('short_communication'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Recent Categories
          const Text(
            'Popular Categories',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Crop Science',
              'Soil Management',
              'Pest Control',
              'Climate Adaptation',
              'Technology',
            ].map((category) => ActionChip(
              label: Text(category),
              onPressed: () => _navigateToForm('research', category: category),
              backgroundColor: const Color(0xFF4CAF50).withOpacity(0.1),
              labelStyle: const TextStyle(color: Color(0xFF4CAF50)),
            )).toList(),
          ),
          const SizedBox(height: 20),

          // Collaboration Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.people, color: Color(0xFF4CAF50)),
                      SizedBox(width: 8),
                      Text(
                        'Collaborative Research',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Invite co-authors and collaborate on research papers in real-time.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showCollaborationDialog(),
                          icon: const Icon(Icons.person_add),
                          label: const Text('Find Collaborators'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _navigateToForm('collaborative'),
                          icon: const Icon(Icons.group),
                          label: const Text('Start Collaborative'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftsTab() {
    // Using dummy data instead of Consumer<ResearchProvider>
    final drafts = _dummyDrafts;

    if (drafts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.drafts,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Drafts Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start writing a paper to see your drafts here',
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => DefaultTabController.of(context).animateTo(0),
              icon: const Icon(Icons.add),
              label: const Text('Start Writing'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your Drafts (${drafts.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: () => _showDraftSortOptions(),
              icon: const Icon(Icons.sort),
              label: const Text('Sort'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...drafts.map((paper) => _buildDraftCard(paper)).toList(),
      ],
    );
  }

  Widget _buildTemplatesTab() {
    final templates = [
      {
        'title': 'Agricultural Research Template',
        'description': 'Standard template for agricultural research papers',
        'sections': ['Abstract', 'Introduction', 'Methods', 'Results', 'Discussion', 'Conclusion'],
        'icon': Icons.agriculture,
        'color': Colors.green,
      },
      {
        'title': 'Crop Science Template',
        'description': 'Specialized template for crop science research',
        'sections': ['Abstract', 'Introduction', 'Materials & Methods', 'Results', 'Discussion'],
        'icon': Icons.grass,
        'color': Colors.lightGreen,
      },
      {
        'title': 'Soil Management Template',
        'description': 'Template for soil-related research papers',
        'sections': ['Abstract', 'Introduction', 'Study Area', 'Methodology', 'Results', 'Conclusion'],
        'icon': Icons.landscape,
        'color': Colors.brown,
      },
      {
        'title': 'Climate Adaptation Template',
        'description': 'Template for climate change and adaptation studies',
        'sections': ['Abstract', 'Background', 'Climate Data', 'Analysis', 'Adaptation Strategies'],
        'icon': Icons.cloud,
        'color': Colors.blue,
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Research Paper Templates',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Use these templates to structure your research papers effectively',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        ...templates.map((template) => _buildTemplateCard(template)).toList(),
      ],
    );
  }

  Widget _buildGuidelinesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Publication Guidelines',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          _buildGuidelineSection(
            'Submission Requirements',
            Icons.checklist,
            Colors.blue,
            [
              'Original research not published elsewhere',
              'Minimum 2000 words for full research papers',
              'Proper citation format (APA style preferred)',
              'English or Bengali language acceptable',
              'Include author ORCID if available',
            ],
          ),
          
          _buildGuidelineSection(
            'Paper Structure',
            Icons.article,
            Colors.green,
            [
              'Title: Clear and descriptive (max 150 characters)',
              'Abstract: 150-300 words summarizing key findings',
              'Keywords: 3-6 relevant keywords',
              'Introduction: Background and objectives',
              'Methodology: Detailed methods and materials',
              'Results: Key findings with data/statistics',
              'Discussion: Interpretation of results',
              'Conclusion: Summary and implications',
              'References: Complete citation list',
            ],
          ),
          
          _buildGuidelineSection(
            'Review Process',
            Icons.rate_review,
            Colors.orange,
            [
              'Initial screening by editorial team (2-3 days)',
              'Peer review by agricultural experts (10-14 days)',
              'Author revisions if required (varies)',
              'Final acceptance and publication (2-3 days)',
              'Total process typically takes 2-4 weeks',
            ],
          ),
          
          _buildGuidelineSection(
            'Formatting Guidelines',
            Icons.format_align_left,
            Colors.purple,
            [
              'Use 12pt Times New Roman or similar font',
              'Double-space the main text',
              'Include line numbers for review',
              'Tables and figures should be clear and labeled',
              'Maximum file size: 10MB',
            ],
          ),
          
          _buildGuidelineSection(
            'Open Access Policy',
            Icons.public,
            Colors.teal,
            [
              'All published papers are freely accessible',
              'Authors retain copyright of their work',
              'Papers are licensed under Creative Commons',
              'No publication fees for authors',
              'Global visibility through our platform',
            ],
          ),
          
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.help, color: Color(0xFF4CAF50)),
                      SizedBox(width: 8),
                      Text(
                        'Need Help?',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Contact our editorial team for guidance on paper preparation and submission.',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _contactEditorialTeam(),
                          icon: const Icon(Icons.email),
                          label: const Text('Contact Editors'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showFAQ(),
                          icon: const Icon(Icons.quiz),
                          label: const Text('View FAQ'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaperTypeCard(String title, String description, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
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
              Expanded(
                child: Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraftCard(ResearchPaper paper) {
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
                        paper.title.isEmpty ? 'Untitled Draft' : paper.title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        paper.category,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Continue Editing')),
                    const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                  onSelected: (value) => _handleDraftAction(value, paper),
                ),
              ],
            ),
            if (paper.abstract.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                paper.abstract,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Last edited: ${_formatDate(paper.updatedAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _editDraft(paper),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateCard(Map<String, dynamic> template) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  template['icon'] as IconData,
                  color: template['color'] as Color,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template['title'] as String,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        template['description'] as String,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Sections:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: (template['sections'] as List<String>)
                  .map((section) => Chip(
                        label: Text(section),
                        backgroundColor: (template['color'] as Color).withOpacity(0.1),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: template['color'] as Color,
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _previewTemplate(template),
                    child: const Text('Preview'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _useTemplate(template),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: template['color'] as Color,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Use Template'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidelineSection(String title, IconData icon, Color color, List<String> points) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...points.map((point) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6, right: 8),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(child: Text(point)),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  void _navigateToForm(String type, {String? category}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResearchPaperFormScreen(category: category),
      ),
    );
  }

  void _showCollaborationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Find Collaborators'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Search by name or expertise',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            SizedBox(height: 16),
            Text('Suggested collaborators based on your research interests:'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showDraftSortOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.access_time),
            title: const Text('Last Modified'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.title),
            title: const Text('Title (A-Z)'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Category'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _handleDraftAction(String action, ResearchPaper paper) {
    switch (action) {
      case 'edit':
        _editDraft(paper);
        break;
      case 'duplicate':
        _duplicateDraft(paper);
        break;
      case 'delete':
        _deleteDraft(paper);
        break;
    }
  }

  void _editDraft(ResearchPaper paper) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResearchPaperFormScreen(paper: paper),
      ),
    );
  }

  void _duplicateDraft(ResearchPaper paper) {
    // Create a copy of the paper
    final newPaper = ResearchPaper(
      id: '',
      researcherId: paper.researcherId,
      researcherName: paper.researcherName,
      title: '${paper.title} (Copy)',
      abstract: paper.abstract,
      content: paper.content,
      authors: paper.authors,
      category: paper.category,
      keywords: paper.keywords,
      status: 'draft',
      submittedAt: DateTime.now(),
      updatedAt: DateTime.now(),
      views: 0,
      downloads: 0,
    );
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResearchPaperFormScreen(paper: newPaper),
      ),
    );
  }

  void _deleteDraft(ResearchPaper paper) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Draft'),
        content: const Text('Are you sure you want to delete this draft? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _dummyDrafts.removeWhere((p) => p.id == paper.id);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Draft deleted successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _previewTemplate(Map<String, dynamic> template) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(template['title'] as String),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(template['description'] as String),
              const SizedBox(height: 16),
              const Text('Template Structure:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...(template['sections'] as List<String>).map((section) => 
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $section'),
                ),
              ).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _useTemplate(template);
            },
            child: const Text('Use Template'),
          ),
        ],
      ),
    );
  }

  void _useTemplate(Map<String, dynamic> template) {
    // Navigate to form with template pre-filled
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ResearchPaperFormScreen(),
      ),
    );
  }

  void _contactEditorialTeam() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Editorial Team'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Get in touch with our editorial team for assistance:'),
            SizedBox(height: 12),
            Text('📧 Email: editorial@agripulse.com'),
            SizedBox(height: 8),
            Text('📞 Phone: +880-123-456-789'),
            SizedBox(height: 8),
            Text('🕐 Office Hours: 9 AM - 5 PM (Sun-Thu)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Open email client or contact form
            },
            child: const Text('Send Email'),
          ),
        ],
      ),
    );
  }

  void _showFAQ() {
    final faqs = [
      {
        'question': 'How long does the review process take?',
        'answer': 'The typical review process takes 2-4 weeks from submission to publication.',
      },
      {
        'question': 'Can I submit papers in Bengali?',
        'answer': 'Yes, we accept papers in both English and Bengali languages.',
      },
      {
        'question': 'Is there a fee for publishing?',
        'answer': 'No, we do not charge any publication fees. All papers are published free of cost.',
      },
      {
        'question': 'Can I update my paper after submission?',
        'answer': 'You can make revisions during the review process. After publication, major changes require a new submission.',
      },
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Frequently Asked Questions'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: faqs.length,
            itemBuilder: (context, index) {
              final faq = faqs[index];
              return ExpansionTile(
                title: Text(faq['question']!),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(faq['answer']!),
                  ),
                ],
              );
            },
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}