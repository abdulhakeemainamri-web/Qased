import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../core/data/di/service_locator.dart';
import '../../core/models/poem_model.dart';
import '../../core/models/poem_source.dart';
import '../../core/services/poetry_match_service.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../poem_details/poem_details_screen.dart';

/// «عرض الكل» — القائمة الكاملة لمجاريات صاحب الملف والقصائد التي جُوريت.
///
/// للزائرين: مجاريات الشاعر المعروض فقط («قصائدي التي جُوريت» خاصة بالمالك).
class PoetryMatchAllScreen extends StatefulWidget {
  const PoetryMatchAllScreen({
    super.key,
    required this.profileUserId,
    required this.isCurrentUser,
  });

  final String profileUserId;
  final bool isCurrentUser;

  @override
  State<PoetryMatchAllScreen> createState() => _PoetryMatchAllScreenState();
}

class _PoetryMatchAllScreenState extends State<PoetryMatchAllScreen> {
  bool _loading = true;
  Object? _error;
  List<PoemModel> _myReplies = const [];
  List<({PoemModel reply, PoemModel? original})> _received = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<PoemModel?> _poem(String id) async {
    try {
      return await ServiceLocator.instance.poemsRepository.getPoem(id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final mine = await PoetryMatchService.instance
          .repliesByPoet(widget.profileUserId, limit: 100);
      final myReplies = <PoemModel>[];
      for (final r in mine) {
        final poem = await _poem(r.poemId);
        if (poem != null) myReplies.add(poem);
      }

      final received = <({PoemModel reply, PoemModel? original})>[];
      if (widget.isCurrentUser) {
        final links = await PoetryMatchService.instance
            .repliesToMyPoems(widget.profileUserId, limit: 100);
        for (final link in links) {
          final replyPoem = await _poem(link.poemId);
          if (replyPoem == null) continue;
          final original = await _poem(link.originalPoemId);
          received.add((reply: replyPoem, original: original));
        }
      }

      if (!mounted) return;
      setState(() {
        _myReplies = myReplies;
        _received = received;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  void _open(PoemModel poem) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PoemDetailsScreen(poem: PoemModelSource(poem)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isCurrentUser ? 'المجاريات الشعرية' : 'مجاريات الشاعر'),
          backgroundColor: context.cardSurfaceColor,
          foregroundColor: context.brandTextColor,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 40, color: context.errorColor),
                        const SizedBox(height: 10),
                        const Text('تعذر تحميل المجاريات'),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _load,
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_myReplies.isNotEmpty) ...[
                        _sectionHeader(context, widget.isCurrentUser
                            ? 'مجارَياتي (${_myReplies.length})'
                            : 'مجاريات الشاعر (${_myReplies.length})'),
                        for (final poem in _myReplies)
                          _entry(
                            context,
                            title: poem.title,
                            subtitle: '${poem.poetName} · '
                                '${timeago.format(poem.createdAt, locale: 'ar')}',
                            onTap: () => _open(poem),
                          ),
                      ],
                      if (widget.isCurrentUser && _received.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _sectionHeader(context,
                            'قصائدي التي جُوريت (${_received.length})'),
                        for (final item in _received)
                          _entry(
                            context,
                            title: item.reply.title,
                            subtitle: item.original != null
                                ? 'مجاراة لـ «${item.original!.title}» · '
                                    '${item.reply.poetName}'
                                : 'مجاراة لقصيدة سابقة · ${item.reply.poetName}',
                            onTap: () => _open(item.reply),
                          ),
                      ],
                      if (_myReplies.isEmpty &&
                          (!widget.isCurrentUser || _received.isEmpty))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Column(
                            children: [
                              Icon(Icons.format_quote_rounded,
                                  size: 52,
                                  color: semantic.textSecondary),
                              const SizedBox(height: 12),
                              const Text(
                                'لا توجد مجاريات بعد',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: context.semanticColors.textSecondary,
        ),
      ),
    );
  }

  Widget _entry(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final semantic = context.semanticColors;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: context.cardSurfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(Icons.auto_awesome, color: context.brandTextColor),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, color: semantic.textSecondary),
        ),
        trailing: Icon(Icons.chevron_left, color: semantic.textSecondary),
      ),
    );
  }
}
