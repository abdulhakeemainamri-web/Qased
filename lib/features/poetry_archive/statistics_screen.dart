import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/providers/poetry_archive_provider.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإحصائيات'),
        elevation: 0,
      ),
      body: Consumer<PoetryArchiveProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewCards(context, provider),
                const SizedBox(height: 24),
                _buildTypeDistribution(context, provider),
                const SizedBox(height: 24),
                _buildCategoryDistribution(context, provider),
                const SizedBox(height: 24),
                _buildEngagementStats(context, provider),
                const SizedBox(height: 24),
                _buildRecentActivity(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCards(
      BuildContext context, PoetryArchiveProvider provider) {
    final notes = provider.notes;
    final totalNotes = notes.length;
    final favoriteNotes = notes.where((n) => n.isFavorite).length;
    final publicNotes = notes.where((n) => n.isPublic).length;
    final totalViews =
        notes.fold(0, (sum, note) => sum + note.viewsCount);
    final totalShares =
        notes.fold(0, (sum, note) => sum + note.sharesCount);

    return Column(
      children: [
        FadeInUp(
          child: _buildStatCard(
            context,
            'إجمالي الملاحظات',
            totalNotes.toString(),
            Icons.note_outlined,
            context.semanticColors.info,
          ),
        ),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 100),
          child: _buildStatCard(
            context,
            'المفضلة',
            favoriteNotes.toString(),
            Icons.favorite,
            context.likeColor,
          ),
        ),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: _buildStatCard(
            context,
            'عامة',
            publicNotes.toString(),
            Icons.public,
            context.successColor,
          ),
        ),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: _buildStatCard(
            context,
            'المشاهدات',
            totalViews.toString(),
            Icons.visibility,
            context.warningColor,
          ),
        ),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: _buildStatCard(
            context,
            'المشاركات',
            totalShares.toString(),
            Icons.share,
            Theme.of(context).colorScheme.tertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          Icon(icon, size: 32, color: color),
        ],
      ),
    );
  }

  Widget _buildTypeDistribution(
      BuildContext context, PoetryArchiveProvider provider) {
    final notes = provider.notes;
    final typeDistribution = <NoteType, int>{};

    for (var note in notes) {
      typeDistribution[note.type] = (typeDistribution[note.type] ?? 0) + 1;
    }

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'توزيع الأنواع',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (typeDistribution.isEmpty)
              Center(
                child: Text(
                  'لا توجد بيانات',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              Column(
                children: typeDistribution.entries
                    .map((entry) {
                      final percentage =
                          (entry.value / notes.length * 100).toStringAsFixed(1);
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key.arabicName,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                '${entry.value} ($percentage%)',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: entry.value / notes.length,
                              minHeight: 6,
                              backgroundColor:
                                  context.semanticColors.borderSubtle,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _getNoteTypeColor(context, entry.key),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    })
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDistribution(
      BuildContext context, PoetryArchiveProvider provider) {
    final notes = provider.notes;
    final categoryDistribution = <NoteCategory, int>{};

    for (var note in notes) {
      categoryDistribution[note.category] =
          (categoryDistribution[note.category] ?? 0) + 1;
    }

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'توزيع الفئات',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categoryDistribution.entries
                  .map((entry) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.brandContainerColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: context.borderStrongColor.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          '${entry.key.arabicName}: ${entry.value}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementStats(
      BuildContext context, PoetryArchiveProvider provider) {
    final notes = provider.notes;
    final topViewedNote = notes.isNotEmpty
        ? notes.reduce((a, b) => a.viewsCount > b.viewsCount ? a : b)
        : null;
    final topSharedNote = notes.isNotEmpty
        ? notes.reduce((a, b) => a.sharesCount > b.sharesCount ? a : b)
        : null;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الملاحظات الأكثر تفاعلاً',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (topViewedNote != null) ...[
              _buildEngagementItem(
                context,
                'الأكثر مشاهدة',
                topViewedNote.title,
                topViewedNote.viewsCount,
                Icons.visibility,
                context.semanticColors.info,
              ),
              const SizedBox(height: 12),
            ],
            if (topSharedNote != null) ...[
              _buildEngagementItem(
                context,
                'الأكثر مشاركة',
                topSharedNote.title,
                topSharedNote.sharesCount,
                Icons.share,
                Theme.of(context).colorScheme.tertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementItem(
    BuildContext context,
    String label,
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(
      BuildContext context, PoetryArchiveProvider provider) {
    final notes = provider.notes;
    final recentNotes = notes.take(5).toList();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'آخر الملاحظات',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (recentNotes.isEmpty)
              Center(
                child: Text(
                  'لا توجد ملاحظات',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentNotes.length,
                separatorBuilder: (_, __) => Divider(
                  height: 12,
                  color: context.dividerColor,
                ),
                itemBuilder: (context, index) {
                  final note = recentNotes[index];
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatDate(note.updatedAt),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: context.secondaryText),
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
                          color: context.brandContainerColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          note.type.arabicName,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: context.brandTextColor,
                              ),
                        ),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return 'الآن';
      }
      return 'قبل ${difference.inHours}س';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 30) {
      return 'قبل ${difference.inDays}د';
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
