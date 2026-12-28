import 'package:flutter/material.dart';

import '../../core/data/di/service_locator.dart';
import '../../core/models/poem_model.dart';
import '../../core/models/poem_source.dart';
import '../../core/models/poetry_match_model.dart';
import '../../core/services/poetry_match_service.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../poem_details/poem_details_screen.dart';
import 'widgets/poetry_reply_card.dart';

/// «ساحة المجاراة» — استكشاف الجوابيات المعروفة على هذا الجهاز.
///
/// المصدر: القصائد الموسومة «مجاراة» (وسم محمول يزامن مع القصيدة نفسها) —
/// فالجوابيات القادمة من أجهزة أخرى تُرى هنا بعد المزامنة دون أي تعديل.
/// الإغناء بنوع المجاراة/القصيدة الأساس يأتي من الرابط المحلي إن وُجد فقط.
class PoetryMatchArenaScreen extends StatefulWidget {
  const PoetryMatchArenaScreen({super.key});

  @override
  State<PoetryMatchArenaScreen> createState() => _PoetryMatchArenaScreenState();
}

class _PoetryMatchArenaScreenState extends State<PoetryMatchArenaScreen> {
  static const int _pageSize = 20;

  String? _poemType; // null = الكل · classical | free | prose
  String _sort = 'createdAt'; // createdAt | likes

