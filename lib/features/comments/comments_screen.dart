
import 'package:qased/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import '../../core/navigation/profile_navigation.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/models/poem_model.dart';
import '../../core/models/comment_model.dart';
import '../../core/providers/interactions_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/app_semantic_colors.dart';

/// شاشة التعليقات على القصيدة
class CommentsScreen extends StatefulWidget {
  final PoemModel poem;

  const CommentsScreen({
    super.key,
    required this.poem,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  late TextEditingController _commentController;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _loadComments();
  }

  void _loadComments() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InteractionsProvider>().loadComments(widget.poem.id);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _handleAddComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء كتابة التعليق')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final interactionsProvider = context.read<InteractionsProvider>();

    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
      );
      return;
    }

    try {
      await interactionsProvider.addComment(
        poemId: widget.poem.id,
        userId: authProvider.currentUser!.id,
        userName: authProvider.currentUser!.name,
        userImage: authProvider.currentUser!.avatar,
        content: content,
      );

      if (mounted) {
        _commentController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إضافة التعليق'),
            duration: Duration(milliseconds: 500),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: context.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    timeago.setLocaleMessages('ar', timeago.ArMessages());

    return Scaffold(
      appBar: AppBar(
        title: Text('التعليقات على "${widget.poem.title}"'),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // قسم كتابة التعليق
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardSurfaceColor,
              boxShadow: [context.cardShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إضافة تعليق',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'اكتب تعليقك هنا...',
                    hintStyle: TextStyle(fontFamily: 'Cairo'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.brandTextColor,
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.brandTextColor.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.brandTextColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleAddComment,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.send,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'إرسال التعليق',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // قسم التعليقات
          Expanded(
            child: Consumer<InteractionsProvider>(
              builder: (context, interactionsProvider, _) {
                final comments =
                    interactionsProvider.getComments(widget.poem.id);
                final isLoading =
                    interactionsProvider.isLoadingComments(widget.poem.id);

                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (comments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.comment_outlined,
                          size: 64,
                          color: context.semanticColors.textTertiary.withValues(alpha: 0.55),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا توجد تعليقات بعد',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            color: context.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'كن أول من يعلق على هذه القصيدة',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            color:
                                context.secondaryText.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: comments.length,
                  itemBuilder: (context, index) =>
                      _buildCommentItem(context, comments[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(BuildContext context, CommentModel comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardSurfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.borderSubtleColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رأس التعليق (صورة واسم المستخدم)
          Row(
            children: [
              GestureDetector(
                onTap: () => openProfile(context, comment.userId),
                child: UserAvatar(
                  radius: 24,
                  imageRef: comment.getValidAvatarUrl(),
                  name: comment.userName,
                  userId: comment.userId,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => openProfile(context, comment.userId),
                      child: Text(
                        comment.userName,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: context.primaryText,
                          decoration: TextDecoration.underline,
                          decorationColor:
                              context.secondaryText.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                    Text(
                      timeago.format(comment.createdAt, locale: 'ar'),
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: context.secondaryText.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // نص التعليق
          Text(
            comment.content,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              color: context.primaryText,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),

          // أزرار التفاعل مع التعليق
          Row(
            children: [
              InkWell(
                onTap: () {
                  // TODO: إضافة إعجاب على التعليق
                },
                child: Row(
                  children: [
                    Icon(
                      comment.likes.isNotEmpty
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 16,
                      color: context.likeColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      comment.likesCount.toString(),
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: context.likeColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              InkWell(
                onTap: () {
                  // TODO: الرد على التعليق
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.reply,
                      size: 16,
                      color: context.commentColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'رد',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: context.commentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
