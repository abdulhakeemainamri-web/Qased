import 'package:flutter/material.dart';

import '../../../core/data/di/service_locator.dart';
import '../../../core/models/poem_model.dart';
import '../../../core/models/poem_source.dart';
import '../../../core/models/poetry_match_model.dart';
import '../../../core/services/poetry_match_service.dart';
import '../../../core/theme/app_semantic_colors.dart';
import '../../poem_details/poem_details_screen.dart';
import 'poetry_reply_card.dart';

/// قسم «مجاريات هذه القصيدة» — يُضمَّن في صفحة تفاصيل القصيدة الأساس.
///
/// يعيد التحميل عند الظهور وعند أي تغيّر محلي في الروابط؛
/// كل بطاقة تُفتح كاملة في شاشة التفاصيل كقصيدة عادية مع بطاقة المرجع.
class PoetryRepliesSection extends StatefulWidget {
  const PoetryRepliesSection({
    super.key,
    required this.originalPoemId,
    required this.onCompose,
  });

  final String originalPoemId;

  /// فتح شاشة الإنشاء مربوطة بهذه القصيدة (يرسلها المُضمِّن).
  final VoidCallback onCompose;

  @override
  State<PoetryRepliesSection> createState() => _PoetryRepliesSectionState();
}

class _PoetryRepliesSectionState extends State<PoetryRepliesSection> {
  bool _loading = true;
  Object? _error;
  int _count = 0;
  List<PoeticReply> _replies = const [];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(PoetryRepliesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.originalPoemId != widget.originalPoemId) {
      _reload();
    }
  }

  Future<void> _reload() async {
    if (mounted) setState(() { _loading = true; _error = null; });
    try {
      final count = await PoetryMatchService.instance
          .repliesCountFor(widget.originalPoemId);
      final replies = await PoetryMatchService.instance
          .repliesFor(widget.originalPoemId, limit: 6);
      if (!mounted) return;
      setState(() {
        _count = count;
        _replies = replies;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = e; });
    }
  }

  Future<PoemModel?> _poemFor(String id) async {
    try {
      return await ServiceLocator.instance.poemsRepository.getPoem(id);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: semantic.borderSubtle),
        boxShadow: [context.cardShadow],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.diversity_3_outlined,
                    size: 20, color: context.brandTextColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _count == 0 ? 'مجاريات هذه القصيدة' : 'مجاريات هذه القصيدة ($_count)',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: context.brandTextColor,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onCompose,
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('جارِ هذه القصيدة'),
                  style: TextButton.styleFrom(
                    foregroundColor: context.brandTextColor,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        size: 18, color: context.errorColor),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('تعذر تحميل المجاريات',
                          style: TextStyle(fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: _reload,
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              )
            else if (_replies.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Icon(Icons.format_quote_rounded,
                        size: 34, color: semantic.textSecondary),
                    const SizedBox(height: 6),
                    const Text(
                      'كن أول من يجاري هذه القصيدة — لا توجد مجاريات بعد',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: widget.onCompose,
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('جارِ هذه القصيدة'),
                    ),
                  ],
                ),
              )
            else ...[
              for (var i = 0; i < _replies.length; i++)
                _ReplyTile(
                  key: ValueKey(_replies[i].poemId),
                  poemId: _replies[i].poemId,
                  onLoadPoem: _poemFor,
                  onOpen: (poem) => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PoemDetailsScreen(poem: PoemModelSource(poem)),
                    ),
                  ),
                ),
              if (_count > _replies.length)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+ ${_count - _replies.length} مجاراة أخرى — معروضة الأحدث أولًا',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: semantic.textSecondary,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// صف مجاراة واحد — يقرأ النص من SQLite كالمعتاد (لا نسخ للنصوص).
class _ReplyTile extends StatelessWidget {
  const _ReplyTile({
    super.key,
    required this.poemId,
    required this.onLoadPoem,
    required this.onOpen,
  });

  final String poemId;
  final Future<PoemModel?> Function(String id) onLoadPoem;
  final ValueChanged<PoemModel> onOpen;

  /// يُنشأ مرة واحدة — لا future جديد مع كل rebuild (كان يسبب قراءات متكررة).
  late final Future<PoemModel?> _poemFuture = onLoadPoem(poemId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PoemModel?>(
      future: _poemFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: LinearProgressIndicator(minHeight: 2),
          );
        }
        final poem = snapshot.data;
        if (poem == null) {
          // قصيدة محذوفة — لا تُظهر صفًا فارغًا؛ فقط تجاهلها بصمت آمن
          return const SizedBox.shrink();
        }
        return PoetryReplyCard(
          reply: poem,
          onOpen: () => onOpen(poem),
        );
      },
    );
  }
}
