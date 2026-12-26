import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';

class AdvancedNoteView extends StatelessWidget {
  final List<PoetryNote> notes;
  final bool isGridView;
  final VoidCallback onViewChanged;
  final Function(PoetryNote) onNoteSelected;
  final Function(PoetryNote) onFavoriteToggled;

  const AdvancedNoteView({
    super.key,
    required this.notes,
    required this.isGridView,
    required this.onViewChanged,
    required this.onNoteSelected,
    required this.onFavoriteToggled,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.note_outlined,
              size: 64,
              color: context.brandTextColor.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد ملاحظات',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      );
    }

    if (isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return FadeInUp(
            delay: Duration(milliseconds: 50 * index),
            child: _buildGridItem(context, note),
          );
        },
      );
    } else {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return FadeInUp(
            delay: Duration(milliseconds: 50 * index),
            child: _buildListItem(context, note),
          );
        },
      );
    }
  }

  Widget _buildGridItem(BuildContext context, PoetryNote note) {
    return GestureDetector(
      onTap: () => onNoteSelected(note),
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
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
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
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: context.secondaryText,
                                ),
                      ),
                      const SizedBox(height: 4),
                      if (note.tags.isNotEmpty)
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
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => onFavoriteToggled(note),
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
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context, PoetryNote note) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        onTap: () => onNoteSelected(note),
        title: Text(
          note.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Row(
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
                const SizedBox(width: 8),
                Text(
                  note.category.arabicName,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: context.secondaryText,
                      ),
                ),
              ],
            ),
          ],
        ),
        trailing: GestureDetector(
          onTap: () => onFavoriteToggled(note),
          child: Icon(
            note.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: note.isFavorite ? context.likeColor : context.iconSecondary,
          ),
        ),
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
