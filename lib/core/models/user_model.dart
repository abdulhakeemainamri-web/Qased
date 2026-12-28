import 'package:qased/core/services/app_logger.dart';
/// نموذج المستخدم (شاعر أو قارئ)
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final String avatar; // صورة المستخدم
  final UserType userType;
  final String bio; // نبذة عن الشاعر
  final List<String> poeticSchools; // المدارس الشعرية المفضلة
  final DateTime createdAt;
  final DateTime? joinedAt; // تاريخ الانضمام
  int followersCount;
  int followingCount;
  int poemsCount;
  final List<String>? awards; // الجوائز
  final String country; // البلد
  final String? username; // معرّف علني فريد (nullable — حسابات قديمة)

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    required this.avatar,
    required this.userType,
    this.bio = '',
    this.poeticSchools = const [],
    required this.createdAt,
    this.joinedAt,
    this.followersCount = 0,
    this.followingCount = 0,
    this.poemsCount = 0,
    this.awards,
    this.country = '',
    this.username,
  });

  String getValidAvatarUrl() {
    final raw = avatar.trim();
    if (raw.isEmpty || raw == 'null') return '';
    if (raw.startsWith('file://')) {
      try {
        return Uri.parse(raw).toFilePath();
      } catch (_) {
        return '';
      }
    }
    // رابط شبكة أو مسار ملف محلي دائم — كلاهما صورة حقيقية تُعرض.
    if (raw.startsWith('http://') ||
        raw.startsWith('https://') ||
        raw.contains('/')) {
      return raw;
    }
    return '';
  }

  // تحويل من JSON مع معالجة شاملة
  factory UserModel.fromJson(Map<String, dynamic> json) {
    try {
      String id = json['id'] as String? ?? '';
      String name = json['name'] as String? ?? '';
      String email = json['email'] as String? ?? '';
      String? profileImage = json['profileImage'] as String?;
      
      String avatar = '';
      if (json['avatar'] is String && (json['avatar'] as String).isNotEmpty) {
        avatar = (json['avatar'] as String).trim();
      } else if (json['profileImage'] is String && (json['profileImage'] as String).isNotEmpty) {
        avatar = (json['profileImage'] as String).trim();
      }
      
      UserType userType = UserType.reader;
      if (json['userType'] is String) {
        final typeStr = json['userType'] as String;
        userType = UserType.values.firstWhere(
          (e) => e.toString().contains(typeStr),
          orElse: () => UserType.reader,
        );
      }
      
      return UserModel(
        id: id,
        name: name,
        email: email,
        profileImage: profileImage,
        avatar: avatar,
        userType: userType,
        bio: (json['bio'] as String?) ?? '',
        poeticSchools: json['poeticSchools'] != null
            ? List<String>.from(json['poeticSchools'] as List? ?? [])
            : [],
        createdAt: json['createdAt'] is String 
          ? DateTime.parse(json['createdAt'] as String)
          : (json['createdAt'] is DateTime ? json['createdAt'] as DateTime : DateTime.now()),
        joinedAt: json['joinedAt'] is String 
          ? DateTime.parse(json['joinedAt'] as String)
          : (json['joinedAt'] is DateTime ? json['joinedAt'] as DateTime : null),
        followersCount: (json['followersCount'] as int?) ?? 0,
        followingCount: (json['followingCount'] as int?) ?? 0,
        poemsCount: (json['poemsCount'] as int?) ?? 0,
        awards: json['awards'] != null
            ? List<String>.from(json['awards'] as List? ?? [])
            : null,
        country: (json['country'] as String?) ?? '',
        username: (json['username'] as String?)?.trim().isEmpty == true
            ? null
            : (json['username'] as String?)?.trim(),
      );
    } catch (e) {
      AppLogger.info('❌ Error parsing UserModel from JSON: $e');
      rethrow;
    }
  }

  // تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'avatar': avatar,
      'userType': userType.toString().split('.').last,
      'bio': bio,
      'poeticSchools': poeticSchools,
      'createdAt': createdAt.toIso8601String(),
      'joinedAt': joinedAt?.toIso8601String(),
      'followersCount': followersCount,
      'followingCount': followingCount,
      'poemsCount': poemsCount,
      'awards': awards,
      'country': country,
      'username': username,
    };
  }

  // نسخ مع تعديل
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImage,
    String? avatar,
    UserType? userType,
    String? bio,
    List<String>? poeticSchools,
    DateTime? createdAt,
    DateTime? joinedAt,
    int? followersCount,
    int? followingCount,
    int? poemsCount,
    List<String>? awards,
    String? country,
    String? username,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      avatar: avatar ?? this.avatar,
      userType: userType ?? this.userType,
      bio: bio ?? this.bio,
      poeticSchools: poeticSchools ?? this.poeticSchools,
      createdAt: createdAt ?? this.createdAt,
      joinedAt: joinedAt ?? this.joinedAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      poemsCount: poemsCount ?? this.poemsCount,
      awards: awards ?? this.awards,
      country: country ?? this.country,
      username: username ?? this.username,
    );
  }
}

/// نوع المستخدم
enum UserType {
  poet, // شاعر
  reader, // قارئ
}
