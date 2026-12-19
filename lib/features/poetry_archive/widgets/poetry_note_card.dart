import 'package:flutter/material.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/theme/app_colors.dart';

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
                      color: _getNoteTypeColor(note.type),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      note.type.arabicName,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    note.category.arabicName,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey,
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
            color: note.isFavorite ? Colors.red : null,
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
            color: Colors.grey[700],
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
                      backgroundColor: AppColors.accent.withValues(alpha: 0.1),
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
                          color: Colors.grey,
                        ),
                  ),
                  if (note.viewsCount > 0) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.visibility, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      note.viewsCount.toString(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                  if (note.sharesCount > 0) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.share, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      note.sharesCount.toString(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.grey,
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

  Color _getNoteTypeColor(NoteType type) {
    switch (type) {
      case NoteType.draft:
        return Colors.blue;
      case NoteType.idea:
        return Colors.purple;
      case NoteType.quote:
        return Colors.orange;
      case NoteType.analysis:
        return Colors.green;
      case NoteType.inspiration:
        return Colors.pink;
    }
  }
}
