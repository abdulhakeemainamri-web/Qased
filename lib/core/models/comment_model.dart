import 'package:cloud_firestore/cloud_firestore.dart';

/// نموذج التعليق
class CommentModel {
  final String id;
  final String poemId;
  final String userId;
  final String userName;
  final String? userImage;
  final String content;
  final DateTime createdAt;
  final List<String> likes; // IDs من المستخدمين اللي عجبهم التعليق
  final List<CommentModel> replies; // الردود على التعليق

  CommentModel({
    required this.id,
    required this.poemId,
    required this.userId,
    required this.userName,
    this.userImage,
    required this.content,
    required this.createdAt,
    this.likes = const [],
    this.replies = const [],
  });

  // تحويل من JSON
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      poemId: json['poemId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      userImage: json['userImage'] as String?,
      content: json['content'] as String,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likes: List<String>.from(json['likes'] as List? ?? []),
      replies: (json['replies'] as List?)
              ?.map((r) => CommentModel.fromJson(r as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  // تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'poemId': poemId,
      'userId': userId,
      'userName': userName,
      'userImage': userImage,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'likes': likes,
      'replies': replies.map((r) => r.toJson()).toList(),
    };
  }

  // نسخ مع تعديل
  CommentModel copyWith({
    String? id,
    String? poemId,
    String? userId,
    String? userName,
    String? userImage,
    String? content,
    DateTime? createdAt,
    List<String>? likes,
    List<CommentModel>? replies,
  }) {
    return CommentModel(
      id: id ?? this.id,
      poemId: poemId ?? this.poemId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      replies: replies ?? this.replies,
    );
  }

  // عدد الإعجابات
  int get likesCount => likes.length;

  // عدد الردود
  int get repliesCount => replies.length;

  String getValidAvatarUrl() {
    if (userImage != null && userImage!.isNotEmpty && userImage != 'null') {
      try {
        Uri.parse(userImage!);
        return userImage!;
      } catch (e) {
        return 'https://i.pravatar.cc/150?img=12';
      }
    }
    return 'https://i.pravatar.cc/150?img=12';
  }
}
