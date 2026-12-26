import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:qased/core/services/share_service.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/providers/poetry_archive_provider.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';
import 'package:qased/core/widgets/offline_indicator.dart';
import 'widgets/poetry_note_card.dart';
import 'add_poetry_note_screen.dart';
import 'statistics_screen.dart';

class PoetryArchiveScreen extends StatefulWidget {
  const PoetryArchiveScreen({super.key});

  @override
  State<PoetryArchiveScreen> createState() => _PoetryArchiveScreenState();
}

class _PoetryArchiveScreenState extends State<PoetryArchiveScreen> {
  late TextEditingController _searchController;
  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PoetryArchiveProvider>().loadNotes();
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
      body: Consumer<PoetryArchiveProvider>(
        builder: (context, provider, _) {
          return CustomScrollView(
            slivers: [
              _buildAppBar(context),
              const SliverPadding(padding: EdgeInsets.only(top: 8)),
              _buildSearchBar(context, provider),
              const SliverPadding(padding: EdgeInsets.only(top: 12)),
              _buildFilterChips(context, provider),
              const SliverPadding(padding: EdgeInsets.only(top: 12)),
              _buildNotesList(context, provider),
            ],
          );
        },
      ),
      floatingActionButton: _buildAddButton(context),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      elevation: 0,
      pinned: true,
      title: FadeInDown(
        duration: const Duration(milliseconds: 500),
        child: Text(
          'أرشيف الملاحظات',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
          onPressed: () {
            setState(() => _isGridView = !_isGridView);
          },
          tooltip: _isGridView ? 'عرض قائمة' : 'عرض شبكة',
        ),
        IconButton(
          icon: const Icon(Icons.bar_chart),
          onPressed: () => _navigateToStatistics(context),
          tooltip: 'الإحصائيات',
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: const OfflineIndicator(),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, PoetryArchiveProvider provider) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: FadeInDown(
          duration: const Duration(milliseconds: 600),
          delay: const Duration(milliseconds: 100),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'ابحث في الملاحظات...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        provider.updateSearchQuery('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              provider.updateSearchQuery(value);
              setState(() {});
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(
      BuildContext context, PoetryArchiveProvider provider) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: FadeInDown(
          duration: const Duration(milliseconds: 700),
          delay: const Duration(milliseconds: 200),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('الكل'),
                  selected: provider.selectedCategory == NoteCategory.all,
                  onSelected: (_) {
                    provider.updateSelectedCategory(NoteCategory.all);
                  },
                ),
                const SizedBox(width: 8),
                ...NoteCategory.values
                    .where((c) => c != NoteCategory.all)
                    .map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category.arabicName),
                      selected: provider.selectedCategory == category,
                      onSelected: (_) {
                        provider.updateSelectedCategory(category);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotesList(BuildContext context, PoetryArchiveProvider provider) {
    if (provider.isLoading) {
      return SliverFillRemaining(
        child: Center(
          child: FadeIn(
            child: const CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (provider.error != null) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: context.errorColor,
              ),
              const SizedBox(height: 16),
              Text(
                provider.error ?? 'حدث خطأ',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  provider.loadNotes();
                  provider.clearError();
                },
                child: const Text('إعادة محاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.notes.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeIn(
                child: Icon(
                  Icons.note_outlined,
                  size: 64,
                  color: context.brandTextColor.withValues(alpha: 0.45),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'لا توجد ملاحظات',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'ابدأ بإنشاء ملاحظتك الأولى',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.secondaryText,
                    ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _navigateToAddNote(context),
                icon: const Icon(Icons.add),
                label: const Text('إضافة ملاحظة'),
              ),
            ],
          ),
        ),
      );
    }

    return SliverFillRemaining(
      child: _isGridView
          ? GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: provider.notes.length,
              itemBuilder: (context, index) {
                final note = provider.notes[index];
                return FadeInUp(
                  duration: const Duration(milliseconds: 400),
                  delay: Duration(milliseconds: 50 * index),
                  child: _buildGridCard(context, note, provider),
                );
              },
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: provider.notes.length,
              itemBuilder: (context, index) {
                final note = provider.notes[index];
                return FadeInUp(
                  duration: const Duration(milliseconds: 400),
                  delay: Duration(milliseconds: 50 * index),
                  child: PoetryNoteCard(
                    note: note,
                    onTap: () => _navigateToNoteDetail(context, note),
                    onEdit: () => _navigateToEditNote(context, note),
                    onDelete: () => _deleteNote(context, note.id, provider),
                    onToggleFavorite: () => provider.toggleFavorite(
                      note.id,
                      !note.isFavorite,
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildGridCard(
      BuildContext context, PoetryNote note, PoetryArchiveProvider provider) {
    return GestureDetector(
      onTap: () => _navigateToNoteDetail(context, note),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 2,
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.brandContainerColor.withValues(alpha: 0.4),
                    context.brandContainerColor.withValues(alpha: 0.15),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getNoteTypeColor(context, note.type).withValues(alpha: 0.14),
                          border: Border.all(
                            color: _getNoteTypeColor(context, note.type).withValues(alpha: 0.35),
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          note.type.arabicName,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _getNoteTypeColor(context, note.type),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.category.arabicName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: context.secondaryText,
                            ),
                      ),
                      if (note.tags.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          children: note.tags.take(2).map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.semanticColors.surfaceSubtle,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                tag,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(fontSize: 8),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => provider.toggleFavorite(note.id, !note.isFavorite),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.elevatedSurfaceColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: context.semanticColors.shadowColor,
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(
                    note.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: note.isFavorite ? context.likeColor : context.iconSecondary,
                    size: 18,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              left: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _navigateToEditNote(context, note),
                    iconSize: 16,
                    constraints:
                        const BoxConstraints.tightFor(width: 32, height: 32),
                    padding: EdgeInsets.zero,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteNote(context, note.id, provider),
                    iconSize: 16,
                    constraints:
                        const BoxConstraints.tightFor(width: 32, height: 32),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _navigateToAddNote(context),
      child: const Icon(Icons.add),
    );
  }

  void _navigateToAddNote(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddPoetryNoteScreen(),
      ),
    );
  }

  void _navigateToNoteDetail(BuildContext context, PoetryNote note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PoetryNoteDetailScreen(note: note),
      ),
    );
  }

  void _navigateToEditNote(BuildContext context, PoetryNote note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPoetryNoteScreen(noteToEdit: note),
      ),
    );
  }

  void _navigateToStatistics(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StatisticsScreen(),
      ),
    );
  }

