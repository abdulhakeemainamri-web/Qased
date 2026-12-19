import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/services/firestore_service.dart';
import 'package:qased/core/theme/app_colors.dart';

class SelectPoemScreen extends StatefulWidget {
  final List<String> selectedPoemIds;
  final List<String> currentRelatedPoemIds;

  const SelectPoemScreen({
    super.key,
    this.selectedPoemIds = const [],
    this.currentRelatedPoemIds = const [],
  });

  @override
  State<SelectPoemScreen> createState() => _SelectPoemScreenState();
}

class _SelectPoemScreenState extends State<SelectPoemScreen> {
  late FirestoreService _firestoreService;
  List<PoemModel> _poems = [];
  List<String> _selectedPoemIds = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _firestoreService = FirestoreService();
    _selectedPoemIds = List.from(widget.currentRelatedPoemIds);
    _loadPoems();
  }

  Future<void> _loadPoems() async {
    try {
      final poems = await _firestoreService.getAllPoems(limit: 100);
      setState(() {
        _poems = poems.cast<PoemModel>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  List<PoemModel> _getFilteredPoems() {
    if (_searchQuery.isEmpty) {
      return _poems;
    }
    return _poems
        .where((poem) =>
            poem.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            poem.poetName.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  void _togglePoemSelection(String poemId) {
    setState(() {
      if (_selectedPoemIds.contains(poemId)) {
        _selectedPoemIds.remove(poemId);
      } else {
        _selectedPoemIds.add(poemId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredPoems = _getFilteredPoems();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ربط القصائد'),
        elevation: 0,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${_selectedPoemIds.length} محدد',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث عن قصيدة...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredPoems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.book_outlined,
                              size: 64,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لا توجد قصائد',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredPoems.length,
                        itemBuilder: (context, index) {
                          final poem = filteredPoems[index];
                          final isSelected =
                              _selectedPoemIds.contains(poem.id);

                          return FadeInUp(
                            delay: Duration(milliseconds: 50 * index),
                            child: CheckboxListTile(
                              value: isSelected,
                              onChanged: (_) =>
                                  _togglePoemSelection(poem.id),
                              title: Text(poem.title),
                              subtitle: Text(poem.poetName),
                              secondary: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  poem.type,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _selectedPoemIds);
                },
                child: const Text('تأكيد'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
