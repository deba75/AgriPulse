import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/research_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/dashboard_widgets.dart';

class ResearchPaperListScreen extends StatefulWidget {
  const ResearchPaperListScreen({super.key});

  @override
  State<ResearchPaperListScreen> createState() => _ResearchPaperListScreenState();
}

class _ResearchPaperListScreenState extends State<ResearchPaperListScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Crop Science',
    'Soil Management',
    'Pest Control',
    'Climate Adaptation',
    'Technology',
    'Sustainability',
    'Animal Husbandry',
    'Food Processing',
    'Marketing',
    'Policy Research',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final researchProvider = Provider.of<ResearchProvider>(context, listen: false);
      researchProvider.streamAllResearchPapers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Research Papers',
      ),
      body: Consumer<ResearchProvider>(
        builder: (context, researchProvider, child) {
          if (researchProvider.isLoading) {
            return const LoadingWidget(message: 'Loading research papers...');
          }

          // Filter papers by status (only published), category, and search query
          var filteredPapers = researchProvider.allResearchPapers
              .where((paper) => paper.status == 'published')
              .toList();

          if (_selectedCategory != 'All') {
            filteredPapers = filteredPapers
                .where((paper) => paper.category == _selectedCategory)
                .toList();
          }

          if (_searchQuery.isNotEmpty) {
            filteredPapers = filteredPapers.where((paper) {
              return paper.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                     paper.abstract.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                     paper.keywords.any((keyword) => 
                         keyword.toLowerCase().contains(_searchQuery.toLowerCase())) ||
                     paper.authors.any((author) => 
                         author.toLowerCase().contains(_searchQuery.toLowerCase()));
            }).toList();
          }

          // Sort by views descending (most popular first)
          filteredPapers.sort((a, b) => b.views.compareTo(a.views));

          return RefreshIndicator(
            onRefresh: () async {
              researchProvider.streamAllResearchPapers();
            },
            child: Column(
              children: [
                // Search and Filter Section
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search papers, authors, keywords...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),

                      // Category Filter
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            final isSelected = category == _selectedCategory;

                            return Padding(
                              padding: EdgeInsets.only(
                                right: index < _categories.length - 1 ? 8 : 0,
                              ),
                              child: FilterChip(
                                label: Text(category),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory = category;
                                  });
                                },
                                backgroundColor: Colors.grey.shade200,
                                selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                                checkmarkColor: Theme.of(context).primaryColor,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Results Summary
                if (filteredPapers.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(
                          '${filteredPapers.length} paper${filteredPapers.length == 1 ? '' : 's'} found',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        if (_selectedCategory != 'All' || _searchQuery.isNotEmpty)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedCategory = 'All';
                                _searchQuery = '';
                                _searchController.clear();
                              });
                            },
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('Clear filters'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                          ),
                      ],
                    ),
                  ),

                // Papers List
                Expanded(
                  child: filteredPapers.isEmpty
                      ? EmptyState(
                          title: _searchQuery.isNotEmpty || _selectedCategory != 'All'
                              ? 'No Papers Found'
                              : 'No Research Papers',
                          message: _searchQuery.isNotEmpty || _selectedCategory != 'All'
                              ? 'Try adjusting your search or filter criteria'
                              : 'No published research papers available yet',
                          icon: Icons.article,
                          actionText: _searchQuery.isNotEmpty || _selectedCategory != 'All'
                              ? 'Clear Filters'
                              : null,
                          onAction: _searchQuery.isNotEmpty || _selectedCategory != 'All'
                              ? () {
                                  setState(() {
                                    _selectedCategory = 'All';
                                    _searchQuery = '';
                                    _searchController.clear();
                                  });
                                }
                              : null,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredPapers.length,
                          itemBuilder: (context, index) {
                            final paper = filteredPapers[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Paper Header
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                paper.title,
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'By: ${paper.authors.join(', ')}',
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getCategoryColor(paper.category).withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            paper.category,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: _getCategoryColor(paper.category),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    // Abstract
                                    Text(
                                      paper.abstract,
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        height: 1.4,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),

                                    // Keywords
                                    if (paper.keywords.isNotEmpty)
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: paper.keywords.take(5).map((keyword) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade200,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              keyword,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    const SizedBox(height: 12),

                                    // Paper Stats
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.visibility,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${paper.views} views',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Icon(
                                          Icons.access_time,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          AppFormatters.formatDate(paper.submittedAt),
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                          ),
                                        ),
                                        const Spacer(),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            _viewPaper(paper);
                                          },
                                          icon: const Icon(Icons.visibility, size: 16),
                                          label: const Text('Read'),
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 8,
                                            ),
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
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Crop Science':
        return Colors.green;
      case 'Soil Management':
        return Colors.brown;
      case 'Pest Control':
        return Colors.red;
      case 'Climate Adaptation':
        return Colors.blue;
      case 'Technology':
        return Colors.purple;
      case 'Sustainability':
        return Colors.teal;
      case 'Animal Husbandry':
        return Colors.orange;
      case 'Food Processing':
        return Colors.pink;
      case 'Marketing':
        return Colors.indigo;
      case 'Policy Research':
        return Colors.cyan;
      default:
        return Colors.grey;
    }
  }

  void _viewPaper(paper) {
    // TODO: Navigate to paper details screen and increment view count
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paper.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'By: ${paper.authors.join(', ')}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Category: ${paper.category}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              const Text(
                'Abstract:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(paper.abstract),
              const SizedBox(height: 16),
              const Text(
                'Full Content:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                paper.content,
                maxLines: 10,
                overflow: TextOverflow.ellipsis,
              ),
              if (paper.keywords.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Keywords:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(paper.keywords.join(', ')),
              ],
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
              // TODO: Navigate to full paper view screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Full paper view feature coming soon'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            child: const Text('View Full Paper'),
          ),
        ],
      ),
    );

    // Increment view count
    final researchProvider = Provider.of<ResearchProvider>(context, listen: false);
    researchProvider.incrementPaperViews(paper.id);
  }
}