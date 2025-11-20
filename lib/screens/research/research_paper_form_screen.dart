import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/research_provider.dart';
import '../../models/research_paper.dart';
import '../../widgets/dashboard_widgets.dart';

class ResearchPaperFormScreen extends StatefulWidget {
  final ResearchPaper? paper;
  final String? category;

  const ResearchPaperFormScreen({
    super.key,
    this.paper,
    this.category,
  });

  @override
  State<ResearchPaperFormScreen> createState() => _ResearchPaperFormScreenState();
}

class _ResearchPaperFormScreenState extends State<ResearchPaperFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _abstractController = TextEditingController();
  final _contentController = TextEditingController();
  final _keywordsController = TextEditingController();
  final _authorsController = TextEditingController();

  String _selectedCategory = 'Crop Science';
  String _selectedLanguage = 'English';
  bool _isLoading = false;

  final List<String> _categories = [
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

  final List<String> _languages = ['English', 'Bengali'];

  @override
  void initState() {
    super.initState();
    if (widget.paper != null) {
      _initializeForm(widget.paper!);
    } else if (widget.category != null) {
      _selectedCategory = widget.category!;
    }
  }

  void _initializeForm(ResearchPaper paper) {
    _titleController.text = paper.title;
    _abstractController.text = paper.abstract;
    _contentController.text = paper.content;
    _keywordsController.text = paper.keywords.join(', ');
    _authorsController.text = paper.authors.join(', ');
    _selectedCategory = paper.category;
    // Assuming language field exists in ResearchPaper model
    // _selectedLanguage = paper.language ?? 'English';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _abstractController.dispose();
    _contentController.dispose();
    _keywordsController.dispose();
    _authorsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.paper != null;

    return Scaffold(
      appBar: CustomAppBar(
        title: isEditing ? 'Edit Research Paper' : 'Publish Research Paper',
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress indicator
              if (!isEditing) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Publication Process',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildProcessStep(1, 'Draft', true),
                            _buildProcessArrow(),
                            _buildProcessStep(2, 'Review', false),
                            _buildProcessArrow(),
                            _buildProcessStep(3, 'Published', false),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Basic Information
              const Text(
                'Basic Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Research Title *',
                  hintText: 'Enter your research paper title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  if (value.length < 10) {
                    return 'Title must be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category and Language
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: _categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a category';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedLanguage,
                      decoration: const InputDecoration(
                        labelText: 'Language *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.language),
                      ),
                      items: _languages.map((language) {
                        return DropdownMenuItem(
                          value: language,
                          child: Text(language),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedLanguage = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Authors
              TextFormField(
                controller: _authorsController,
                decoration: const InputDecoration(
                  labelText: 'Authors *',
                  hintText: 'Enter author names separated by commas',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter at least one author';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Keywords
              TextFormField(
                controller: _keywordsController,
                decoration: const InputDecoration(
                  labelText: 'Keywords *',
                  hintText: 'Enter keywords separated by commas',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter keywords';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Research Content
              const Text(
                'Research Content',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Abstract
              TextFormField(
                controller: _abstractController,
                decoration: const InputDecoration(
                  labelText: 'Abstract *',
                  hintText: 'Provide a concise summary of your research (200-300 words)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an abstract';
                  }
                  if (value.split(' ').length < 50) {
                    return 'Abstract should be at least 50 words';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Full Content
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Research Content *',
                  hintText: 'Enter the full research paper content including Introduction, Methods, Results, Discussion, and Conclusion',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 15,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the research content';
                  }
                  if (value.split(' ').length < 500) {
                    return 'Research content should be more comprehensive (at least 500 words)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Guidelines Card
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Publication Guidelines',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '• Ensure your research is original and not published elsewhere\n'
                        '• Follow standard academic structure: Introduction, Methods, Results, Discussion, Conclusion\n'
                        '• Include proper citations and references where applicable\n'
                        '• Papers undergo admin review before publication (3-5 business days)\n'
                        '• Published papers become freely accessible to all users',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : () => _saveDraft(),
                      icon: const Icon(Icons.save),
                      label: const Text('Save as Draft'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : () => _submitForReview(),
                      icon: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                      label: Text(isEditing ? 'Update Paper' : 'Submit for Review'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProcessStep(int step, String label, bool isActive) {
    return Column(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: isActive ? Colors.green : Colors.grey.shade300,
          child: Text(
            step.toString(),
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey.shade600,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? Colors.green : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildProcessArrow() {
    return Expanded(
      child: Container(
        height: 2,
        color: Colors.grey.shade300,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      ),
    );
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final researchProvider = Provider.of<ResearchProvider>(context, listen: false);

      if (authProvider.user == null) return;

      if (widget.paper != null) {
        final success = await researchProvider.updateResearchPaper(
          paperId: widget.paper!.id,
          title: _titleController.text.trim(),
          abstract: _abstractController.text.trim(),
          content: _contentController.text.trim(),
          keywords: _keywordsController.text
              .split(',')
              .map((k) => k.trim())
              .where((k) => k.isNotEmpty)
              .toList(),
          category: _selectedCategory,
        );
        if (mounted && success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Draft updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        final success = await researchProvider.createResearchPaper(
          researcherId: authProvider.user!.id,
          researcherName: authProvider.user!.name,
          title: _titleController.text.trim(),
          abstract: _abstractController.text.trim(),
          content: _contentController.text.trim(),
          keywords: _keywordsController.text
              .split(',')
              .map((k) => k.trim())
              .where((k) => k.isNotEmpty)
              .toList(),
          authors: _authorsController.text
              .split(',')
              .map((a) => a.trim())
              .where((a) => a.isNotEmpty)
              .toList(),
          category: _selectedCategory,
        );
        if (mounted && success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Draft saved successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _submitForReview() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final researchProvider = Provider.of<ResearchProvider>(context, listen: false);

      if (authProvider.user == null) return;

      // For submission, we use the status 'under_review' instead of 'pending'

      if (widget.paper != null) {
        final success = await researchProvider.updateResearchPaper(
          paperId: widget.paper!.id,
          title: _titleController.text.trim(),
          abstract: _abstractController.text.trim(),
          content: _contentController.text.trim(),
          keywords: _keywordsController.text
              .split(',')
              .map((k) => k.trim())
              .where((k) => k.isNotEmpty)
              .toList(),
          category: _selectedCategory,
        );
        if (mounted && success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Paper updated and submitted for review'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        final success = await researchProvider.createResearchPaper(
          researcherId: authProvider.user!.id,
          researcherName: authProvider.user!.name,
          title: _titleController.text.trim(),
          abstract: _abstractController.text.trim(),
          content: _contentController.text.trim(),
          keywords: _keywordsController.text
              .split(',')
              .map((k) => k.trim())
              .where((k) => k.isNotEmpty)
              .toList(),
          authors: _authorsController.text
              .split(',')
              .map((a) => a.trim())
              .where((a) => a.isNotEmpty)
              .toList(),
          category: _selectedCategory,
        );
        if (mounted && success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Paper submitted for review successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}