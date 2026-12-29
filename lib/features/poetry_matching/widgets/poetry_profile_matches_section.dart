import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/data/di/service_locator.dart';
import '../../../core/models/poem_model.dart';
import '../../../core/models/poem_source.dart';
import '../../../core/models/poetry_match_model.dart';
import '../../../core/services/poetry_match_service.dart';
import '../../../core/theme/app_semantic_colors.dart';
import '../../poem_details/poem_details_screen.dart';
import '../poetry_match_all_screen.dart';

/// قسم «المجاريات الشعرية» في الملف الشخصي:
/// - «مجارَياتي»: أحدث مجاريات صاحب الملف (الكل يرى — المجاريات قصائد عامة).
/// - «قصائدي التي جُوريت»: أحدث من جارى قصائدي — للمالك فقط.
///
/// بطاقة واحدة تستعرض حتى 3 عناصر من كل قسم + العدد الكلي من SQLite.
/// الفشل صامت نسبيًا: إخفاء الأقسام الفارغة بدل خطأ ظاهر في الملف الشخصي.
class PoetryMatchProfileSection extends StatefulWidget {
  const PoetryMatchProfileSection({
    super.key,
    required this.profileUserId,
    required this.isCurrentUser,
  });

  final String profileUserId;
  final bool isCurrentUser;

  @override
  State<PoetryMatchProfileSection> createState() =>
      _PoetryMatchProfileSectionState();
}

class _PoetryMatchProfileSectionState extends State<PoetryMatchProfileSection> {
  bool _loading = true;
  List<PoemModel> _myReplies = const [];
  List<_ReceivedReply> _received = const [];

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
    try {
      final replies = await PoetryMatchService.instance
          .repliesByPoet(widget.profileUserId, limit: 3);
      final myReplies = <PoemModel>[];
      for (final r in replies) {
        final poem = await _poem(r.poemId);
        if (poem != null) myReplies.add(poem);
      }

      final received = <_ReceivedReply>[];
      if (widget.isCurrentUser) {
        final receivedLinks = await PoetryMatchService.instance
            .repliesToMyPoems(widget.profileUserId, limit: 3);
        for (final link in receivedLinks) {
          final replyPoem = await _poem(link.poemId);
          if (replyPoem == null) continue; // قصيدة محذوفة — لا تُعرض
          final original = await _poem(link.originalPoemId);
          received.add(_ReceivedReply(reply: replyPoem, original: original, link: link));
        }
      }

      if (!mounted) return;
      setState(() {
        _myReplies = myReplies;
        _received = received;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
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
    if (_loading) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final showMy = _myReplies.isNotEmpty;
    final showReceived = widget.isCurrentUser && _received.isNotEmpty;
    if (!showMy && !showReceived) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBackground,
            borderRadius: BorderRadius.circular(16),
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
                        color: context.brandTextColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      widget.isCurrentUser ? 'المجاريات الشعرية' : 'المجاريات',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: context.primaryText,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PoetryMatchAllScreen(
                              profileUserId: widget.profileUserId,
                              isCurrentUser: widget.isCurrentUser,
                            ),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: context.brandTextColor,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                      ),
                      child: const Text('عرض الكل'),
                    ),
                  ],
                ),
                if (showMy) ...[
                  const SizedBox(height: 12),
                  Text(
                    widget.isCurrentUser ? 'مجارَياتي' : 'مجاريات الشاعر',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: semantic.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final poem in _myReplies)
                    _MatchTile(
                      title: poem.title,
                      subtitle: '${poem.poetName} · '
                          '${timeago.format(poem.createdAt, locale: 'ar')}',
                      likes: poem.likesCount,
                      onTap: () => _open(poem),
                    ),
                ],
                if (showReceived) ...[
                  const SizedBox(height: 14),
                  Text(
                    'قصائدي التي جُوريت',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: semantic.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final item in _received)
                    _MatchTile(
                      title: item.reply.title,
                      subtitle: item.original != null
                          ? 'مجاراة لـ «${item.original!.title}» · ${item.reply.poetName}'
                          : 'مجاراة لقصيدة سابقة · ${item.reply.poetName}',
                      likes: item.reply.likesCount,
                      onTap: () => _open(item.reply),
                    ),
                ],
              ],
            ),
          ),
        ),
    );
  }
}

class _ReceivedReply {
  const _ReceivedReply({
    required this.reply,
    required this.original,
    required this.link,
  });

  final PoemModel reply;
  final PoemModel? original;
  final PoeticReply link;
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.title,
    required this.subtitle,
    required this.likes,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final int likes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  gradient: context.brandGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: context.brandTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: semantic.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (likes > 0) ...[
                const SizedBox(width: 8),
                Icon(Icons.favorite, size: 13, color: context.likeColor),
                const SizedBox(width: 3),
                Text(
                  '$likes',
                  style: TextStyle(fontSize: 11, color: semantic.textSecondary),
                ),
              ],
              const SizedBox(width: 4),
              Icon(Icons.chevron_left,
                  size: 18, color: semantic.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

