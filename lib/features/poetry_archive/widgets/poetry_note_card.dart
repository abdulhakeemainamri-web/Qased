import 'package:flutter/material.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';

class PoetryNoteCard extends StatelessWidget {
  final PoetryNote note;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;

  const PoetryNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context),
              const SizedBox(height: 12),
              // Content Preview
              _buildContent(context),
              const SizedBox(height: 12),
              // Footer
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
                      color: _getNoteTypeColor(context, note.type)
                          .withValues(alpha: 0.14),
                      border: Border.all(
                        color: _getNoteTypeColor(context, note.type)
                            .withValues(alpha: 0.35),
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      note.type.arabicName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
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
        ),
        IconButton(
          icon: Icon(
            note.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: note.isFavorite ? context.likeColor : null,
          ),
          onPressed: onToggleFavorite,
          constraints: const BoxConstraints.tightFor(
            width: 40,
            height: 40,
          ),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    return Text(
      note.preview,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            height: 1.5,
            color: context.secondaryText,
          ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note.tags.isNotEmpty) ...[
                Wrap(
                  spacing: 4,
                  children: note.tags.take(2).map((tag) {
                    return Chip(
                      label: Text(
                        tag,
                        style: const TextStyle(fontSize: 10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      backgroundColor: context.brandContainerColor,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 4),
              ],
              Row(
                children: [
                  Text(
                    _formatDate(note.updatedAt),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: context.secondaryText,
                        ),
                  ),
                  if (note.viewsCount > 0) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.visibility, size: 12, color: context.secondaryText),
                    const SizedBox(width: 4),
                    Text(
                      note.viewsCount.toString(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: context.secondaryText,
                          ),
                    ),
                  ],
                  if (note.sharesCount > 0) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.share, size: 12, color: context.secondaryText),
                    const SizedBox(width: 4),
                    Text(
                      note.sharesCount.toString(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: context.secondaryText,
                          ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
              iconSize: 18,
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              padding: EdgeInsets.zero,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
              iconSize: 18,
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return 'قبل دقائق';
      }
      return 'اليوم';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'قبل ${difference.inDays} أيام';
    }

    return '${date.day}/${date.month}';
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
