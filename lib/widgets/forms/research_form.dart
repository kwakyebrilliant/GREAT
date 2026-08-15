import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/research.dart';
import '../../models/research_content_type.dart';
import '../../models/research_area.dart';

class ResearchForm extends StatefulWidget {
  final Research? research;
  final void Function(Research) onSubmit;

  const ResearchForm({
    super.key,
    this.research,
    required this.onSubmit,
  });

  @override
  State<ResearchForm> createState() => _ResearchFormState();
}

class _ResearchFormState extends State<ResearchForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _abstractController = TextEditingController();
  final _journalController = TextEditingController();
  final _doiController = TextEditingController();
  final _pdfUrlController = TextEditingController();
  final _categoryController = TextEditingController();
  final _thumbnailUrlController = TextEditingController();
  final _keywordsController = TextEditingController();
  final _authorsController = TextEditingController();
  final _publicationDateController = TextEditingController();

  String _selectedCategory = researchAreaTitles.first;
  ResearchContentType _selectedContentType = ResearchContentType.publication;
  bool _isLoading = false;

  final List<String> _categories = researchAreaTitles;

  @override
  void initState() {
    super.initState();
    if (widget.research != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final research = widget.research!;
    _titleController.text = research.title;
    _abstractController.text = research.abstract;
    _journalController.text = research.journal;
    _doiController.text = research.doi;
    _pdfUrlController.text = research.pdfUrl;
    _categoryController.text = research.category;
    _thumbnailUrlController.text = research.thumbnailUrl;
    _keywordsController.text = research.keywords.join(', ');
    _authorsController.text = research.authors.join(', ');
    _publicationDateController.text = research.publicationDate;
    _selectedCategory = _categories.contains(research.category)
        ? research.category
        : researchAreaTitles.first;
    _selectedContentType =
        ResearchContentType.fromFirestore(research.contentType);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _abstractController.dispose();
    _journalController.dispose();
    _doiController.dispose();
    _pdfUrlController.dispose();
    _categoryController.dispose();
    _thumbnailUrlController.dispose();
    _keywordsController.dispose();
    _authorsController.dispose();
    _publicationDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _publicationDateController.text =
            DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final research = Research(
        id: widget.research?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        abstract: _abstractController.text.trim(),
        authors: _authorsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        publicationDate: _publicationDateController.text.trim(),
        journal: _journalController.text.trim(),
        doi: _doiController.text.trim(),
        pdfUrl: _pdfUrlController.text.trim(),
        keywords: _keywordsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        category: _selectedCategory,
        thumbnailUrl: _thumbnailUrlController.text.trim(),
        downloadCount: widget.research?.downloadCount ?? 0,
        citationCount: widget.research?.citationCount ?? 0,
        contentType: _selectedContentType.firestoreValue,
      );

      widget.onSubmit(research);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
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

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.research == null
                  ? 'Add Research Output'
                  : 'Edit Research Output',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            const SizedBox(height: 24),

            // Title
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title *',
                hintText: 'Enter output title',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Authors
            TextFormField(
              controller: _authorsController,
              decoration: InputDecoration(
                labelText: 'Authors *',
                hintText: 'Enter authors separated by commas',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'At least one author is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Abstract
            TextFormField(
              controller: _abstractController,
              decoration: InputDecoration(
                labelText: 'Abstract *',
                hintText: 'Enter research abstract',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.description),
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Abstract is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Journal and DOI
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _journalController,
                    decoration: InputDecoration(
                      labelText: 'Journal / Publisher *',
                      hintText: 'Enter journal or publisher',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.book),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Journal or publisher is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _doiController,
                    decoration: InputDecoration(
                      labelText: 'DOI',
                      hintText: 'Enter DOI',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.link),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<ResearchContentType>(
              value: _selectedContentType,
              decoration: InputDecoration(
                labelText: 'Knowledge Type *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.folder_open),
              ),
              items: ResearchContentType.values.map((type) {
                return DropdownMenuItem<ResearchContentType>(
                  value: type,
                  child: Text(type.label),
                );
              }).toList(),
              onChanged: (ResearchContentType? newValue) {
                if (newValue != null) {
                  setState(() => _selectedContentType = newValue);
                }
              },
            ),
            const SizedBox(height: 16),

            // Publication Date and Category
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _publicationDateController,
                    decoration: InputDecoration(
                      labelText: 'Year *',
                      hintText: 'YYYY or YYYY-MM-DD',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.date_range),
                        onPressed: _selectDate,
                      ),
                    ),
                    readOnly: true,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Year is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Research Area *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.category),
                    ),
                    items: _categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedCategory = newValue!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Keywords
            TextFormField(
              controller: _keywordsController,
              decoration: InputDecoration(
                labelText: 'Keywords',
                hintText: 'Enter keywords separated by commas',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 16),

            // URLs
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _pdfUrlController,
                    decoration: InputDecoration(
                      labelText: 'PDF URL',
                      hintText: 'Enter PDF URL',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.picture_as_pdf),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _thumbnailUrlController,
                    decoration: InputDecoration(
                      labelText: 'Thumbnail URL',
                      hintText: 'Enter thumbnail URL',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.image),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed:
                      _isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.research == null
                          ? 'Add Research'
                          : 'Update Research'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
