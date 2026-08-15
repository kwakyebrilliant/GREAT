import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/announcement.dart';

class AnnouncementForm extends StatefulWidget {
  final Announcement? announcement;
  final void Function(Announcement) onSubmit;

  const AnnouncementForm({
    super.key,
    this.announcement,
    required this.onSubmit,
  });

  @override
  State<AnnouncementForm> createState() => _AnnouncementFormState();
}

class _AnnouncementFormState extends State<AnnouncementForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _authorController = TextEditingController();
  final _tagsController = TextEditingController();
  final _expiryDateController = TextEditingController();

  AnnouncementType _selectedType = AnnouncementType.general;
  AnnouncementPriority _selectedPriority = AnnouncementPriority.normal;
  DateTime? _expiryDate;
  bool _isPinned = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.announcement != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final announcement = widget.announcement!;
    _titleController.text = announcement.title;
    _contentController.text = announcement.content;
    _authorController.text = announcement.author;
    _tagsController.text = announcement.tags.join(', ');
    _selectedType = announcement.type;
    _selectedPriority = announcement.priority;
    _isPinned = announcement.isPinned;
    _expiryDate = announcement.expiryDate;
    if (_expiryDate != null) {
      _expiryDateController.text =
          DateFormat('yyyy-MM-dd').format(_expiryDate!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _authorController.dispose();
    _tagsController.dispose();
    _expiryDateController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _expiryDate = picked;
        _expiryDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _clearExpiryDate() {
    setState(() {
      _expiryDate = null;
      _expiryDateController.clear();
    });
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final announcement = Announcement(
        id: widget.announcement?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        author: _authorController.text.trim(),
        publishDate: widget.announcement?.publishDate ?? DateTime.now(),
        type: _selectedType,
        priority: _selectedPriority,
        tags: _tagsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        isPinned: _isPinned,
        viewCount: widget.announcement?.viewCount ?? 0,
        expiryDate: _expiryDate,
      );

      widget.onSubmit(announcement);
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
              widget.announcement == null
                  ? 'Add Announcement'
                  : 'Edit Announcement',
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
                hintText: 'Enter announcement title',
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

            // Content
            TextFormField(
              controller: _contentController,
              decoration: InputDecoration(
                labelText: 'Content *',
                hintText: 'Enter announcement content',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.description),
              ),
              maxLines: 6,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Content is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Type and Priority
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<AnnouncementType>(
                    value: _selectedType,
                    decoration: InputDecoration(
                      labelText: 'Type *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.category),
                    ),
                    items: AnnouncementType.values.map((AnnouncementType type) {
                      return DropdownMenuItem<AnnouncementType>(
                        value: type,
                        child: Text(type.name.capitalize()),
                      );
                    }).toList(),
                    onChanged: (AnnouncementType? newValue) {
                      setState(() {
                        _selectedType = newValue!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<AnnouncementPriority>(
                    value: _selectedPriority,
                    decoration: InputDecoration(
                      labelText: 'Priority *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.priority_high),
                    ),
                    items: AnnouncementPriority.values
                        .map((AnnouncementPriority priority) {
                      return DropdownMenuItem<AnnouncementPriority>(
                        value: priority,
                        child: Row(
                          children: [
                            Icon(
                              _getPriorityIcon(priority),
                              size: 16,
                              color: _getPriorityColor(priority),
                            ),
                            const SizedBox(width: 8),
                            Text(priority.name.capitalize()),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (AnnouncementPriority? newValue) {
                      setState(() {
                        _selectedPriority = newValue!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Author and Tags
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _authorController,
                    decoration: InputDecoration(
                      labelText: 'Author *',
                      hintText: 'Enter author name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Author is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _tagsController,
                    decoration: InputDecoration(
                      labelText: 'Tags',
                      hintText: 'Enter tags separated by commas',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.tag),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Expiry Date
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expiryDateController,
                    decoration: InputDecoration(
                      labelText: 'Expiry Date (Optional)',
                      hintText: 'Select expiry date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_expiryDate != null)
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: _clearExpiryDate,
                            ),
                          IconButton(
                            icon: const Icon(Icons.date_range),
                            onPressed: _selectExpiryDate,
                          ),
                        ],
                      ),
                    ),
                    readOnly: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CheckboxListTile(
                    title: const Text('Pin Announcement'),
                    subtitle: const Text('Keep at top of list'),
                    value: _isPinned,
                    onChanged: (bool? value) {
                      setState(() {
                        _isPinned = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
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
                      : Text(widget.announcement == null
                          ? 'Add Announcement'
                          : 'Update Announcement'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPriorityIcon(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return Icons.warning;
      case AnnouncementPriority.high:
        return Icons.priority_high;
      case AnnouncementPriority.normal:
        return Icons.info;
      case AnnouncementPriority.low:
        return Icons.low_priority;
    }
  }

  Color _getPriorityColor(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return Colors.red;
      case AnnouncementPriority.high:
        return Colors.orange;
      case AnnouncementPriority.normal:
        return Theme.of(context).colorScheme.primary;
      case AnnouncementPriority.low:
        return Colors.grey;
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