  bool _initialLoading = true;
  bool _loadingMore = false;
  Object? _error;
  bool _hasMore = true;
  int _totalCount = 0;
  int _weekCount = 0;
  final List<PoemModel> _items = [];
  final Map<String, PoeticReply> _localLinks = {};
  final Map<String, String> _originalTitles = {}; // عنوان الأصل (للروابط المحلية فقط)

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _initialLoading = true;
      _error = null;
      _items.clear();
      _localLinks.clear();
      _originalTitles.clear();
      _hasMore = true;
    });
    try {
      final totals = await Future.wait([
        PoetryMatchService.instance.countReplyPoems(poemType: _poemType),
        PoetryMatchService.instance.repliesThisWeekCount(),
      ]);
      await _loadPage(reset: true);
      if (!mounted) return;
      setState(() {
        _totalCount = totals[0];
        _weekCount = totals[1];
        _initialLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _initialLoading = false;
        });
      }
    }
  }

  Future<void> _loadPage({bool reset = false}) async {
    final offset = reset ? 0 : _items.length;
    final ids = await PoetryMatchService.instance.recentReplyPoemIds(
      limit: _pageSize,
      offset: offset,
      poemType: _poemType,
      sort: _sort,
    );

    final repo = ServiceLocator.instance.poemsRepository;
    final fetched = <PoemModel>[];
    for (final id in ids) {
      try {
        final poem = await repo.getPoem(id);
        if (poem != null) fetched.add(poem); // محذوفة ⇒ تُتجاهل بصمت
      } catch (_) {}
    }
    // إثراء محلي من الرباط (نوع المجاراة والقصيدة الأساس) إن وُجد
    for (final poem in fetched) {
      if (_localLinks.containsKey(poem.id)) continue;
      final link = await PoetryMatchService.instance.replyFor(poem.id);
      if (link != null) {
        _localLinks[poem.id] = link;
        // عنوان الأصل لاستكمال بطاقة «مجاراة لـ … — عرض الأصل»
        try {
          final original =
              await repo.getPoem(link.originalPoemId);
          if (original != null) {
            _originalTitles[poem.id] = original.title;
          }
        } catch (_) {}
      }
    }

    if (!mounted) return;
    setState(() {
      if (reset) {
        _items
          ..clear()
          ..addAll(fetched);
      } else {
        _items.addAll(fetched);
      }
      _hasMore = ids.length == _pageSize;
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      await _loadPage();
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _openPoem(PoemModel poem) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PoemDetailsScreen(poem: PoemModelSource(poem)),
      ),
    );
  }

  Future<void> _openOriginal(PoeticReply link) async {
    try {
      final original = await ServiceLocator.instance.poemsRepository
          .getPoem(link.originalPoemId);
      if (!mounted || original == null) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PoemDetailsScreen(poem: PoemModelSource(original)),
        ),
      );
    } catch (_) {}
  }

  Future<void> _applyFilter({
    Object? poemType = _unset,
    String? sort,
  }) async {
    setState(() {
      if (!identical(poemType, _unset)) {
        _poemType = poemType as String?;
      }
      if (sort != null) _sort = sort;
    });
    await _reload();
  }

  static const Object _unset = Object();

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ساحة المجاراة'),
          backgroundColor: context.cardSurfaceColor,
          foregroundColor: context.brandTextColor,
          elevation: 0,
          leading: const BackButton(),
        ),
        body: Column(
          children: [
            // ── بطاقة الإحصاء + التوعية ─────────────────────────
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: context.brandGradient,
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Row(
                  children: [
                    const Icon(Icons.diversity_3_rounded,
                        size: 40, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _totalCount == 0
                                ? 'لا توجد مجاريات بعد'
                                : '$_totalCount مجاراة على هذا الجهاز',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'Amiri',
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _weekCount > 0
                                ? '+$_weekCount هذا الأسبوع'
                                : 'تُحدّث تلقائيًا مع المزامنة',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              'تُعرض المجاريات المتزامنة على هذا الجهاز',
              style: TextStyle(fontSize: 10.5, color: semantic.textSecondary),
            ),
            const SizedBox(height: 6),

            // ── الفلاتر + الترتيب ────────────────────────────────
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _filterChip(context, null, 'الكل'),
                  _filterChip(context, 'classical', 'عمودي'),
                  _filterChip(context, 'free', 'حر'),
                  _filterChip(context, 'prose', 'نثري'),
                  const SizedBox(width: 12),
                  const VerticalDivider(width: 1, indent: 10, endIndent: 10),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('الأحدث'),
                    selected: _sort == 'createdAt',
                    onSelected: (_) => _applyFilter(sort: 'createdAt'),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: const Text('الأكثر إعجابًا'),
                    selected: _sort == 'likes',
                    onSelected: (_) => _applyFilter(sort: 'likes'),
                  ),
                ],
              ),
            ),

            // ── القائمة ─────────────────────────────────────────
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(BuildContext context, String? value, String label) {
    final selected = _poemType == value;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => _applyFilter(poemType: value),
        selectedColor: context.brandContainerColor,
        labelStyle: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          color: selected
              ? context.onBrandContainerColor
              : context.semanticColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final semantic = context.semanticColors;
    if (_initialLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 40, color: context.errorColor),
            const SizedBox(height: 10),
            const Text('تعذر تحميل الساحة'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _reload,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.format_quote_rounded,
                  size: 56, color: semantic.textSecondary),
              const SizedBox(height: 14),
              const Text(
                'لا توجد مجاريات هنا بعد',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'انشر جوابية من أي قصيدة عبر زر «جارِ هذه القصيدة» —\n'
                'أو انتظر مزامنة مجاريات شعراء آخرين على جهازك',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: semantic.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: _items.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _items.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: _loadingMore
                  ? const CircularProgressIndicator.adaptive()
                  : OutlinedButton.icon(
                      onPressed: _loadMore,
                      icon: const Icon(Icons.expand_more),
                      label: const Text('تحميل المزيد من المجاريات'),
                    ),
            ),
          );
        }

        final poem = _items[index];
        final link = _localLinks[poem.id];
        return PoetryReplyCard(
          key: ValueKey(poem.id),
          reply: poem,
          onOpen: () => _openPoem(poem),
          onOpenOriginal:
              link == null ? null : () => _openOriginal(link),
          originalTitle: _originalTitles[poem.id],
          originalAuthorName: null,
        );
      },
    );
  }
}