  void _deleteNote(
      BuildContext context, String noteId, PoetryArchiveProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الملاحظة'),
        content: const Text('هل أنت متأكد من حذف هذه الملاحظة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteNote(noteId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف الملاحظة')),
              );
            },
            child: Text('حذف', style: TextStyle(color: context.errorColor)),
          ),
        ],
      ),
    );
  }

  Color _getNoteTypeColor(BuildContext context, NoteType type) {
    final semantic = context.semanticColors;
    final scheme = Theme.of(context).colorScheme;
    switch (type) {
      case NoteType.draft:
        return semantic.info;
      case NoteType.idea:
        return scheme.tertiary;
      case NoteType.quote:
        return semantic.warning;
      case NoteType.analysis:
        return semantic.success;
      case NoteType.inspiration:
        return semantic.brandText;
    }
  }
}

class PoetryNoteDetailScreen extends StatefulWidget {
  final PoetryNote note;

  const PoetryNoteDetailScreen({super.key, required this.note});

  @override
  State<PoetryNoteDetailScreen> createState() => _PoetryNoteDetailScreenState();
}

class _PoetryNoteDetailScreenState extends State<PoetryNoteDetailScreen> {
  late PoetryNote _currentNote;

  @override
  void initState() {
    super.initState();
    _currentNote = widget.note;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PoetryArchiveProvider>().incrementViews(_currentNote.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentNote.title),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _currentNote.isPublic ? Icons.public : Icons.lock,
              color: _currentNote.isPublic ? context.successColor : context.iconSecondary,
            ),
            onPressed: () => _togglePublic(context),
            tooltip: _currentNote.isPublic ? 'عام' : 'خاص',
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareNote(context),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text('نسخ النص'),
                onTap: () => _copyToClipboard(),
              ),
              PopupMenuItem(
                child: const Text('تصدير'),
                onTap: () => _exportNote(context),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<PoetryArchiveProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 24),
                _buildContent(context),
                const SizedBox(height: 24),
                if (_currentNote.tags.isNotEmpty) ...[
                  _buildTags(context),
                  const SizedBox(height: 24),
                ],
                if (_currentNote.mood != null) ...[
                  _buildMoodSection(context),
                  const SizedBox(height: 16),
                ],
                if (_currentNote.inspiration != null) ...[
                  _buildInspirationSection(context),
                  const SizedBox(height: 24),
                ],
                _buildStatsSection(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: context.brandContainerColor.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _currentNote.type.arabicName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: context.brandTextColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _currentNote.category.arabicName,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        Text(
          _formatDate(_currentNote.createdAt),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.secondaryText,
              ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    return Text(
      _currentNote.content,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            height: 1.8,
          ),
    );
  }

  Widget _buildTags(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: _currentNote.tags
          .map((tag) => Chip(
                label: Text(tag),
                onDeleted: () {},
              ))
          .toList(),
    );
  }

  Widget _buildMoodSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المزاج 😊',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: context.brandContainerColor.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _currentNote.mood ?? '',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _buildInspirationSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مصدر الإلهام 💡',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: context.brandContainerColor.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _currentNote.inspiration ?? '',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.semanticColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            context,
            'المشاهدات',
            _currentNote.viewsCount.toString(),
            Icons.visibility,
          ),
          _buildStatItem(
            context,
            'المشاركات',
            _currentNote.sharesCount.toString(),
            Icons.share,
          ),
          _buildStatItem(
            context,
            'النوع',
            _currentNote.type.arabicName,
            Icons.category,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: context.brandTextColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }

  void _togglePublic(BuildContext context) async {
    final provider = context.read<PoetryArchiveProvider>();
    final messenger = ScaffoldMessenger.of(context);

    await provider.togglePublic(_currentNote.id, !_currentNote.isPublic);

    if (mounted) {
      setState(() {
        _currentNote = _currentNote.copyWith(isPublic: !_currentNote.isPublic);
      });

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _currentNote.isPublic
                ? 'تم جعل الملاحظة عامة'
                : 'تم جعل الملاحظة خاصة',
          ),
        ),
      );
    }
  }

  void _shareNote(BuildContext context) async {
    if (!mounted) return;
    final provider = context.read<PoetryArchiveProvider>();

    final shareableLink = provider.generateShareableLink(_currentNote.id);

    // العدّاد يزيد بعد نجاح المشاركة فعلياً فقط (لا عند الإلغاء)
    final shared = await ShareService().shareText(
      '${_currentNote.title}\n\n${_currentNote.content}\n\n$shareableLink',
    );
    if (!shared || !mounted) return;

    await provider.incrementShares(_currentNote.id);
    if (!mounted) return;

    setState(() {
      _currentNote = _currentNote.copyWith(
        sharesCount: _currentNote.sharesCount + 1,
      );
    });
  }

  void _copyToClipboard() {
    final provider = context.read<PoetryArchiveProvider>();
    final text = provider.exportAsText(_currentNote);

    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ النص')),
    );
  }

  void _exportNote(BuildContext context) {
    final provider = context.read<PoetryArchiveProvider>();
    final exportText = provider.exportAsText(_currentNote);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصدير الملاحظة'),
        content: SingleChildScrollView(
          child: SelectableText(exportText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: exportText));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ النص')),
              );
            },
            child: const Text('نسخ'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return 'قبل ${difference.inMinutes} دقيقة';
      }
      return 'قبل ${difference.inHours} ساعة';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'قبل ${difference.inDays} أيام';
    }

    return '${date.day}/${date.month}/${date.year}';
  }
}