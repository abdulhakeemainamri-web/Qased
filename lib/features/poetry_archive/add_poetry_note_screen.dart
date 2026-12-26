import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:animate_do/animate_do.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/providers/poetry_archive_provider.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';

class AddPoetryNoteScreen extends StatefulWidget {
  final PoetryNote? noteToEdit;

  const AddPoetryNoteScreen({super.key, this.noteToEdit});

  @override
  State<AddPoetryNoteScreen> createState() => _AddPoetryNoteScreenState();
}

class _AddPoetryNoteScreenState extends State<AddPoetryNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _moodController;
  late TextEditingController _inspirationController;
  late TextEditingController _tagController;

  late NoteType _selectedType;
  late NoteCategory _selectedCategory;
  List<String> _tags = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    if (widget.noteToEdit != null) {
      _titleController = TextEditingController(text: widget.noteToEdit!.title);
      _contentController =
          TextEditingController(text: widget.noteToEdit!.content);
      _moodController = TextEditingController(text: widget.noteToEdit!.mood);
      _inspirationController =
          TextEditingController(text: widget.noteToEdit!.inspiration);
      _tagController = TextEditingController();
      _selectedType = widget.noteToEdit!.type;
      _selectedCategory = widget.noteToEdit!.category;
      _tags = List.from(widget.noteToEdit!.tags);
    } else {
      _titleController = TextEditingController();
      _contentController = TextEditingController();
      _moodController = TextEditingController();
      _inspirationController = TextEditingController();
      _tagController = TextEditingController();
      _selectedType = NoteType.draft;
      _selectedCategory = NoteCategory.personal;
      _tags = [];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _moodController.dispose();
    _inspirationController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب ملء العنوان والمحتوى')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final provider = context.read<PoetryArchiveProvider>();
      final now = DateTime.now();

      if (widget.noteToEdit != null) {
        final updatedNote = widget.noteToEdit!.copyWith(
          title: _titleController.text,
          content: _contentController.text,
          type: _selectedType,
          category: _selectedCategory,
          tags: _tags,
          mood: _moodController.text.isEmpty ? null : _moodController.text,
          inspiration: _inspirationController.text.isEmpty
              ? null
              : _inspirationController.text,
          updatedAt: now,
        );
        await provider.updateNote(updatedNote);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم تحديث الملاحظة بنجاح')),
          );
        }
      } else {
        final newNote = PoetryNote(
          id: const Uuid().v4(),
          userId: '', // سيتم تعيينه من قبل Provider
          title: _titleController.text,
          content: _contentController.text,
          type: _selectedType,
          category: _selectedCategory,
          createdAt: now,
          updatedAt: now,
          tags: _tags,
          mood: _moodController.text.isEmpty ? null : _moodController.text,
          inspiration: _inspirationController.text.isEmpty
              ? null
              : _inspirationController.text,
        );
        await provider.addNote(newNote);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم إضافة الملاحظة بنجاح')),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _addTag() {
    if (_tagController.text.isNotEmpty && !_tags.contains(_tagController.text)) {
      setState(() {
        _tags.add(_tagController.text);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.noteToEdit != null ? 'تعديل الملاحظة' : 'إضافة ملاحظة جديدة',
        ),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton(
                      onPressed: _saveNote,
                      child: const Text('حفظ'),
                    ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FadeInUp(
          duration: const Duration(milliseconds: 300),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type Selector
              _buildTypeSelector(),
              const SizedBox(height: 24),
              // Category Selector
              _buildCategorySelector(),
              const SizedBox(height: 24),
              // Title Field
              _buildTitleField(),
              const SizedBox(height: 24),
              // Content Field
              _buildContentField(),
              const SizedBox(height: 24),
              // Mood Field
              _buildMoodField(),
              const SizedBox(height: 24),
              // Inspiration Field
              _buildInspirationField(),
              const SizedBox(height: 24),
              // Tags Field
              _buildTagsField(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'نوع الملاحظة',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: NoteType.values.map((type) {
            final isSelected = _selectedType == type;
            return FilterChip(
              label: Text(type.arabicName),
              selected: isSelected,
              onSelected: (_) {
                setState(() => _selectedType = type);
              },
              backgroundColor: isSelected ? context.brandContainerColor : null,
              labelStyle: TextStyle(
                color: isSelected ? context.onBrandContainerColor : context.primaryText,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الفئة',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: NoteCategory.values
              .where((c) => c != NoteCategory.all)
              .map((category) {
            final isSelected = _selectedCategory == category;
            return FilterChip(
              label: Text(category.arabicName),
              selected: isSelected,
              onSelected: (_) {
                setState(() => _selectedCategory = category);
              },
              backgroundColor: isSelected ? context.brandContainerColor : null,
              labelStyle: TextStyle(
                color: isSelected ? context.onBrandContainerColor : context.primaryText,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'العنوان',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: 'أدخل عنوان الملاحظة',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المحتوى',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _contentController,
          maxLines: 8,
          decoration: InputDecoration(
            hintText: 'اكتب محتوى الملاحظة هنا...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMoodField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المزاج الشعري (اختياري)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _moodController,
          decoration: InputDecoration(
            hintText: 'مثال: حزين، مرح، تأملي...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInspirationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مصدر الإلهام (اختياري)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _inspirationController,
          decoration: InputDecoration(
            hintText: 'مثال: موقف معين، شخص، كتاب...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTagsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الوسوم',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tagController,
                decoration: InputDecoration(
                  hintText: 'أضف وسماً',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _addTag,
              child: const Text('إضافة'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_tags.isNotEmpty)
          Wrap(
            spacing: 8,
            children: _tags.map((tag) {
              return Chip(
                label: Text(tag),
                onDeleted: () => _removeTag(tag),
              );
            }).toList(),
          ),
      ],
    );
  }
}
