// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, UserEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _usernameMeta =
      const VerificationMeta('username');
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
      'username', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
      'avatar', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _profileImageMeta =
      const VerificationMeta('profileImage');
  @override
  late final GeneratedColumn<String> profileImage = GeneratedColumn<String>(
      'profile_image', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _userTypeMeta =
      const VerificationMeta('userType');
  @override
  late final GeneratedColumn<String> userType = GeneratedColumn<String>(
      'user_type', aliasedName, false,
      check: () => userType.isIn(['poet', 'reader']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('reader'));
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
      'bio', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryMeta =
      const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
      'country', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _poeticSchoolsMeta =
      const VerificationMeta('poeticSchools');
  @override
  late final GeneratedColumn<String> poeticSchools = GeneratedColumn<String>(
      'poetic_schools', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _awardsMeta = const VerificationMeta('awards');
  @override
  late final GeneratedColumn<String> awards = GeneratedColumn<String>(
      'awards', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _joinedAtMeta =
      const VerificationMeta('joinedAt');
  @override
  late final GeneratedColumn<int> joinedAt = GeneratedColumn<int>(
      'joined_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _followersCountMeta =
      const VerificationMeta('followersCount');
  @override
  late final GeneratedColumn<int> followersCount = GeneratedColumn<int>(
      'followers_count', aliasedName, false,
      check: () =>
          ComparableExpr(followersCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _followingCountMeta =
      const VerificationMeta('followingCount');
  @override
  late final GeneratedColumn<int> followingCount = GeneratedColumn<int>(
      'following_count', aliasedName, false,
      check: () =>
          ComparableExpr(followingCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _poemsCountMeta =
      const VerificationMeta('poemsCount');
  @override
  late final GeneratedColumn<int> poemsCount = GeneratedColumn<int>(
      'poems_count', aliasedName, false,
      check: () =>
          ComparableExpr(poemsCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isGuestMeta =
      const VerificationMeta('isGuest');
  @override
  late final GeneratedColumn<bool> isGuest = GeneratedColumn<bool>(
      'is_guest', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_guest" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        username,
        name,
        email,
        avatar,
        profileImage,
        userType,
        bio,
        country,
        poeticSchools,
        awards,
        joinedAt,
        followersCount,
        followingCount,
        poemsCount,
        isActive,
        isGuest,
        createdAt,
        updatedAt,
        version,
        syncStatus,
        isDeleted,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<UserEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('username')) {
      context.handle(_usernameMeta,
          username.isAcceptableOrUnknown(data['username']!, _usernameMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('avatar')) {
      context.handle(_avatarMeta,
          avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta));
    }
    if (data.containsKey('profile_image')) {
      context.handle(
          _profileImageMeta,
          profileImage.isAcceptableOrUnknown(
              data['profile_image']!, _profileImageMeta));
    }
    if (data.containsKey('user_type')) {
      context.handle(_userTypeMeta,
          userType.isAcceptableOrUnknown(data['user_type']!, _userTypeMeta));
    }
    if (data.containsKey('bio')) {
      context.handle(
          _bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta,
          country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('poetic_schools')) {
      context.handle(
          _poeticSchoolsMeta,
          poeticSchools.isAcceptableOrUnknown(
              data['poetic_schools']!, _poeticSchoolsMeta));
    }
    if (data.containsKey('awards')) {
      context.handle(_awardsMeta,
          awards.isAcceptableOrUnknown(data['awards']!, _awardsMeta));
    }
    if (data.containsKey('joined_at')) {
      context.handle(_joinedAtMeta,
          joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta));
    }
    if (data.containsKey('followers_count')) {
      context.handle(
          _followersCountMeta,
          followersCount.isAcceptableOrUnknown(
              data['followers_count']!, _followersCountMeta));
    }
    if (data.containsKey('following_count')) {
      context.handle(
          _followingCountMeta,
          followingCount.isAcceptableOrUnknown(
              data['following_count']!, _followingCountMeta));
    }
    if (data.containsKey('poems_count')) {
      context.handle(
          _poemsCountMeta,
          poemsCount.isAcceptableOrUnknown(
              data['poems_count']!, _poemsCountMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('is_guest')) {
      context.handle(_isGuestMeta,
          isGuest.isAcceptableOrUnknown(data['is_guest']!, _isGuestMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      username: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}username']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      avatar: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar'])!,
      profileImage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}profile_image']),
      userType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_type'])!,
      bio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio'])!,
      country: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      poeticSchools: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poetic_schools'])!,
      awards: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}awards']),
      joinedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}joined_at']),
      followersCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}followers_count'])!,
      followingCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}following_count'])!,
      poemsCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}poems_count'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      isGuest: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_guest'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class UserEntity extends DataClass implements Insertable<UserEntity> {
  /// معرّف UUID مشترك مع PostgreSQL (لا auto-increment)
  final String id;

  /// اسم المستخدم الفريد (nullable — الحسابات القديمة قد لا تملكه؛ NULL مسموح متعددًا في SQLite)
  final String? username;

  /// الاسم الظاهر (display_name في المواصفة)
  final String name;

  /// البريد — قد يكون فارغًا للضيف؛ بدون UNIQUE إلزامي (الضيف قد يكون '' بلا بريد)
  final String email;

  /// مسار/رابط الصورة الشخصية (ملف محلي أو URL سحابي — لا ثنائيات في القاعدة)
  final String avatar;

  /// حقل قديم متوافق (UserModel.profileImage)
  final String? profileImage;

  /// نوع المستخدم: poet | reader
  final String userType;

  /// نبذة الشاعر
  final String bio;

  /// البلد
  final String country;

  /// المدارس الشعرية — JSON array
  final String poeticSchools;

  /// الجوائز — JSON array (nullable)
  final String? awards;

  /// تاريخ الانضمام (epoch ms UTC)
  final int? joinedAt;
  final int followersCount;
  final int followingCount;
  final int poemsCount;

  /// نشط؟
  final bool isActive;

  /// حساب ضيف محلي صريح (فصل صريح عن الحساب السحابي)
  final bool isGuest;

  /// تاريخ الإنشاء (epoch ms UTC)
  final int createdAt;

  /// آخر تعديل (epoch ms UTC)
  final int updatedAt;

  /// إصدار التعاملات المتفائلة (Optimistic Concurrency)
  final int version;
  final String syncStatus;

  /// Tombstone — الحذف لا يُنفَّذ فورًا
  final bool isDeleted;
  final int? deletedAt;
  const UserEntity(
      {required this.id,
      this.username,
      required this.name,
      required this.email,
      required this.avatar,
      this.profileImage,
      required this.userType,
      required this.bio,
      required this.country,
      required this.poeticSchools,
      this.awards,
      this.joinedAt,
      required this.followersCount,
      required this.followingCount,
      required this.poemsCount,
      required this.isActive,
      required this.isGuest,
      required this.createdAt,
      required this.updatedAt,
      required this.version,
      required this.syncStatus,
      required this.isDeleted,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['avatar'] = Variable<String>(avatar);
    if (!nullToAbsent || profileImage != null) {
      map['profile_image'] = Variable<String>(profileImage);
    }
    map['user_type'] = Variable<String>(userType);
    map['bio'] = Variable<String>(bio);
    map['country'] = Variable<String>(country);
    map['poetic_schools'] = Variable<String>(poeticSchools);
    if (!nullToAbsent || awards != null) {
      map['awards'] = Variable<String>(awards);
    }
    if (!nullToAbsent || joinedAt != null) {
      map['joined_at'] = Variable<int>(joinedAt);
    }
    map['followers_count'] = Variable<int>(followersCount);
    map['following_count'] = Variable<int>(followingCount);
    map['poems_count'] = Variable<int>(poemsCount);
    map['is_active'] = Variable<bool>(isActive);
    map['is_guest'] = Variable<bool>(isGuest);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      username: username == null && nullToAbsent
          ? const Value.absent()
          : Value(username),
      name: Value(name),
      email: Value(email),
      avatar: Value(avatar),
      profileImage: profileImage == null && nullToAbsent
          ? const Value.absent()
          : Value(profileImage),
      userType: Value(userType),
      bio: Value(bio),
      country: Value(country),
      poeticSchools: Value(poeticSchools),
      awards:
          awards == null && nullToAbsent ? const Value.absent() : Value(awards),
      joinedAt: joinedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(joinedAt),
      followersCount: Value(followersCount),
      followingCount: Value(followingCount),
      poemsCount: Value(poemsCount),
      isActive: Value(isActive),
      isGuest: Value(isGuest),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      syncStatus: Value(syncStatus),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory UserEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserEntity(
      id: serializer.fromJson<String>(json['id']),
      username: serializer.fromJson<String?>(json['username']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      avatar: serializer.fromJson<String>(json['avatar']),
      profileImage: serializer.fromJson<String?>(json['profileImage']),
      userType: serializer.fromJson<String>(json['userType']),
      bio: serializer.fromJson<String>(json['bio']),
      country: serializer.fromJson<String>(json['country']),
      poeticSchools: serializer.fromJson<String>(json['poeticSchools']),
      awards: serializer.fromJson<String?>(json['awards']),
      joinedAt: serializer.fromJson<int?>(json['joinedAt']),
      followersCount: serializer.fromJson<int>(json['followersCount']),
      followingCount: serializer.fromJson<int>(json['followingCount']),
      poemsCount: serializer.fromJson<int>(json['poemsCount']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isGuest: serializer.fromJson<bool>(json['isGuest']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'username': serializer.toJson<String?>(username),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'avatar': serializer.toJson<String>(avatar),
      'profileImage': serializer.toJson<String?>(profileImage),
      'userType': serializer.toJson<String>(userType),
      'bio': serializer.toJson<String>(bio),
      'country': serializer.toJson<String>(country),
      'poeticSchools': serializer.toJson<String>(poeticSchools),
      'awards': serializer.toJson<String?>(awards),
      'joinedAt': serializer.toJson<int?>(joinedAt),
      'followersCount': serializer.toJson<int>(followersCount),
      'followingCount': serializer.toJson<int>(followingCount),
      'poemsCount': serializer.toJson<int>(poemsCount),
      'isActive': serializer.toJson<bool>(isActive),
      'isGuest': serializer.toJson<bool>(isGuest),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  UserEntity copyWith(
          {String? id,
          Value<String?> username = const Value.absent(),
          String? name,
          String? email,
          String? avatar,
          Value<String?> profileImage = const Value.absent(),
          String? userType,
          String? bio,
          String? country,
          String? poeticSchools,
          Value<String?> awards = const Value.absent(),
          Value<int?> joinedAt = const Value.absent(),
          int? followersCount,
          int? followingCount,
          int? poemsCount,
          bool? isActive,
          bool? isGuest,
          int? createdAt,
          int? updatedAt,
          int? version,
          String? syncStatus,
          bool? isDeleted,
          Value<int?> deletedAt = const Value.absent()}) =>
      UserEntity(
        id: id ?? this.id,
        username: username.present ? username.value : this.username,
        name: name ?? this.name,
        email: email ?? this.email,
        avatar: avatar ?? this.avatar,
        profileImage:
            profileImage.present ? profileImage.value : this.profileImage,
        userType: userType ?? this.userType,
        bio: bio ?? this.bio,
        country: country ?? this.country,
        poeticSchools: poeticSchools ?? this.poeticSchools,
        awards: awards.present ? awards.value : this.awards,
        joinedAt: joinedAt.present ? joinedAt.value : this.joinedAt,
        followersCount: followersCount ?? this.followersCount,
        followingCount: followingCount ?? this.followingCount,
        poemsCount: poemsCount ?? this.poemsCount,
        isActive: isActive ?? this.isActive,
        isGuest: isGuest ?? this.isGuest,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
        syncStatus: syncStatus ?? this.syncStatus,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  UserEntity copyWithCompanion(UsersCompanion data) {
    return UserEntity(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      profileImage: data.profileImage.present
          ? data.profileImage.value
          : this.profileImage,
      userType: data.userType.present ? data.userType.value : this.userType,
      bio: data.bio.present ? data.bio.value : this.bio,
      country: data.country.present ? data.country.value : this.country,
      poeticSchools: data.poeticSchools.present
          ? data.poeticSchools.value
          : this.poeticSchools,
      awards: data.awards.present ? data.awards.value : this.awards,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      followersCount: data.followersCount.present
          ? data.followersCount.value
          : this.followersCount,
      followingCount: data.followingCount.present
          ? data.followingCount.value
          : this.followingCount,
      poemsCount:
          data.poemsCount.present ? data.poemsCount.value : this.poemsCount,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isGuest: data.isGuest.present ? data.isGuest.value : this.isGuest,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserEntity(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('avatar: $avatar, ')
          ..write('profileImage: $profileImage, ')
          ..write('userType: $userType, ')
          ..write('bio: $bio, ')
          ..write('country: $country, ')
          ..write('poeticSchools: $poeticSchools, ')
          ..write('awards: $awards, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('followersCount: $followersCount, ')
          ..write('followingCount: $followingCount, ')
          ..write('poemsCount: $poemsCount, ')
          ..write('isActive: $isActive, ')
          ..write('isGuest: $isGuest, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        username,
        name,
        email,
        avatar,
        profileImage,
        userType,
        bio,
        country,
        poeticSchools,
        awards,
        joinedAt,
        followersCount,
        followingCount,
        poemsCount,
        isActive,
        isGuest,
        createdAt,
        updatedAt,
        version,
        syncStatus,
        isDeleted,
        deletedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserEntity &&
          other.id == this.id &&
          other.username == this.username &&
          other.name == this.name &&
          other.email == this.email &&
          other.avatar == this.avatar &&
          other.profileImage == this.profileImage &&
          other.userType == this.userType &&
          other.bio == this.bio &&
          other.country == this.country &&
          other.poeticSchools == this.poeticSchools &&
          other.awards == this.awards &&
          other.joinedAt == this.joinedAt &&
          other.followersCount == this.followersCount &&
          other.followingCount == this.followingCount &&
          other.poemsCount == this.poemsCount &&
          other.isActive == this.isActive &&
          other.isGuest == this.isGuest &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt);
}

class UsersCompanion extends UpdateCompanion<UserEntity> {
  final Value<String> id;
  final Value<String?> username;
  final Value<String> name;
  final Value<String> email;
  final Value<String> avatar;
  final Value<String?> profileImage;
  final Value<String> userType;
  final Value<String> bio;
  final Value<String> country;
  final Value<String> poeticSchools;
  final Value<String?> awards;
  final Value<int?> joinedAt;
  final Value<int> followersCount;
  final Value<int> followingCount;
  final Value<int> poemsCount;
  final Value<bool> isActive;
  final Value<bool> isGuest;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<bool> isDeleted;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.avatar = const Value.absent(),
    this.profileImage = const Value.absent(),
    this.userType = const Value.absent(),
    this.bio = const Value.absent(),
    this.country = const Value.absent(),
    this.poeticSchools = const Value.absent(),
    this.awards = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.followersCount = const Value.absent(),
    this.followingCount = const Value.absent(),
    this.poemsCount = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    this.username = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.avatar = const Value.absent(),
    this.profileImage = const Value.absent(),
    this.userType = const Value.absent(),
    this.bio = const Value.absent(),
    this.country = const Value.absent(),
    this.poeticSchools = const Value.absent(),
    this.awards = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.followersCount = const Value.absent(),
    this.followingCount = const Value.absent(),
    this.poemsCount = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isGuest = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<UserEntity> custom({
    Expression<String>? id,
    Expression<String>? username,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? avatar,
    Expression<String>? profileImage,
    Expression<String>? userType,
    Expression<String>? bio,
    Expression<String>? country,
    Expression<String>? poeticSchools,
    Expression<String>? awards,
    Expression<int>? joinedAt,
    Expression<int>? followersCount,
    Expression<int>? followingCount,
    Expression<int>? poemsCount,
    Expression<bool>? isActive,
    Expression<bool>? isGuest,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<bool>? isDeleted,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (avatar != null) 'avatar': avatar,
      if (profileImage != null) 'profile_image': profileImage,
      if (userType != null) 'user_type': userType,
      if (bio != null) 'bio': bio,
      if (country != null) 'country': country,
      if (poeticSchools != null) 'poetic_schools': poeticSchools,
      if (awards != null) 'awards': awards,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (followersCount != null) 'followers_count': followersCount,
      if (followingCount != null) 'following_count': followingCount,
      if (poemsCount != null) 'poems_count': poemsCount,
      if (isActive != null) 'is_active': isActive,
      if (isGuest != null) 'is_guest': isGuest,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith(
      {Value<String>? id,
      Value<String?>? username,
      Value<String>? name,
      Value<String>? email,
      Value<String>? avatar,
      Value<String?>? profileImage,
      Value<String>? userType,
      Value<String>? bio,
      Value<String>? country,
      Value<String>? poeticSchools,
      Value<String?>? awards,
      Value<int?>? joinedAt,
      Value<int>? followersCount,
      Value<int>? followingCount,
      Value<int>? poemsCount,
      Value<bool>? isActive,
      Value<bool>? isGuest,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? version,
      Value<String>? syncStatus,
      Value<bool>? isDeleted,
      Value<int?>? deletedAt,
      Value<int>? rowid}) {
    return UsersCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      profileImage: profileImage ?? this.profileImage,
      userType: userType ?? this.userType,
      bio: bio ?? this.bio,
      country: country ?? this.country,
      poeticSchools: poeticSchools ?? this.poeticSchools,
      awards: awards ?? this.awards,
      joinedAt: joinedAt ?? this.joinedAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      poemsCount: poemsCount ?? this.poemsCount,
      isActive: isActive ?? this.isActive,
      isGuest: isGuest ?? this.isGuest,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (profileImage.present) {
      map['profile_image'] = Variable<String>(profileImage.value);
    }
    if (userType.present) {
      map['user_type'] = Variable<String>(userType.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (poeticSchools.present) {
      map['poetic_schools'] = Variable<String>(poeticSchools.value);
    }
    if (awards.present) {
      map['awards'] = Variable<String>(awards.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<int>(joinedAt.value);
    }
    if (followersCount.present) {
      map['followers_count'] = Variable<int>(followersCount.value);
    }
    if (followingCount.present) {
      map['following_count'] = Variable<int>(followingCount.value);
    }
    if (poemsCount.present) {
      map['poems_count'] = Variable<int>(poemsCount.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isGuest.present) {
      map['is_guest'] = Variable<bool>(isGuest.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('avatar: $avatar, ')
          ..write('profileImage: $profileImage, ')
          ..write('userType: $userType, ')
          ..write('bio: $bio, ')
          ..write('country: $country, ')
          ..write('poeticSchools: $poeticSchools, ')
          ..write('awards: $awards, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('followersCount: $followersCount, ')
          ..write('followingCount: $followingCount, ')
          ..write('poemsCount: $poemsCount, ')
          ..write('isActive: $isActive, ')
          ..write('isGuest: $isGuest, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSessionsTable extends LocalSessions
    with TableInfo<$LocalSessionsTable, LocalSessionEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _userTypeMeta =
      const VerificationMeta('userType');
  @override
  late final GeneratedColumn<String> userType = GeneratedColumn<String>(
      'user_type', aliasedName, false,
      check: () => userType.isIn(['poet', 'reader']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('reader'));
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
      'avatar', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
      'bio', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryMeta =
      const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
      'country', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _authStateMeta =
      const VerificationMeta('authState');
  @override
  late final GeneratedColumn<String> authState = GeneratedColumn<String>(
      'auth_state', aliasedName, false,
      check: () => authState.isIn([
            'signed_in_cloud',
            'signed_in_local',
            'guest',
            'session_expired',
            'signed_out'
          ]),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('signed_out'));
  static const VerificationMeta _isGuestMeta =
      const VerificationMeta('isGuest');
  @override
  late final GeneratedColumn<bool> isGuest = GeneratedColumn<bool>(
      'is_guest', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_guest" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _lastServerCheckAtMeta =
      const VerificationMeta('lastServerCheckAt');
  @override
  late final GeneratedColumn<int> lastServerCheckAt = GeneratedColumn<int>(
      'last_server_check_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        userId,
        displayName,
        email,
        userType,
        avatar,
        bio,
        country,
        authState,
        isGuest,
        lastServerCheckAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<LocalSessionEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('user_type')) {
      context.handle(_userTypeMeta,
          userType.isAcceptableOrUnknown(data['user_type']!, _userTypeMeta));
    }
    if (data.containsKey('avatar')) {
      context.handle(_avatarMeta,
          avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta));
    }
    if (data.containsKey('bio')) {
      context.handle(
          _bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta,
          country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('auth_state')) {
      context.handle(_authStateMeta,
          authState.isAcceptableOrUnknown(data['auth_state']!, _authStateMeta));
    }
    if (data.containsKey('is_guest')) {
      context.handle(_isGuestMeta,
          isGuest.isAcceptableOrUnknown(data['is_guest']!, _isGuestMeta));
    }
    if (data.containsKey('last_server_check_at')) {
      context.handle(
          _lastServerCheckAtMeta,
          lastServerCheckAt.isAcceptableOrUnknown(
              data['last_server_check_at']!, _lastServerCheckAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  LocalSessionEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSessionEntity(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      userType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_type'])!,
      avatar: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar'])!,
      bio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio'])!,
      country: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      authState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}auth_state'])!,
      isGuest: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_guest'])!,
      lastServerCheckAt: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_server_check_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalSessionsTable createAlias(String alias) {
    return $LocalSessionsTable(attachedDatabase, alias);
  }
}

class LocalSessionEntity extends DataClass
    implements Insertable<LocalSessionEntity> {
  final String userId;
  final String displayName;
  final String email;
  final String userType;
  final String avatar;
  final String bio;
  final String country;

  /// signed_in_cloud | signed_in_local | guest | session_expired | signed_out
  final String authState;
  final bool isGuest;

  /// آخر تحقق فعلي من صلاحية الجلسة على الخادم (null = لم يتحقق بعد)
  final int? lastServerCheckAt;
  final int createdAt;
  final int updatedAt;
  const LocalSessionEntity(
      {required this.userId,
      required this.displayName,
      required this.email,
      required this.userType,
      required this.avatar,
      required this.bio,
      required this.country,
      required this.authState,
      required this.isGuest,
      this.lastServerCheckAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['display_name'] = Variable<String>(displayName);
    map['email'] = Variable<String>(email);
    map['user_type'] = Variable<String>(userType);
    map['avatar'] = Variable<String>(avatar);
    map['bio'] = Variable<String>(bio);
    map['country'] = Variable<String>(country);
    map['auth_state'] = Variable<String>(authState);
    map['is_guest'] = Variable<bool>(isGuest);
    if (!nullToAbsent || lastServerCheckAt != null) {
      map['last_server_check_at'] = Variable<int>(lastServerCheckAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalSessionsCompanion toCompanion(bool nullToAbsent) {
    return LocalSessionsCompanion(
      userId: Value(userId),
      displayName: Value(displayName),
      email: Value(email),
      userType: Value(userType),
      avatar: Value(avatar),
      bio: Value(bio),
      country: Value(country),
      authState: Value(authState),
      isGuest: Value(isGuest),
      lastServerCheckAt: lastServerCheckAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastServerCheckAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalSessionEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSessionEntity(
      userId: serializer.fromJson<String>(json['userId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      email: serializer.fromJson<String>(json['email']),
      userType: serializer.fromJson<String>(json['userType']),
      avatar: serializer.fromJson<String>(json['avatar']),
      bio: serializer.fromJson<String>(json['bio']),
      country: serializer.fromJson<String>(json['country']),
      authState: serializer.fromJson<String>(json['authState']),
      isGuest: serializer.fromJson<bool>(json['isGuest']),
      lastServerCheckAt: serializer.fromJson<int?>(json['lastServerCheckAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'displayName': serializer.toJson<String>(displayName),
      'email': serializer.toJson<String>(email),
      'userType': serializer.toJson<String>(userType),
      'avatar': serializer.toJson<String>(avatar),
      'bio': serializer.toJson<String>(bio),
      'country': serializer.toJson<String>(country),
      'authState': serializer.toJson<String>(authState),
      'isGuest': serializer.toJson<bool>(isGuest),
      'lastServerCheckAt': serializer.toJson<int?>(lastServerCheckAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalSessionEntity copyWith(
          {String? userId,
          String? displayName,
          String? email,
          String? userType,
          String? avatar,
          String? bio,
          String? country,
          String? authState,
          bool? isGuest,
          Value<int?> lastServerCheckAt = const Value.absent(),
          int? createdAt,
          int? updatedAt}) =>
      LocalSessionEntity(
        userId: userId ?? this.userId,
        displayName: displayName ?? this.displayName,
        email: email ?? this.email,
        userType: userType ?? this.userType,
        avatar: avatar ?? this.avatar,
        bio: bio ?? this.bio,
        country: country ?? this.country,
        authState: authState ?? this.authState,
        isGuest: isGuest ?? this.isGuest,
        lastServerCheckAt: lastServerCheckAt.present
            ? lastServerCheckAt.value
            : this.lastServerCheckAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalSessionEntity copyWithCompanion(LocalSessionsCompanion data) {
    return LocalSessionEntity(
      userId: data.userId.present ? data.userId.value : this.userId,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      email: data.email.present ? data.email.value : this.email,
      userType: data.userType.present ? data.userType.value : this.userType,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      bio: data.bio.present ? data.bio.value : this.bio,
      country: data.country.present ? data.country.value : this.country,
      authState: data.authState.present ? data.authState.value : this.authState,
      isGuest: data.isGuest.present ? data.isGuest.value : this.isGuest,
      lastServerCheckAt: data.lastServerCheckAt.present
          ? data.lastServerCheckAt.value
          : this.lastServerCheckAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSessionEntity(')
          ..write('userId: $userId, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('userType: $userType, ')
          ..write('avatar: $avatar, ')
          ..write('bio: $bio, ')
          ..write('country: $country, ')
          ..write('authState: $authState, ')
          ..write('isGuest: $isGuest, ')
          ..write('lastServerCheckAt: $lastServerCheckAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userId,
      displayName,
      email,
      userType,
      avatar,
      bio,
      country,
      authState,
      isGuest,
      lastServerCheckAt,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSessionEntity &&
          other.userId == this.userId &&
          other.displayName == this.displayName &&
          other.email == this.email &&
          other.userType == this.userType &&
          other.avatar == this.avatar &&
          other.bio == this.bio &&
          other.country == this.country &&
          other.authState == this.authState &&
          other.isGuest == this.isGuest &&
          other.lastServerCheckAt == this.lastServerCheckAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalSessionsCompanion extends UpdateCompanion<LocalSessionEntity> {
  final Value<String> userId;
  final Value<String> displayName;
  final Value<String> email;
  final Value<String> userType;
  final Value<String> avatar;
  final Value<String> bio;
  final Value<String> country;
  final Value<String> authState;
  final Value<bool> isGuest;
  final Value<int?> lastServerCheckAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalSessionsCompanion({
    this.userId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    this.userType = const Value.absent(),
    this.avatar = const Value.absent(),
    this.bio = const Value.absent(),
    this.country = const Value.absent(),
    this.authState = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.lastServerCheckAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSessionsCompanion.insert({
    required String userId,
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    this.userType = const Value.absent(),
    this.avatar = const Value.absent(),
    this.bio = const Value.absent(),
    this.country = const Value.absent(),
    this.authState = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.lastServerCheckAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LocalSessionEntity> custom({
    Expression<String>? userId,
    Expression<String>? displayName,
    Expression<String>? email,
    Expression<String>? userType,
    Expression<String>? avatar,
    Expression<String>? bio,
    Expression<String>? country,
    Expression<String>? authState,
    Expression<bool>? isGuest,
    Expression<int>? lastServerCheckAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (displayName != null) 'display_name': displayName,
      if (email != null) 'email': email,
      if (userType != null) 'user_type': userType,
      if (avatar != null) 'avatar': avatar,
      if (bio != null) 'bio': bio,
      if (country != null) 'country': country,
      if (authState != null) 'auth_state': authState,
      if (isGuest != null) 'is_guest': isGuest,
      if (lastServerCheckAt != null) 'last_server_check_at': lastServerCheckAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSessionsCompanion copyWith(
      {Value<String>? userId,
      Value<String>? displayName,
      Value<String>? email,
      Value<String>? userType,
      Value<String>? avatar,
      Value<String>? bio,
      Value<String>? country,
      Value<String>? authState,
      Value<bool>? isGuest,
      Value<int?>? lastServerCheckAt,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return LocalSessionsCompanion(
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      userType: userType ?? this.userType,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      country: country ?? this.country,
      authState: authState ?? this.authState,
      isGuest: isGuest ?? this.isGuest,
      lastServerCheckAt: lastServerCheckAt ?? this.lastServerCheckAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (userType.present) {
      map['user_type'] = Variable<String>(userType.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (authState.present) {
      map['auth_state'] = Variable<String>(authState.value);
    }
    if (isGuest.present) {
      map['is_guest'] = Variable<bool>(isGuest.value);
    }
    if (lastServerCheckAt.present) {
      map['last_server_check_at'] = Variable<int>(lastServerCheckAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSessionsCompanion(')
          ..write('userId: $userId, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('userType: $userType, ')
          ..write('avatar: $avatar, ')
          ..write('bio: $bio, ')
          ..write('country: $country, ')
          ..write('authState: $authState, ')
          ..write('isGuest: $isGuest, ')
          ..write('lastServerCheckAt: $lastServerCheckAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSettingEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns =>
      [userId, key, value, updatedAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(Insertable<UserSettingEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, key};
  @override
  UserSettingEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingEntity(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSettingEntity extends DataClass
    implements Insertable<UserSettingEntity> {
  final String userId;

  /// مفتاح الإعداد (theme, notifications_enabled, font_size, ...)
  final String key;

  /// القيمة كنص (JSON عند الحاجة)
  final String value;
  final int updatedAt;
  final String syncStatus;
  const UserSettingEntity(
      {required this.userId,
      required this.key,
      required this.value,
      required this.updatedAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<int>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      userId: Value(userId),
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory UserSettingEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingEntity(
      userId: serializer.fromJson<String>(json['userId']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  UserSettingEntity copyWith(
          {String? userId,
          String? key,
          String? value,
          int? updatedAt,
          String? syncStatus}) =>
      UserSettingEntity(
        userId: userId ?? this.userId,
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  UserSettingEntity copyWithCompanion(UserSettingsCompanion data) {
    return UserSettingEntity(
      userId: data.userId.present ? data.userId.value : this.userId,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingEntity(')
          ..write('userId: $userId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, key, value, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingEntity &&
          other.userId == this.userId &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class UserSettingsCompanion extends UpdateCompanion<UserSettingEntity> {
  final Value<String> userId;
  final Value<String> key;
  final Value<String> value;
  final Value<int> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const UserSettingsCompanion({
    this.userId = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    required String userId,
    required String key,
    required String value,
    required int updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        key = Value(key),
        value = Value(value),
        updatedAt = Value(updatedAt);
  static Insertable<UserSettingEntity> custom({
    Expression<String>? userId,
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserSettingsCompanion copyWith(
      {Value<String>? userId,
      Value<String>? key,
      Value<String>? value,
      Value<int>? updatedAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return UserSettingsCompanion(
      userId: userId ?? this.userId,
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('userId: $userId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PoemsTable extends Poems with TableInfo<$PoemsTable, PoemEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PoemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poetIdMeta = const VerificationMeta('poetId');
  @override
  late final GeneratedColumn<String> poetId = GeneratedColumn<String>(
      'poet_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poetNameMeta =
      const VerificationMeta('poetName');
  @override
  late final GeneratedColumn<String> poetName = GeneratedColumn<String>(
      'poet_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _poetImageMeta =
      const VerificationMeta('poetImage');
  @override
  late final GeneratedColumn<String> poetImage = GeneratedColumn<String>(
      'poet_image', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poemTypeMeta =
      const VerificationMeta('poemType');
  @override
  late final GeneratedColumn<String> poemType = GeneratedColumn<String>(
      'poem_type', aliasedName, false,
      check: () => poemType.isIn(['free', 'classical', 'prose']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('free'));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _visibilityMeta =
      const VerificationMeta('visibility');
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
      'visibility', aliasedName, false,
      check: () => visibility.isIn(['public', 'private', 'followers']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('public'));
  static const VerificationMeta _mediaTypeMeta =
      const VerificationMeta('mediaType');
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
      'media_type', aliasedName, false,
      check: () => mediaType.isIn(['none', 'audio', 'video']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _audioUrlMeta =
      const VerificationMeta('audioUrl');
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
      'audio_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backgroundMusicMeta =
      const VerificationMeta('backgroundMusic');
  @override
  late final GeneratedColumn<String> backgroundMusic = GeneratedColumn<String>(
      'background_music', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _videoUrlMeta =
      const VerificationMeta('videoUrl');
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
      'video_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _likesCountMeta =
      const VerificationMeta('likesCount');
  @override
  late final GeneratedColumn<int> likesCount = GeneratedColumn<int>(
      'likes_count', aliasedName, false,
      check: () =>
          ComparableExpr(likesCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _commentsCountMeta =
      const VerificationMeta('commentsCount');
  @override
  late final GeneratedColumn<int> commentsCount = GeneratedColumn<int>(
      'comments_count', aliasedName, false,
      check: () =>
          ComparableExpr(commentsCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sharesCountMeta =
      const VerificationMeta('sharesCount');
  @override
  late final GeneratedColumn<int> sharesCount = GeneratedColumn<int>(
      'shares_count', aliasedName, false,
      check: () =>
          ComparableExpr(sharesCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _viewsCountMeta =
      const VerificationMeta('viewsCount');
  @override
  late final GeneratedColumn<int> viewsCount = GeneratedColumn<int>(
      'views_count', aliasedName, false,
      check: () =>
          ComparableExpr(viewsCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        poetId,
        poetName,
        poetImage,
        title,
        content,
        poemType,
        description,
        visibility,
        mediaType,
        audioUrl,
        backgroundMusic,
        videoUrl,
        tags,
        likesCount,
        commentsCount,
        sharesCount,
        viewsCount,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        version,
        syncStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poems';
  @override
  VerificationContext validateIntegrity(Insertable<PoemEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('poet_id')) {
      context.handle(_poetIdMeta,
          poetId.isAcceptableOrUnknown(data['poet_id']!, _poetIdMeta));
    } else if (isInserting) {
      context.missing(_poetIdMeta);
    }
    if (data.containsKey('poet_name')) {
      context.handle(_poetNameMeta,
          poetName.isAcceptableOrUnknown(data['poet_name']!, _poetNameMeta));
    }
    if (data.containsKey('poet_image')) {
      context.handle(_poetImageMeta,
          poetImage.isAcceptableOrUnknown(data['poet_image']!, _poetImageMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('poem_type')) {
      context.handle(_poemTypeMeta,
          poemType.isAcceptableOrUnknown(data['poem_type']!, _poemTypeMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('visibility')) {
      context.handle(
          _visibilityMeta,
          visibility.isAcceptableOrUnknown(
              data['visibility']!, _visibilityMeta));
    }
    if (data.containsKey('media_type')) {
      context.handle(_mediaTypeMeta,
          mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta));
    }
    if (data.containsKey('audio_url')) {
      context.handle(_audioUrlMeta,
          audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta));
    }
    if (data.containsKey('background_music')) {
      context.handle(
          _backgroundMusicMeta,
          backgroundMusic.isAcceptableOrUnknown(
              data['background_music']!, _backgroundMusicMeta));
    }
    if (data.containsKey('video_url')) {
      context.handle(_videoUrlMeta,
          videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('likes_count')) {
      context.handle(
          _likesCountMeta,
          likesCount.isAcceptableOrUnknown(
              data['likes_count']!, _likesCountMeta));
    }
    if (data.containsKey('comments_count')) {
      context.handle(
          _commentsCountMeta,
          commentsCount.isAcceptableOrUnknown(
              data['comments_count']!, _commentsCountMeta));
    }
    if (data.containsKey('shares_count')) {
      context.handle(
          _sharesCountMeta,
          sharesCount.isAcceptableOrUnknown(
              data['shares_count']!, _sharesCountMeta));
    }
    if (data.containsKey('views_count')) {
      context.handle(
          _viewsCountMeta,
          viewsCount.isAcceptableOrUnknown(
              data['views_count']!, _viewsCountMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PoemEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoemEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      poetId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poet_id'])!,
      poetName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poet_name'])!,
      poetImage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poet_image']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      poemType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_type'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      visibility: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}visibility'])!,
      mediaType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}media_type'])!,
      audioUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}audio_url']),
      backgroundMusic: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}background_music']),
      videoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}video_url']),
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      likesCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}likes_count'])!,
      commentsCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}comments_count'])!,
      sharesCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}shares_count'])!,
      viewsCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}views_count'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $PoemsTable createAlias(String alias) {
    return $PoemsTable(attachedDatabase, alias);
  }
}

class PoemEntity extends DataClass implements Insertable<PoemEntity> {
  /// UUID مشترك مع PostgreSQL
  final String id;

  /// معرّف الشاعر (قد يكون مستخدمًا غير موجود محليًا — انظر ملاحظة الأعلى)
  final String poetId;

  /// اسم الشاعر denormalized (كما في PoemModel)
  final String poetName;
  final String? poetImage;
  final String title;
  final String content;

  /// free | classical | prose (يطابق PoemType.name)
  final String poemType;

  /// وصف إضافي (حقل جديد من المواصفة — لا يوجد في الموديل الحالي)
  final String? description;

  /// public | private | followers
  final String visibility;

  /// none | audio | video — الوسائط الرئيسية المعلنة
  final String mediaType;
  final String? audioUrl;
  final String? backgroundMusic;
  final String? videoUrl;

  /// JSON array من الوسوم
  final String tags;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final int viewsCount;
  final bool isDeleted;
  final int? deletedAt;
  final int createdAt;
  final int updatedAt;

  /// إصدار التعاملات المتفائلة — أساس معالجة تعارضات المحتوى
  final int version;
  final String syncStatus;
  const PoemEntity(
      {required this.id,
      required this.poetId,
      required this.poetName,
      this.poetImage,
      required this.title,
      required this.content,
      required this.poemType,
      this.description,
      required this.visibility,
      required this.mediaType,
      this.audioUrl,
      this.backgroundMusic,
      this.videoUrl,
      required this.tags,
      required this.likesCount,
      required this.commentsCount,
      required this.sharesCount,
      required this.viewsCount,
      required this.isDeleted,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt,
      required this.version,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['poet_id'] = Variable<String>(poetId);
    map['poet_name'] = Variable<String>(poetName);
    if (!nullToAbsent || poetImage != null) {
      map['poet_image'] = Variable<String>(poetImage);
    }
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['poem_type'] = Variable<String>(poemType);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['visibility'] = Variable<String>(visibility);
    map['media_type'] = Variable<String>(mediaType);
    if (!nullToAbsent || audioUrl != null) {
      map['audio_url'] = Variable<String>(audioUrl);
    }
    if (!nullToAbsent || backgroundMusic != null) {
      map['background_music'] = Variable<String>(backgroundMusic);
    }
    if (!nullToAbsent || videoUrl != null) {
      map['video_url'] = Variable<String>(videoUrl);
    }
    map['tags'] = Variable<String>(tags);
    map['likes_count'] = Variable<int>(likesCount);
    map['comments_count'] = Variable<int>(commentsCount);
    map['shares_count'] = Variable<int>(sharesCount);
    map['views_count'] = Variable<int>(viewsCount);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PoemsCompanion toCompanion(bool nullToAbsent) {
    return PoemsCompanion(
      id: Value(id),
      poetId: Value(poetId),
      poetName: Value(poetName),
      poetImage: poetImage == null && nullToAbsent
          ? const Value.absent()
          : Value(poetImage),
      title: Value(title),
      content: Value(content),
      poemType: Value(poemType),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      visibility: Value(visibility),
      mediaType: Value(mediaType),
      audioUrl: audioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUrl),
      backgroundMusic: backgroundMusic == null && nullToAbsent
          ? const Value.absent()
          : Value(backgroundMusic),
      videoUrl: videoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(videoUrl),
      tags: Value(tags),
      likesCount: Value(likesCount),
      commentsCount: Value(commentsCount),
      sharesCount: Value(sharesCount),
      viewsCount: Value(viewsCount),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      syncStatus: Value(syncStatus),
    );
  }

  factory PoemEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoemEntity(
      id: serializer.fromJson<String>(json['id']),
      poetId: serializer.fromJson<String>(json['poetId']),
      poetName: serializer.fromJson<String>(json['poetName']),
      poetImage: serializer.fromJson<String?>(json['poetImage']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      poemType: serializer.fromJson<String>(json['poemType']),
      description: serializer.fromJson<String?>(json['description']),
      visibility: serializer.fromJson<String>(json['visibility']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      audioUrl: serializer.fromJson<String?>(json['audioUrl']),
      backgroundMusic: serializer.fromJson<String?>(json['backgroundMusic']),
      videoUrl: serializer.fromJson<String?>(json['videoUrl']),
      tags: serializer.fromJson<String>(json['tags']),
      likesCount: serializer.fromJson<int>(json['likesCount']),
      commentsCount: serializer.fromJson<int>(json['commentsCount']),
      sharesCount: serializer.fromJson<int>(json['sharesCount']),
      viewsCount: serializer.fromJson<int>(json['viewsCount']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'poetId': serializer.toJson<String>(poetId),
      'poetName': serializer.toJson<String>(poetName),
      'poetImage': serializer.toJson<String?>(poetImage),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'poemType': serializer.toJson<String>(poemType),
      'description': serializer.toJson<String?>(description),
      'visibility': serializer.toJson<String>(visibility),
      'mediaType': serializer.toJson<String>(mediaType),
      'audioUrl': serializer.toJson<String?>(audioUrl),
      'backgroundMusic': serializer.toJson<String?>(backgroundMusic),
      'videoUrl': serializer.toJson<String?>(videoUrl),
      'tags': serializer.toJson<String>(tags),
      'likesCount': serializer.toJson<int>(likesCount),
      'commentsCount': serializer.toJson<int>(commentsCount),
      'sharesCount': serializer.toJson<int>(sharesCount),
      'viewsCount': serializer.toJson<int>(viewsCount),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  PoemEntity copyWith(
          {String? id,
          String? poetId,
          String? poetName,
          Value<String?> poetImage = const Value.absent(),
          String? title,
          String? content,
          String? poemType,
          Value<String?> description = const Value.absent(),
          String? visibility,
          String? mediaType,
          Value<String?> audioUrl = const Value.absent(),
          Value<String?> backgroundMusic = const Value.absent(),
          Value<String?> videoUrl = const Value.absent(),
          String? tags,
          int? likesCount,
          int? commentsCount,
          int? sharesCount,
          int? viewsCount,
          bool? isDeleted,
          Value<int?> deletedAt = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          int? version,
          String? syncStatus}) =>
      PoemEntity(
        id: id ?? this.id,
        poetId: poetId ?? this.poetId,
        poetName: poetName ?? this.poetName,
        poetImage: poetImage.present ? poetImage.value : this.poetImage,
        title: title ?? this.title,
        content: content ?? this.content,
        poemType: poemType ?? this.poemType,
        description: description.present ? description.value : this.description,
        visibility: visibility ?? this.visibility,
        mediaType: mediaType ?? this.mediaType,
        audioUrl: audioUrl.present ? audioUrl.value : this.audioUrl,
        backgroundMusic: backgroundMusic.present
            ? backgroundMusic.value
            : this.backgroundMusic,
        videoUrl: videoUrl.present ? videoUrl.value : this.videoUrl,
        tags: tags ?? this.tags,
        likesCount: likesCount ?? this.likesCount,
        commentsCount: commentsCount ?? this.commentsCount,
        sharesCount: sharesCount ?? this.sharesCount,
        viewsCount: viewsCount ?? this.viewsCount,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  PoemEntity copyWithCompanion(PoemsCompanion data) {
    return PoemEntity(
      id: data.id.present ? data.id.value : this.id,
      poetId: data.poetId.present ? data.poetId.value : this.poetId,
      poetName: data.poetName.present ? data.poetName.value : this.poetName,
      poetImage: data.poetImage.present ? data.poetImage.value : this.poetImage,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      poemType: data.poemType.present ? data.poemType.value : this.poemType,
      description:
          data.description.present ? data.description.value : this.description,
      visibility:
          data.visibility.present ? data.visibility.value : this.visibility,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
      backgroundMusic: data.backgroundMusic.present
          ? data.backgroundMusic.value
          : this.backgroundMusic,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      tags: data.tags.present ? data.tags.value : this.tags,
      likesCount:
          data.likesCount.present ? data.likesCount.value : this.likesCount,
      commentsCount: data.commentsCount.present
          ? data.commentsCount.value
          : this.commentsCount,
      sharesCount:
          data.sharesCount.present ? data.sharesCount.value : this.sharesCount,
      viewsCount:
          data.viewsCount.present ? data.viewsCount.value : this.viewsCount,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoemEntity(')
          ..write('id: $id, ')
          ..write('poetId: $poetId, ')
          ..write('poetName: $poetName, ')
          ..write('poetImage: $poetImage, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('poemType: $poemType, ')
          ..write('description: $description, ')
          ..write('visibility: $visibility, ')
          ..write('mediaType: $mediaType, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('backgroundMusic: $backgroundMusic, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('tags: $tags, ')
          ..write('likesCount: $likesCount, ')
          ..write('commentsCount: $commentsCount, ')
          ..write('sharesCount: $sharesCount, ')
          ..write('viewsCount: $viewsCount, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        poetId,
        poetName,
        poetImage,
        title,
        content,
        poemType,
        description,
        visibility,
        mediaType,
        audioUrl,
        backgroundMusic,
        videoUrl,
        tags,
        likesCount,
        commentsCount,
        sharesCount,
        viewsCount,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        version,
        syncStatus
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoemEntity &&
          other.id == this.id &&
          other.poetId == this.poetId &&
          other.poetName == this.poetName &&
          other.poetImage == this.poetImage &&
          other.title == this.title &&
          other.content == this.content &&
          other.poemType == this.poemType &&
          other.description == this.description &&
          other.visibility == this.visibility &&
          other.mediaType == this.mediaType &&
          other.audioUrl == this.audioUrl &&
          other.backgroundMusic == this.backgroundMusic &&
          other.videoUrl == this.videoUrl &&
          other.tags == this.tags &&
          other.likesCount == this.likesCount &&
          other.commentsCount == this.commentsCount &&
          other.sharesCount == this.sharesCount &&
          other.viewsCount == this.viewsCount &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus);
}

class PoemsCompanion extends UpdateCompanion<PoemEntity> {
  final Value<String> id;
  final Value<String> poetId;
  final Value<String> poetName;
  final Value<String?> poetImage;
  final Value<String> title;
  final Value<String> content;
  final Value<String> poemType;
  final Value<String?> description;
  final Value<String> visibility;
  final Value<String> mediaType;
  final Value<String?> audioUrl;
  final Value<String?> backgroundMusic;
  final Value<String?> videoUrl;
  final Value<String> tags;
  final Value<int> likesCount;
  final Value<int> commentsCount;
  final Value<int> sharesCount;
  final Value<int> viewsCount;
  final Value<bool> isDeleted;
  final Value<int?> deletedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PoemsCompanion({
    this.id = const Value.absent(),
    this.poetId = const Value.absent(),
    this.poetName = const Value.absent(),
    this.poetImage = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.poemType = const Value.absent(),
    this.description = const Value.absent(),
    this.visibility = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.backgroundMusic = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.tags = const Value.absent(),
    this.likesCount = const Value.absent(),
    this.commentsCount = const Value.absent(),
    this.sharesCount = const Value.absent(),
    this.viewsCount = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoemsCompanion.insert({
    required String id,
    required String poetId,
    this.poetName = const Value.absent(),
    this.poetImage = const Value.absent(),
    required String title,
    required String content,
    this.poemType = const Value.absent(),
    this.description = const Value.absent(),
    this.visibility = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.backgroundMusic = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.tags = const Value.absent(),
    this.likesCount = const Value.absent(),
    this.commentsCount = const Value.absent(),
    this.sharesCount = const Value.absent(),
    this.viewsCount = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        poetId = Value(poetId),
        title = Value(title),
        content = Value(content),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PoemEntity> custom({
    Expression<String>? id,
    Expression<String>? poetId,
    Expression<String>? poetName,
    Expression<String>? poetImage,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? poemType,
    Expression<String>? description,
    Expression<String>? visibility,
    Expression<String>? mediaType,
    Expression<String>? audioUrl,
    Expression<String>? backgroundMusic,
    Expression<String>? videoUrl,
    Expression<String>? tags,
    Expression<int>? likesCount,
    Expression<int>? commentsCount,
    Expression<int>? sharesCount,
    Expression<int>? viewsCount,
    Expression<bool>? isDeleted,
    Expression<int>? deletedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (poetId != null) 'poet_id': poetId,
      if (poetName != null) 'poet_name': poetName,
      if (poetImage != null) 'poet_image': poetImage,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (poemType != null) 'poem_type': poemType,
      if (description != null) 'description': description,
      if (visibility != null) 'visibility': visibility,
      if (mediaType != null) 'media_type': mediaType,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (backgroundMusic != null) 'background_music': backgroundMusic,
      if (videoUrl != null) 'video_url': videoUrl,
      if (tags != null) 'tags': tags,
      if (likesCount != null) 'likes_count': likesCount,
      if (commentsCount != null) 'comments_count': commentsCount,
      if (sharesCount != null) 'shares_count': sharesCount,
      if (viewsCount != null) 'views_count': viewsCount,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? poetId,
      Value<String>? poetName,
      Value<String?>? poetImage,
      Value<String>? title,
      Value<String>? content,
      Value<String>? poemType,
      Value<String?>? description,
      Value<String>? visibility,
      Value<String>? mediaType,
      Value<String?>? audioUrl,
      Value<String?>? backgroundMusic,
      Value<String?>? videoUrl,
      Value<String>? tags,
      Value<int>? likesCount,
      Value<int>? commentsCount,
      Value<int>? sharesCount,
      Value<int>? viewsCount,
      Value<bool>? isDeleted,
      Value<int?>? deletedAt,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? version,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return PoemsCompanion(
      id: id ?? this.id,
      poetId: poetId ?? this.poetId,
      poetName: poetName ?? this.poetName,
      poetImage: poetImage ?? this.poetImage,
      title: title ?? this.title,
      content: content ?? this.content,
      poemType: poemType ?? this.poemType,
      description: description ?? this.description,
      visibility: visibility ?? this.visibility,
      mediaType: mediaType ?? this.mediaType,
      audioUrl: audioUrl ?? this.audioUrl,
      backgroundMusic: backgroundMusic ?? this.backgroundMusic,
      videoUrl: videoUrl ?? this.videoUrl,
      tags: tags ?? this.tags,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (poetId.present) {
      map['poet_id'] = Variable<String>(poetId.value);
    }
    if (poetName.present) {
      map['poet_name'] = Variable<String>(poetName.value);
    }
    if (poetImage.present) {
      map['poet_image'] = Variable<String>(poetImage.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (poemType.present) {
      map['poem_type'] = Variable<String>(poemType.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (backgroundMusic.present) {
      map['background_music'] = Variable<String>(backgroundMusic.value);
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (likesCount.present) {
      map['likes_count'] = Variable<int>(likesCount.value);
    }
    if (commentsCount.present) {
      map['comments_count'] = Variable<int>(commentsCount.value);
    }
    if (sharesCount.present) {
      map['shares_count'] = Variable<int>(sharesCount.value);
    }
    if (viewsCount.present) {
      map['views_count'] = Variable<int>(viewsCount.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoemsCompanion(')
          ..write('id: $id, ')
          ..write('poetId: $poetId, ')
          ..write('poetName: $poetName, ')
          ..write('poetImage: $poetImage, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('poemType: $poemType, ')
          ..write('description: $description, ')
          ..write('visibility: $visibility, ')
          ..write('mediaType: $mediaType, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('backgroundMusic: $backgroundMusic, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('tags: $tags, ')
          ..write('likesCount: $likesCount, ')
          ..write('commentsCount: $commentsCount, ')
          ..write('sharesCount: $sharesCount, ')
          ..write('viewsCount: $viewsCount, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PoemMediaTable extends PoemMedia
    with TableInfo<$PoemMediaTable, PoemMediaEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PoemMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poemIdMeta = const VerificationMeta('poemId');
  @override
  late final GeneratedColumn<String> poemId = GeneratedColumn<String>(
      'poem_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES poems (id) ON DELETE CASCADE'));
  static const VerificationMeta _localPathMeta =
      const VerificationMeta('localPath');
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
      'local_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _remoteUrlMeta =
      const VerificationMeta('remoteUrl');
  @override
  late final GeneratedColumn<String> remoteUrl = GeneratedColumn<String>(
      'remote_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _mediaTypeMeta =
      const VerificationMeta('mediaType');
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
      'media_type', aliasedName, false,
      check: () =>
          mediaType.isIn(['image', 'audio', 'music', 'video', 'thumbnail']),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _fileSizeMeta =
      const VerificationMeta('fileSize');
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
      'file_size', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _durationMeta =
      const VerificationMeta('duration');
  @override
  late final GeneratedColumn<int> duration = GeneratedColumn<int>(
      'duration', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _thumbnailPathMeta =
      const VerificationMeta('thumbnailPath');
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
      'thumbnail_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contentHashMeta =
      const VerificationMeta('contentHash');
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
      'content_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _uploadStatusMeta =
      const VerificationMeta('uploadStatus');
  @override
  late final GeneratedColumn<String> uploadStatus = GeneratedColumn<String>(
      'upload_status', aliasedName, false,
      check: () =>
          uploadStatus.isIn(['pending', 'uploading', 'uploaded', 'failed']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        poemId,
        localPath,
        remoteUrl,
        mediaType,
        fileSize,
        duration,
        thumbnailPath,
        contentHash,
        uploadStatus,
        retryCount,
        createdAt,
        updatedAt,
        syncStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poem_media';
  @override
  VerificationContext validateIntegrity(Insertable<PoemMediaEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('poem_id')) {
      context.handle(_poemIdMeta,
          poemId.isAcceptableOrUnknown(data['poem_id']!, _poemIdMeta));
    } else if (isInserting) {
      context.missing(_poemIdMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(_localPathMeta,
          localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta));
    }
    if (data.containsKey('remote_url')) {
      context.handle(_remoteUrlMeta,
          remoteUrl.isAcceptableOrUnknown(data['remote_url']!, _remoteUrlMeta));
    }
    if (data.containsKey('media_type')) {
      context.handle(_mediaTypeMeta,
          mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta));
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(_fileSizeMeta,
          fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta));
    }
    if (data.containsKey('duration')) {
      context.handle(_durationMeta,
          duration.isAcceptableOrUnknown(data['duration']!, _durationMeta));
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
          _thumbnailPathMeta,
          thumbnailPath.isAcceptableOrUnknown(
              data['thumbnail_path']!, _thumbnailPathMeta));
    }
    if (data.containsKey('content_hash')) {
      context.handle(
          _contentHashMeta,
          contentHash.isAcceptableOrUnknown(
              data['content_hash']!, _contentHashMeta));
    }
    if (data.containsKey('upload_status')) {
      context.handle(
          _uploadStatusMeta,
          uploadStatus.isAcceptableOrUnknown(
              data['upload_status']!, _uploadStatusMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PoemMediaEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoemMediaEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      poemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_id'])!,
      localPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_path']),
      remoteUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_url']),
      mediaType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}media_type'])!,
      fileSize: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}file_size']),
      duration: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration']),
      thumbnailPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}thumbnail_path']),
      contentHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content_hash']),
      uploadStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upload_status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $PoemMediaTable createAlias(String alias) {
    return $PoemMediaTable(attachedDatabase, alias);
  }
}

class PoemMediaEntity extends DataClass implements Insertable<PoemMediaEntity> {
  final String id;
  final String poemId;

  /// مسار الملف داخل مجلد التطبيق (null قبل اختيار الملف)
  final String? localPath;

  /// الرابط السحابي بعد الرفع (Supabase Storage لاحقًا)
  final String? remoteUrl;

  /// image | audio | music | video | thumbnail
  final String mediaType;
  final int? fileSize;

  /// مدة الملف بالمللي ثانية (صوت/فيديو)
  final int? duration;
  final String? thumbnailPath;

  /// بصمة SHA-256 لمنع رفع نفس الملف مرتين
  final String? contentHash;

  /// pending | uploading | uploaded | failed
  final String uploadStatus;

  /// محاولات الرفع الفاشلة (نفاد المحاولات → failed)
  final int retryCount;
  final int createdAt;
  final int updatedAt;
  final String syncStatus;
  const PoemMediaEntity(
      {required this.id,
      required this.poemId,
      this.localPath,
      this.remoteUrl,
      required this.mediaType,
      this.fileSize,
      this.duration,
      this.thumbnailPath,
      this.contentHash,
      required this.uploadStatus,
      required this.retryCount,
      required this.createdAt,
      required this.updatedAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['poem_id'] = Variable<String>(poemId);
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    if (!nullToAbsent || remoteUrl != null) {
      map['remote_url'] = Variable<String>(remoteUrl);
    }
    map['media_type'] = Variable<String>(mediaType);
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<int>(duration);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    map['upload_status'] = Variable<String>(uploadStatus);
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PoemMediaCompanion toCompanion(bool nullToAbsent) {
    return PoemMediaCompanion(
      id: Value(id),
      poemId: Value(poemId),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      remoteUrl: remoteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteUrl),
      mediaType: Value(mediaType),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
      uploadStatus: Value(uploadStatus),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory PoemMediaEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoemMediaEntity(
      id: serializer.fromJson<String>(json['id']),
      poemId: serializer.fromJson<String>(json['poemId']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      remoteUrl: serializer.fromJson<String?>(json['remoteUrl']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      fileSize: serializer.fromJson<int?>(json['fileSize']),
      duration: serializer.fromJson<int?>(json['duration']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      uploadStatus: serializer.fromJson<String>(json['uploadStatus']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'poemId': serializer.toJson<String>(poemId),
      'localPath': serializer.toJson<String?>(localPath),
      'remoteUrl': serializer.toJson<String?>(remoteUrl),
      'mediaType': serializer.toJson<String>(mediaType),
      'fileSize': serializer.toJson<int?>(fileSize),
      'duration': serializer.toJson<int?>(duration),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'contentHash': serializer.toJson<String?>(contentHash),
      'uploadStatus': serializer.toJson<String>(uploadStatus),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  PoemMediaEntity copyWith(
          {String? id,
          String? poemId,
          Value<String?> localPath = const Value.absent(),
          Value<String?> remoteUrl = const Value.absent(),
          String? mediaType,
          Value<int?> fileSize = const Value.absent(),
          Value<int?> duration = const Value.absent(),
          Value<String?> thumbnailPath = const Value.absent(),
          Value<String?> contentHash = const Value.absent(),
          String? uploadStatus,
          int? retryCount,
          int? createdAt,
          int? updatedAt,
          String? syncStatus}) =>
      PoemMediaEntity(
        id: id ?? this.id,
        poemId: poemId ?? this.poemId,
        localPath: localPath.present ? localPath.value : this.localPath,
        remoteUrl: remoteUrl.present ? remoteUrl.value : this.remoteUrl,
        mediaType: mediaType ?? this.mediaType,
        fileSize: fileSize.present ? fileSize.value : this.fileSize,
        duration: duration.present ? duration.value : this.duration,
        thumbnailPath:
            thumbnailPath.present ? thumbnailPath.value : this.thumbnailPath,
        contentHash: contentHash.present ? contentHash.value : this.contentHash,
        uploadStatus: uploadStatus ?? this.uploadStatus,
        retryCount: retryCount ?? this.retryCount,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  PoemMediaEntity copyWithCompanion(PoemMediaCompanion data) {
    return PoemMediaEntity(
      id: data.id.present ? data.id.value : this.id,
      poemId: data.poemId.present ? data.poemId.value : this.poemId,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      remoteUrl: data.remoteUrl.present ? data.remoteUrl.value : this.remoteUrl,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      duration: data.duration.present ? data.duration.value : this.duration,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      contentHash:
          data.contentHash.present ? data.contentHash.value : this.contentHash,
      uploadStatus: data.uploadStatus.present
          ? data.uploadStatus.value
          : this.uploadStatus,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoemMediaEntity(')
          ..write('id: $id, ')
          ..write('poemId: $poemId, ')
          ..write('localPath: $localPath, ')
          ..write('remoteUrl: $remoteUrl, ')
          ..write('mediaType: $mediaType, ')
          ..write('fileSize: $fileSize, ')
          ..write('duration: $duration, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('contentHash: $contentHash, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      poemId,
      localPath,
      remoteUrl,
      mediaType,
      fileSize,
      duration,
      thumbnailPath,
      contentHash,
      uploadStatus,
      retryCount,
      createdAt,
      updatedAt,
      syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoemMediaEntity &&
          other.id == this.id &&
          other.poemId == this.poemId &&
          other.localPath == this.localPath &&
          other.remoteUrl == this.remoteUrl &&
          other.mediaType == this.mediaType &&
          other.fileSize == this.fileSize &&
          other.duration == this.duration &&
          other.thumbnailPath == this.thumbnailPath &&
          other.contentHash == this.contentHash &&
          other.uploadStatus == this.uploadStatus &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class PoemMediaCompanion extends UpdateCompanion<PoemMediaEntity> {
  final Value<String> id;
  final Value<String> poemId;
  final Value<String?> localPath;
  final Value<String?> remoteUrl;
  final Value<String> mediaType;
  final Value<int?> fileSize;
  final Value<int?> duration;
  final Value<String?> thumbnailPath;
  final Value<String?> contentHash;
  final Value<String> uploadStatus;
  final Value<int> retryCount;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PoemMediaCompanion({
    this.id = const Value.absent(),
    this.poemId = const Value.absent(),
    this.localPath = const Value.absent(),
    this.remoteUrl = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.duration = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoemMediaCompanion.insert({
    required String id,
    required String poemId,
    this.localPath = const Value.absent(),
    this.remoteUrl = const Value.absent(),
    required String mediaType,
    this.fileSize = const Value.absent(),
    this.duration = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        poemId = Value(poemId),
        mediaType = Value(mediaType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PoemMediaEntity> custom({
    Expression<String>? id,
    Expression<String>? poemId,
    Expression<String>? localPath,
    Expression<String>? remoteUrl,
    Expression<String>? mediaType,
    Expression<int>? fileSize,
    Expression<int>? duration,
    Expression<String>? thumbnailPath,
    Expression<String>? contentHash,
    Expression<String>? uploadStatus,
    Expression<int>? retryCount,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (poemId != null) 'poem_id': poemId,
      if (localPath != null) 'local_path': localPath,
      if (remoteUrl != null) 'remote_url': remoteUrl,
      if (mediaType != null) 'media_type': mediaType,
      if (fileSize != null) 'file_size': fileSize,
      if (duration != null) 'duration': duration,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (contentHash != null) 'content_hash': contentHash,
      if (uploadStatus != null) 'upload_status': uploadStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoemMediaCompanion copyWith(
      {Value<String>? id,
      Value<String>? poemId,
      Value<String?>? localPath,
      Value<String?>? remoteUrl,
      Value<String>? mediaType,
      Value<int?>? fileSize,
      Value<int?>? duration,
      Value<String?>? thumbnailPath,
      Value<String?>? contentHash,
      Value<String>? uploadStatus,
      Value<int>? retryCount,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return PoemMediaCompanion(
      id: id ?? this.id,
      poemId: poemId ?? this.poemId,
      localPath: localPath ?? this.localPath,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      mediaType: mediaType ?? this.mediaType,
      fileSize: fileSize ?? this.fileSize,
      duration: duration ?? this.duration,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      contentHash: contentHash ?? this.contentHash,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (poemId.present) {
      map['poem_id'] = Variable<String>(poemId.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (remoteUrl.present) {
      map['remote_url'] = Variable<String>(remoteUrl.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (duration.present) {
      map['duration'] = Variable<int>(duration.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (uploadStatus.present) {
      map['upload_status'] = Variable<String>(uploadStatus.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoemMediaCompanion(')
          ..write('id: $id, ')
          ..write('poemId: $poemId, ')
          ..write('localPath: $localPath, ')
          ..write('remoteUrl: $remoteUrl, ')
          ..write('mediaType: $mediaType, ')
          ..write('fileSize: $fileSize, ')
          ..write('duration: $duration, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('contentHash: $contentHash, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommentsTable extends Comments
    with TableInfo<$CommentsTable, CommentEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poemIdMeta = const VerificationMeta('poemId');
  @override
  late final GeneratedColumn<String> poemId = GeneratedColumn<String>(
      'poem_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES poems (id) ON DELETE CASCADE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userNameMeta =
      const VerificationMeta('userName');
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
      'user_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _userImageMeta =
      const VerificationMeta('userImage');
  @override
  late final GeneratedColumn<String> userImage = GeneratedColumn<String>(
      'user_image', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _parentCommentIdMeta =
      const VerificationMeta('parentCommentId');
  @override
  late final GeneratedColumn<String> parentCommentId = GeneratedColumn<String>(
      'parent_comment_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _likesCountMeta =
      const VerificationMeta('likesCount');
  @override
  late final GeneratedColumn<int> likesCount = GeneratedColumn<int>(
      'likes_count', aliasedName, false,
      check: () =>
          ComparableExpr(likesCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        poemId,
        userId,
        userName,
        userImage,
        content,
        parentCommentId,
        likesCount,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        version,
        syncStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comments';
  @override
  VerificationContext validateIntegrity(Insertable<CommentEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('poem_id')) {
      context.handle(_poemIdMeta,
          poemId.isAcceptableOrUnknown(data['poem_id']!, _poemIdMeta));
    } else if (isInserting) {
      context.missing(_poemIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('user_name')) {
      context.handle(_userNameMeta,
          userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta));
    }
    if (data.containsKey('user_image')) {
      context.handle(_userImageMeta,
          userImage.isAcceptableOrUnknown(data['user_image']!, _userImageMeta));
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('parent_comment_id')) {
      context.handle(
          _parentCommentIdMeta,
          parentCommentId.isAcceptableOrUnknown(
              data['parent_comment_id']!, _parentCommentIdMeta));
    }
    if (data.containsKey('likes_count')) {
      context.handle(
          _likesCountMeta,
          likesCount.isAcceptableOrUnknown(
              data['likes_count']!, _likesCountMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommentEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      poemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      userName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_name'])!,
      userImage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_image']),
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      parentCommentId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}parent_comment_id']),
      likesCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}likes_count'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $CommentsTable createAlias(String alias) {
    return $CommentsTable(attachedDatabase, alias);
  }
}

class CommentEntity extends DataClass implements Insertable<CommentEntity> {
  final String id;
  final String poemId;
  final String userId;

  /// denormalized — كما في CommentModel
  final String userName;
  final String? userImage;
  final String content;

  /// للردود المتداخلة (null = تعليق رئيسي)
  final String? parentCommentId;

  /// عدد إعجابات التعليق (CommentModel.likes كقائمة -> عدّاد)
  final int likesCount;
  final bool isDeleted;
  final int? deletedAt;
  final int createdAt;
  final int updatedAt;
  final int version;
  final String syncStatus;
  const CommentEntity(
      {required this.id,
      required this.poemId,
      required this.userId,
      required this.userName,
      this.userImage,
      required this.content,
      this.parentCommentId,
      required this.likesCount,
      required this.isDeleted,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt,
      required this.version,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['poem_id'] = Variable<String>(poemId);
    map['user_id'] = Variable<String>(userId);
    map['user_name'] = Variable<String>(userName);
    if (!nullToAbsent || userImage != null) {
      map['user_image'] = Variable<String>(userImage);
    }
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || parentCommentId != null) {
      map['parent_comment_id'] = Variable<String>(parentCommentId);
    }
    map['likes_count'] = Variable<int>(likesCount);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CommentsCompanion toCompanion(bool nullToAbsent) {
    return CommentsCompanion(
      id: Value(id),
      poemId: Value(poemId),
      userId: Value(userId),
      userName: Value(userName),
      userImage: userImage == null && nullToAbsent
          ? const Value.absent()
          : Value(userImage),
      content: Value(content),
      parentCommentId: parentCommentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentCommentId),
      likesCount: Value(likesCount),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      syncStatus: Value(syncStatus),
    );
  }

  factory CommentEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentEntity(
      id: serializer.fromJson<String>(json['id']),
      poemId: serializer.fromJson<String>(json['poemId']),
      userId: serializer.fromJson<String>(json['userId']),
      userName: serializer.fromJson<String>(json['userName']),
      userImage: serializer.fromJson<String?>(json['userImage']),
      content: serializer.fromJson<String>(json['content']),
      parentCommentId: serializer.fromJson<String?>(json['parentCommentId']),
      likesCount: serializer.fromJson<int>(json['likesCount']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'poemId': serializer.toJson<String>(poemId),
      'userId': serializer.toJson<String>(userId),
      'userName': serializer.toJson<String>(userName),
      'userImage': serializer.toJson<String?>(userImage),
      'content': serializer.toJson<String>(content),
      'parentCommentId': serializer.toJson<String?>(parentCommentId),
      'likesCount': serializer.toJson<int>(likesCount),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CommentEntity copyWith(
          {String? id,
          String? poemId,
          String? userId,
          String? userName,
          Value<String?> userImage = const Value.absent(),
          String? content,
          Value<String?> parentCommentId = const Value.absent(),
          int? likesCount,
          bool? isDeleted,
          Value<int?> deletedAt = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          int? version,
          String? syncStatus}) =>
      CommentEntity(
        id: id ?? this.id,
        poemId: poemId ?? this.poemId,
        userId: userId ?? this.userId,
        userName: userName ?? this.userName,
        userImage: userImage.present ? userImage.value : this.userImage,
        content: content ?? this.content,
        parentCommentId: parentCommentId.present
            ? parentCommentId.value
            : this.parentCommentId,
        likesCount: likesCount ?? this.likesCount,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  CommentEntity copyWithCompanion(CommentsCompanion data) {
    return CommentEntity(
      id: data.id.present ? data.id.value : this.id,
      poemId: data.poemId.present ? data.poemId.value : this.poemId,
      userId: data.userId.present ? data.userId.value : this.userId,
      userName: data.userName.present ? data.userName.value : this.userName,
      userImage: data.userImage.present ? data.userImage.value : this.userImage,
      content: data.content.present ? data.content.value : this.content,
      parentCommentId: data.parentCommentId.present
          ? data.parentCommentId.value
          : this.parentCommentId,
      likesCount:
          data.likesCount.present ? data.likesCount.value : this.likesCount,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentEntity(')
          ..write('id: $id, ')
          ..write('poemId: $poemId, ')
          ..write('userId: $userId, ')
          ..write('userName: $userName, ')
          ..write('userImage: $userImage, ')
          ..write('content: $content, ')
          ..write('parentCommentId: $parentCommentId, ')
          ..write('likesCount: $likesCount, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      poemId,
      userId,
      userName,
      userImage,
      content,
      parentCommentId,
      likesCount,
      isDeleted,
      deletedAt,
      createdAt,
      updatedAt,
      version,
      syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentEntity &&
          other.id == this.id &&
          other.poemId == this.poemId &&
          other.userId == this.userId &&
          other.userName == this.userName &&
          other.userImage == this.userImage &&
          other.content == this.content &&
          other.parentCommentId == this.parentCommentId &&
          other.likesCount == this.likesCount &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus);
}

class CommentsCompanion extends UpdateCompanion<CommentEntity> {
  final Value<String> id;
  final Value<String> poemId;
  final Value<String> userId;
  final Value<String> userName;
  final Value<String?> userImage;
  final Value<String> content;
  final Value<String?> parentCommentId;
  final Value<int> likesCount;
  final Value<bool> isDeleted;
  final Value<int?> deletedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CommentsCompanion({
    this.id = const Value.absent(),
    this.poemId = const Value.absent(),
    this.userId = const Value.absent(),
    this.userName = const Value.absent(),
    this.userImage = const Value.absent(),
    this.content = const Value.absent(),
    this.parentCommentId = const Value.absent(),
    this.likesCount = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentsCompanion.insert({
    required String id,
    required String poemId,
    required String userId,
    this.userName = const Value.absent(),
    this.userImage = const Value.absent(),
    required String content,
    this.parentCommentId = const Value.absent(),
    this.likesCount = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        poemId = Value(poemId),
        userId = Value(userId),
        content = Value(content),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CommentEntity> custom({
    Expression<String>? id,
    Expression<String>? poemId,
    Expression<String>? userId,
    Expression<String>? userName,
    Expression<String>? userImage,
    Expression<String>? content,
    Expression<String>? parentCommentId,
    Expression<int>? likesCount,
    Expression<bool>? isDeleted,
    Expression<int>? deletedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (poemId != null) 'poem_id': poemId,
      if (userId != null) 'user_id': userId,
      if (userName != null) 'user_name': userName,
      if (userImage != null) 'user_image': userImage,
      if (content != null) 'content': content,
      if (parentCommentId != null) 'parent_comment_id': parentCommentId,
      if (likesCount != null) 'likes_count': likesCount,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? poemId,
      Value<String>? userId,
      Value<String>? userName,
      Value<String?>? userImage,
      Value<String>? content,
      Value<String?>? parentCommentId,
      Value<int>? likesCount,
      Value<bool>? isDeleted,
      Value<int?>? deletedAt,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? version,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return CommentsCompanion(
      id: id ?? this.id,
      poemId: poemId ?? this.poemId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      content: content ?? this.content,
      parentCommentId: parentCommentId ?? this.parentCommentId,
      likesCount: likesCount ?? this.likesCount,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (poemId.present) {
      map['poem_id'] = Variable<String>(poemId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (userImage.present) {
      map['user_image'] = Variable<String>(userImage.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (parentCommentId.present) {
      map['parent_comment_id'] = Variable<String>(parentCommentId.value);
    }
    if (likesCount.present) {
      map['likes_count'] = Variable<int>(likesCount.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentsCompanion(')
          ..write('id: $id, ')
          ..write('poemId: $poemId, ')
          ..write('userId: $userId, ')
          ..write('userName: $userName, ')
          ..write('userImage: $userImage, ')
          ..write('content: $content, ')
          ..write('parentCommentId: $parentCommentId, ')
          ..write('likesCount: $likesCount, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommentLikesTable extends CommentLikes
    with TableInfo<$CommentLikesTable, CommentLikeEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentLikesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _commentIdMeta =
      const VerificationMeta('commentId');
  @override
  late final GeneratedColumn<String> commentId = GeneratedColumn<String>(
      'comment_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES comments (id) ON DELETE CASCADE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, commentId, userId, createdAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comment_likes';
  @override
  VerificationContext validateIntegrity(Insertable<CommentLikeEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('comment_id')) {
      context.handle(_commentIdMeta,
          commentId.isAcceptableOrUnknown(data['comment_id']!, _commentIdMeta));
    } else if (isInserting) {
      context.missing(_commentIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {commentId, userId},
      ];
  @override
  CommentLikeEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentLikeEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      commentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}comment_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $CommentLikesTable createAlias(String alias) {
    return $CommentLikesTable(attachedDatabase, alias);
  }
}

class CommentLikeEntity extends DataClass
    implements Insertable<CommentLikeEntity> {
  final String id;
  final String commentId;

  /// قد يكون مستخدمًا غير موجود محليًا — بلا FK (كما في likes)
  final String userId;
  final int createdAt;
  final String syncStatus;
  const CommentLikeEntity(
      {required this.id,
      required this.commentId,
      required this.userId,
      required this.createdAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['comment_id'] = Variable<String>(commentId);
    map['user_id'] = Variable<String>(userId);
    map['created_at'] = Variable<int>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CommentLikesCompanion toCompanion(bool nullToAbsent) {
    return CommentLikesCompanion(
      id: Value(id),
      commentId: Value(commentId),
      userId: Value(userId),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory CommentLikeEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentLikeEntity(
      id: serializer.fromJson<String>(json['id']),
      commentId: serializer.fromJson<String>(json['commentId']),
      userId: serializer.fromJson<String>(json['userId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'commentId': serializer.toJson<String>(commentId),
      'userId': serializer.toJson<String>(userId),
      'createdAt': serializer.toJson<int>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CommentLikeEntity copyWith(
          {String? id,
          String? commentId,
          String? userId,
          int? createdAt,
          String? syncStatus}) =>
      CommentLikeEntity(
        id: id ?? this.id,
        commentId: commentId ?? this.commentId,
        userId: userId ?? this.userId,
        createdAt: createdAt ?? this.createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  CommentLikeEntity copyWithCompanion(CommentLikesCompanion data) {
    return CommentLikeEntity(
      id: data.id.present ? data.id.value : this.id,
      commentId: data.commentId.present ? data.commentId.value : this.commentId,
      userId: data.userId.present ? data.userId.value : this.userId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentLikeEntity(')
          ..write('id: $id, ')
          ..write('commentId: $commentId, ')
          ..write('userId: $userId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, commentId, userId, createdAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentLikeEntity &&
          other.id == this.id &&
          other.commentId == this.commentId &&
          other.userId == this.userId &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus);
}

class CommentLikesCompanion extends UpdateCompanion<CommentLikeEntity> {
  final Value<String> id;
  final Value<String> commentId;
  final Value<String> userId;
  final Value<int> createdAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CommentLikesCompanion({
    this.id = const Value.absent(),
    this.commentId = const Value.absent(),
    this.userId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommentLikesCompanion.insert({
    required String id,
    required String commentId,
    required String userId,
    required int createdAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        commentId = Value(commentId),
        userId = Value(userId),
        createdAt = Value(createdAt);
  static Insertable<CommentLikeEntity> custom({
    Expression<String>? id,
    Expression<String>? commentId,
    Expression<String>? userId,
    Expression<int>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (commentId != null) 'comment_id': commentId,
      if (userId != null) 'user_id': userId,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommentLikesCompanion copyWith(
      {Value<String>? id,
      Value<String>? commentId,
      Value<String>? userId,
      Value<int>? createdAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return CommentLikesCompanion(
      id: id ?? this.id,
      commentId: commentId ?? this.commentId,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (commentId.present) {
      map['comment_id'] = Variable<String>(commentId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentLikesCompanion(')
          ..write('id: $id, ')
          ..write('commentId: $commentId, ')
          ..write('userId: $userId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LikesTable extends Likes with TableInfo<$LikesTable, LikeEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LikesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poemIdMeta = const VerificationMeta('poemId');
  @override
  late final GeneratedColumn<String> poemId = GeneratedColumn<String>(
      'poem_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES poems (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, poemId, createdAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'likes';
  @override
  VerificationContext validateIntegrity(Insertable<LikeEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('poem_id')) {
      context.handle(_poemIdMeta,
          poemId.isAcceptableOrUnknown(data['poem_id']!, _poemIdMeta));
    } else if (isInserting) {
      context.missing(_poemIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {userId, poemId},
      ];
  @override
  LikeEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LikeEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      poemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $LikesTable createAlias(String alias) {
    return $LikesTable(attachedDatabase, alias);
  }
}

class LikeEntity extends DataClass implements Insertable<LikeEntity> {
  final String id;

  /// قد يكون مستخدمًا غير موجود محليًا (إعجابات الغير) — بلا FK
  final String userId;
  final String poemId;
  final int createdAt;
  final String syncStatus;
  const LikeEntity(
      {required this.id,
      required this.userId,
      required this.poemId,
      required this.createdAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['poem_id'] = Variable<String>(poemId);
    map['created_at'] = Variable<int>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LikesCompanion toCompanion(bool nullToAbsent) {
    return LikesCompanion(
      id: Value(id),
      userId: Value(userId),
      poemId: Value(poemId),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LikeEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LikeEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      poemId: serializer.fromJson<String>(json['poemId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'poemId': serializer.toJson<String>(poemId),
      'createdAt': serializer.toJson<int>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LikeEntity copyWith(
          {String? id,
          String? userId,
          String? poemId,
          int? createdAt,
          String? syncStatus}) =>
      LikeEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        poemId: poemId ?? this.poemId,
        createdAt: createdAt ?? this.createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  LikeEntity copyWithCompanion(LikesCompanion data) {
    return LikeEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      poemId: data.poemId.present ? data.poemId.value : this.poemId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LikeEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, poemId, createdAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LikeEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.poemId == this.poemId &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus);
}

class LikesCompanion extends UpdateCompanion<LikeEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> poemId;
  final Value<int> createdAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LikesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.poemId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LikesCompanion.insert({
    required String id,
    required String userId,
    required String poemId,
    required int createdAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        poemId = Value(poemId),
        createdAt = Value(createdAt);
  static Insertable<LikeEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? poemId,
    Expression<int>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (poemId != null) 'poem_id': poemId,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LikesCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? poemId,
      Value<int>? createdAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return LikesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      poemId: poemId ?? this.poemId,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (poemId.present) {
      map['poem_id'] = Variable<String>(poemId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LikesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedPoemsTable extends SavedPoems
    with TableInfo<$SavedPoemsTable, SavedPoemEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedPoemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poemIdMeta = const VerificationMeta('poemId');
  @override
  late final GeneratedColumn<String> poemId = GeneratedColumn<String>(
      'poem_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES poems (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, poemId, createdAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_poems';
  @override
  VerificationContext validateIntegrity(Insertable<SavedPoemEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('poem_id')) {
      context.handle(_poemIdMeta,
          poemId.isAcceptableOrUnknown(data['poem_id']!, _poemIdMeta));
    } else if (isInserting) {
      context.missing(_poemIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {userId, poemId},
      ];
  @override
  SavedPoemEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedPoemEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      poemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $SavedPoemsTable createAlias(String alias) {
    return $SavedPoemsTable(attachedDatabase, alias);
  }
}

class SavedPoemEntity extends DataClass implements Insertable<SavedPoemEntity> {
  final String id;
  final String userId;
  final String poemId;
  final int createdAt;
  final String syncStatus;
  const SavedPoemEntity(
      {required this.id,
      required this.userId,
      required this.poemId,
      required this.createdAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['poem_id'] = Variable<String>(poemId);
    map['created_at'] = Variable<int>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  SavedPoemsCompanion toCompanion(bool nullToAbsent) {
    return SavedPoemsCompanion(
      id: Value(id),
      userId: Value(userId),
      poemId: Value(poemId),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory SavedPoemEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedPoemEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      poemId: serializer.fromJson<String>(json['poemId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'poemId': serializer.toJson<String>(poemId),
      'createdAt': serializer.toJson<int>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  SavedPoemEntity copyWith(
          {String? id,
          String? userId,
          String? poemId,
          int? createdAt,
          String? syncStatus}) =>
      SavedPoemEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        poemId: poemId ?? this.poemId,
        createdAt: createdAt ?? this.createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  SavedPoemEntity copyWithCompanion(SavedPoemsCompanion data) {
    return SavedPoemEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      poemId: data.poemId.present ? data.poemId.value : this.poemId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedPoemEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, poemId, createdAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedPoemEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.poemId == this.poemId &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus);
}

class SavedPoemsCompanion extends UpdateCompanion<SavedPoemEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> poemId;
  final Value<int> createdAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const SavedPoemsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.poemId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedPoemsCompanion.insert({
    required String id,
    required String userId,
    required String poemId,
    required int createdAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        poemId = Value(poemId),
        createdAt = Value(createdAt);
  static Insertable<SavedPoemEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? poemId,
    Expression<int>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (poemId != null) 'poem_id': poemId,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedPoemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? poemId,
      Value<int>? createdAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return SavedPoemsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      poemId: poemId ?? this.poemId,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (poemId.present) {
      map['poem_id'] = Variable<String>(poemId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedPoemsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharesTable extends Shares with TableInfo<$SharesTable, ShareEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poemIdMeta = const VerificationMeta('poemId');
  @override
  late final GeneratedColumn<String> poemId = GeneratedColumn<String>(
      'poem_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES poems (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, poemId, createdAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shares';
  @override
  VerificationContext validateIntegrity(Insertable<ShareEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('poem_id')) {
      context.handle(_poemIdMeta,
          poemId.isAcceptableOrUnknown(data['poem_id']!, _poemIdMeta));
    } else if (isInserting) {
      context.missing(_poemIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {userId, poemId},
      ];
  @override
  ShareEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShareEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      poemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $SharesTable createAlias(String alias) {
    return $SharesTable(attachedDatabase, alias);
  }
}

class ShareEntity extends DataClass implements Insertable<ShareEntity> {
  final String id;
  final String userId;
  final String poemId;
  final int createdAt;
  final String syncStatus;
  const ShareEntity(
      {required this.id,
      required this.userId,
      required this.poemId,
      required this.createdAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['poem_id'] = Variable<String>(poemId);
    map['created_at'] = Variable<int>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  SharesCompanion toCompanion(bool nullToAbsent) {
    return SharesCompanion(
      id: Value(id),
      userId: Value(userId),
      poemId: Value(poemId),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ShareEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShareEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      poemId: serializer.fromJson<String>(json['poemId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'poemId': serializer.toJson<String>(poemId),
      'createdAt': serializer.toJson<int>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ShareEntity copyWith(
          {String? id,
          String? userId,
          String? poemId,
          int? createdAt,
          String? syncStatus}) =>
      ShareEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        poemId: poemId ?? this.poemId,
        createdAt: createdAt ?? this.createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  ShareEntity copyWithCompanion(SharesCompanion data) {
    return ShareEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      poemId: data.poemId.present ? data.poemId.value : this.poemId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShareEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, poemId, createdAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShareEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.poemId == this.poemId &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus);
}

class SharesCompanion extends UpdateCompanion<ShareEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> poemId;
  final Value<int> createdAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const SharesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.poemId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharesCompanion.insert({
    required String id,
    required String userId,
    required String poemId,
    required int createdAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        poemId = Value(poemId),
        createdAt = Value(createdAt);
  static Insertable<ShareEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? poemId,
    Expression<int>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (poemId != null) 'poem_id': poemId,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharesCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? poemId,
      Value<int>? createdAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return SharesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      poemId: poemId ?? this.poemId,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (poemId.present) {
      map['poem_id'] = Variable<String>(poemId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ViewsTable extends Views with TableInfo<$ViewsTable, ViewEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ViewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _poemIdMeta = const VerificationMeta('poemId');
  @override
  late final GeneratedColumn<String> poemId = GeneratedColumn<String>(
      'poem_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES poems (id) ON DELETE CASCADE'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, poemId, createdAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'views';
  @override
  VerificationContext validateIntegrity(Insertable<ViewEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('poem_id')) {
      context.handle(_poemIdMeta,
          poemId.isAcceptableOrUnknown(data['poem_id']!, _poemIdMeta));
    } else if (isInserting) {
      context.missing(_poemIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {userId, poemId},
      ];
  @override
  ViewEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ViewEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      poemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $ViewsTable createAlias(String alias) {
    return $ViewsTable(attachedDatabase, alias);
  }
}

class ViewEntity extends DataClass implements Insertable<ViewEntity> {
  final String id;
  final String userId;
  final String poemId;
  final int createdAt;
  final String syncStatus;
  const ViewEntity(
      {required this.id,
      required this.userId,
      required this.poemId,
      required this.createdAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['poem_id'] = Variable<String>(poemId);
    map['created_at'] = Variable<int>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ViewsCompanion toCompanion(bool nullToAbsent) {
    return ViewsCompanion(
      id: Value(id),
      userId: Value(userId),
      poemId: Value(poemId),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ViewEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ViewEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      poemId: serializer.fromJson<String>(json['poemId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'poemId': serializer.toJson<String>(poemId),
      'createdAt': serializer.toJson<int>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ViewEntity copyWith(
          {String? id,
          String? userId,
          String? poemId,
          int? createdAt,
          String? syncStatus}) =>
      ViewEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        poemId: poemId ?? this.poemId,
        createdAt: createdAt ?? this.createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  ViewEntity copyWithCompanion(ViewsCompanion data) {
    return ViewEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      poemId: data.poemId.present ? data.poemId.value : this.poemId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ViewEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, poemId, createdAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ViewEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.poemId == this.poemId &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus);
}

class ViewsCompanion extends UpdateCompanion<ViewEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> poemId;
  final Value<int> createdAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ViewsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.poemId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ViewsCompanion.insert({
    required String id,
    required String userId,
    required String poemId,
    required int createdAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        poemId = Value(poemId),
        createdAt = Value(createdAt);
  static Insertable<ViewEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? poemId,
    Expression<int>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (poemId != null) 'poem_id': poemId,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ViewsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? poemId,
      Value<int>? createdAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return ViewsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      poemId: poemId ?? this.poemId,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (poemId.present) {
      map['poem_id'] = Variable<String>(poemId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ViewsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('poemId: $poemId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FollowsTable extends Follows
    with TableInfo<$FollowsTable, FollowEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FollowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _followerIdMeta =
      const VerificationMeta('followerId');
  @override
  late final GeneratedColumn<String> followerId = GeneratedColumn<String>(
      'follower_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _followingIdMeta =
      const VerificationMeta('followingId');
  @override
  late final GeneratedColumn<String> followingId = GeneratedColumn<String>(
      'following_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, followerId, followingId, createdAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'follows';
  @override
  VerificationContext validateIntegrity(Insertable<FollowEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('follower_id')) {
      context.handle(
          _followerIdMeta,
          followerId.isAcceptableOrUnknown(
              data['follower_id']!, _followerIdMeta));
    } else if (isInserting) {
      context.missing(_followerIdMeta);
    }
    if (data.containsKey('following_id')) {
      context.handle(
          _followingIdMeta,
          followingId.isAcceptableOrUnknown(
              data['following_id']!, _followingIdMeta));
    } else if (isInserting) {
      context.missing(_followingIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {followerId, followingId},
      ];
  @override
  FollowEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FollowEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      followerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}follower_id'])!,
      followingId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}following_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $FollowsTable createAlias(String alias) {
    return $FollowsTable(attachedDatabase, alias);
  }
}

class FollowEntity extends DataClass implements Insertable<FollowEntity> {
  final String id;
  final String followerId;
  final String followingId;
  final int createdAt;
  final String syncStatus;
  const FollowEntity(
      {required this.id,
      required this.followerId,
      required this.followingId,
      required this.createdAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['follower_id'] = Variable<String>(followerId);
    map['following_id'] = Variable<String>(followingId);
    map['created_at'] = Variable<int>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  FollowsCompanion toCompanion(bool nullToAbsent) {
    return FollowsCompanion(
      id: Value(id),
      followerId: Value(followerId),
      followingId: Value(followingId),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory FollowEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FollowEntity(
      id: serializer.fromJson<String>(json['id']),
      followerId: serializer.fromJson<String>(json['followerId']),
      followingId: serializer.fromJson<String>(json['followingId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'followerId': serializer.toJson<String>(followerId),
      'followingId': serializer.toJson<String>(followingId),
      'createdAt': serializer.toJson<int>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  FollowEntity copyWith(
          {String? id,
          String? followerId,
          String? followingId,
          int? createdAt,
          String? syncStatus}) =>
      FollowEntity(
        id: id ?? this.id,
        followerId: followerId ?? this.followerId,
        followingId: followingId ?? this.followingId,
        createdAt: createdAt ?? this.createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  FollowEntity copyWithCompanion(FollowsCompanion data) {
    return FollowEntity(
      id: data.id.present ? data.id.value : this.id,
      followerId:
          data.followerId.present ? data.followerId.value : this.followerId,
      followingId:
          data.followingId.present ? data.followingId.value : this.followingId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FollowEntity(')
          ..write('id: $id, ')
          ..write('followerId: $followerId, ')
          ..write('followingId: $followingId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, followerId, followingId, createdAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FollowEntity &&
          other.id == this.id &&
          other.followerId == this.followerId &&
          other.followingId == this.followingId &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus);
}

class FollowsCompanion extends UpdateCompanion<FollowEntity> {
  final Value<String> id;
  final Value<String> followerId;
  final Value<String> followingId;
  final Value<int> createdAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const FollowsCompanion({
    this.id = const Value.absent(),
    this.followerId = const Value.absent(),
    this.followingId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FollowsCompanion.insert({
    required String id,
    required String followerId,
    required String followingId,
    required int createdAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        followerId = Value(followerId),
        followingId = Value(followingId),
        createdAt = Value(createdAt);
  static Insertable<FollowEntity> custom({
    Expression<String>? id,
    Expression<String>? followerId,
    Expression<String>? followingId,
    Expression<int>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (followerId != null) 'follower_id': followerId,
      if (followingId != null) 'following_id': followingId,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FollowsCompanion copyWith(
      {Value<String>? id,
      Value<String>? followerId,
      Value<String>? followingId,
      Value<int>? createdAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return FollowsCompanion(
      id: id ?? this.id,
      followerId: followerId ?? this.followerId,
      followingId: followingId ?? this.followingId,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (followerId.present) {
      map['follower_id'] = Variable<String>(followerId.value);
    }
    if (followingId.present) {
      map['following_id'] = Variable<String>(followingId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FollowsCompanion(')
          ..write('id: $id, ')
          ..write('followerId: $followerId, ')
          ..write('followingId: $followingId, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTable extends Notifications
    with TableInfo<$NotificationsTable, NotificationEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recipientIdMeta =
      const VerificationMeta('recipientId');
  @override
  late final GeneratedColumn<String> recipientId = GeneratedColumn<String>(
      'recipient_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _senderIdMeta =
      const VerificationMeta('senderId');
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
      'sender_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notificationTypeMeta =
      const VerificationMeta('notificationType');
  @override
  late final GeneratedColumn<String> notificationType = GeneratedColumn<String>(
      'notification_type', aliasedName, false,
      check: () => notificationType.isIn([
            'like',
            'comment',
            'follow',
            'message',
            'mention',
            'share',
            'system'
          ]),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _referenceIdMeta =
      const VerificationMeta('referenceId');
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
      'reference_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
      'is_read', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_read" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        recipientId,
        senderId,
        notificationType,
        referenceId,
        title,
        body,
        content,
        isRead,
        createdAt,
        updatedAt,
        syncStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(Insertable<NotificationEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recipient_id')) {
      context.handle(
          _recipientIdMeta,
          recipientId.isAcceptableOrUnknown(
              data['recipient_id']!, _recipientIdMeta));
    } else if (isInserting) {
      context.missing(_recipientIdMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(_senderIdMeta,
          senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta));
    }
    if (data.containsKey('notification_type')) {
      context.handle(
          _notificationTypeMeta,
          notificationType.isAcceptableOrUnknown(
              data['notification_type']!, _notificationTypeMeta));
    } else if (isInserting) {
      context.missing(_notificationTypeMeta);
    }
    if (data.containsKey('reference_id')) {
      context.handle(
          _referenceIdMeta,
          referenceId.isAcceptableOrUnknown(
              data['reference_id']!, _referenceIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    }
    if (data.containsKey('is_read')) {
      context.handle(_isReadMeta,
          isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      recipientId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recipient_id'])!,
      senderId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_id']),
      notificationType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}notification_type'])!,
      referenceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reference_id']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content']),
      isRead: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_read'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $NotificationsTable createAlias(String alias) {
    return $NotificationsTable(attachedDatabase, alias);
  }
}

class NotificationEntity extends DataClass
    implements Insertable<NotificationEntity> {
  final String id;

  /// المستلم — مستخدم محلي دائمًا (FK سليم)
  final String recipientId;

  /// المرسل (قد يكون غير محلي) — بلا FK
  final String? senderId;

  /// like | comment | follow | message | mention | share | system
  final String notificationType;

  /// معرّف الكيان المرتبط (قصيدة/تعليق/مستخدم...)
  final String? referenceId;
  final String title;
  final String body;

  /// حقل إضافي نصي اختياري (مواصفات المشروع: content)
  final String? content;
  final bool isRead;
  final int createdAt;
  final int? updatedAt;
  final String syncStatus;
  const NotificationEntity(
      {required this.id,
      required this.recipientId,
      this.senderId,
      required this.notificationType,
      this.referenceId,
      required this.title,
      required this.body,
      this.content,
      required this.isRead,
      required this.createdAt,
      this.updatedAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recipient_id'] = Variable<String>(recipientId);
    if (!nullToAbsent || senderId != null) {
      map['sender_id'] = Variable<String>(senderId);
    }
    map['notification_type'] = Variable<String>(notificationType);
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<String>(referenceId);
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    map['is_read'] = Variable<bool>(isRead);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  NotificationsCompanion toCompanion(bool nullToAbsent) {
    return NotificationsCompanion(
      id: Value(id),
      recipientId: Value(recipientId),
      senderId: senderId == null && nullToAbsent
          ? const Value.absent()
          : Value(senderId),
      notificationType: Value(notificationType),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      title: Value(title),
      body: Value(body),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      isRead: Value(isRead),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory NotificationEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationEntity(
      id: serializer.fromJson<String>(json['id']),
      recipientId: serializer.fromJson<String>(json['recipientId']),
      senderId: serializer.fromJson<String?>(json['senderId']),
      notificationType: serializer.fromJson<String>(json['notificationType']),
      referenceId: serializer.fromJson<String?>(json['referenceId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      content: serializer.fromJson<String?>(json['content']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recipientId': serializer.toJson<String>(recipientId),
      'senderId': serializer.toJson<String?>(senderId),
      'notificationType': serializer.toJson<String>(notificationType),
      'referenceId': serializer.toJson<String?>(referenceId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'content': serializer.toJson<String?>(content),
      'isRead': serializer.toJson<bool>(isRead),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  NotificationEntity copyWith(
          {String? id,
          String? recipientId,
          Value<String?> senderId = const Value.absent(),
          String? notificationType,
          Value<String?> referenceId = const Value.absent(),
          String? title,
          String? body,
          Value<String?> content = const Value.absent(),
          bool? isRead,
          int? createdAt,
          Value<int?> updatedAt = const Value.absent(),
          String? syncStatus}) =>
      NotificationEntity(
        id: id ?? this.id,
        recipientId: recipientId ?? this.recipientId,
        senderId: senderId.present ? senderId.value : this.senderId,
        notificationType: notificationType ?? this.notificationType,
        referenceId: referenceId.present ? referenceId.value : this.referenceId,
        title: title ?? this.title,
        body: body ?? this.body,
        content: content.present ? content.value : this.content,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  NotificationEntity copyWithCompanion(NotificationsCompanion data) {
    return NotificationEntity(
      id: data.id.present ? data.id.value : this.id,
      recipientId:
          data.recipientId.present ? data.recipientId.value : this.recipientId,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      notificationType: data.notificationType.present
          ? data.notificationType.value
          : this.notificationType,
      referenceId:
          data.referenceId.present ? data.referenceId.value : this.referenceId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      content: data.content.present ? data.content.value : this.content,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationEntity(')
          ..write('id: $id, ')
          ..write('recipientId: $recipientId, ')
          ..write('senderId: $senderId, ')
          ..write('notificationType: $notificationType, ')
          ..write('referenceId: $referenceId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('content: $content, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      recipientId,
      senderId,
      notificationType,
      referenceId,
      title,
      body,
      content,
      isRead,
      createdAt,
      updatedAt,
      syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationEntity &&
          other.id == this.id &&
          other.recipientId == this.recipientId &&
          other.senderId == this.senderId &&
          other.notificationType == this.notificationType &&
          other.referenceId == this.referenceId &&
          other.title == this.title &&
          other.body == this.body &&
          other.content == this.content &&
          other.isRead == this.isRead &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class NotificationsCompanion extends UpdateCompanion<NotificationEntity> {
  final Value<String> id;
  final Value<String> recipientId;
  final Value<String?> senderId;
  final Value<String> notificationType;
  final Value<String?> referenceId;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> content;
  final Value<bool> isRead;
  final Value<int> createdAt;
  final Value<int?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const NotificationsCompanion({
    this.id = const Value.absent(),
    this.recipientId = const Value.absent(),
    this.senderId = const Value.absent(),
    this.notificationType = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.content = const Value.absent(),
    this.isRead = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsCompanion.insert({
    required String id,
    required String recipientId,
    this.senderId = const Value.absent(),
    required String notificationType,
    this.referenceId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.content = const Value.absent(),
    this.isRead = const Value.absent(),
    required int createdAt,
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        recipientId = Value(recipientId),
        notificationType = Value(notificationType),
        createdAt = Value(createdAt);
  static Insertable<NotificationEntity> custom({
    Expression<String>? id,
    Expression<String>? recipientId,
    Expression<String>? senderId,
    Expression<String>? notificationType,
    Expression<String>? referenceId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? content,
    Expression<bool>? isRead,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recipientId != null) 'recipient_id': recipientId,
      if (senderId != null) 'sender_id': senderId,
      if (notificationType != null) 'notification_type': notificationType,
      if (referenceId != null) 'reference_id': referenceId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (content != null) 'content': content,
      if (isRead != null) 'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? recipientId,
      Value<String?>? senderId,
      Value<String>? notificationType,
      Value<String?>? referenceId,
      Value<String>? title,
      Value<String>? body,
      Value<String?>? content,
      Value<bool>? isRead,
      Value<int>? createdAt,
      Value<int?>? updatedAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return NotificationsCompanion(
      id: id ?? this.id,
      recipientId: recipientId ?? this.recipientId,
      senderId: senderId ?? this.senderId,
      notificationType: notificationType ?? this.notificationType,
      referenceId: referenceId ?? this.referenceId,
      title: title ?? this.title,
      body: body ?? this.body,
      content: content ?? this.content,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recipientId.present) {
      map['recipient_id'] = Variable<String>(recipientId.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (notificationType.present) {
      map['notification_type'] = Variable<String>(notificationType.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsCompanion(')
          ..write('id: $id, ')
          ..write('recipientId: $recipientId, ')
          ..write('senderId: $senderId, ')
          ..write('notificationType: $notificationType, ')
          ..write('referenceId: $referenceId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('content: $content, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PoetryNotesTable extends PoetryNotes
    with TableInfo<$PoetryNotesTable, PoetryNoteEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PoetryNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteTypeMeta =
      const VerificationMeta('noteType');
  @override
  late final GeneratedColumn<String> noteType = GeneratedColumn<String>(
      'note_type', aliasedName, false,
      check: () =>
          noteType.isIn(['draft', 'idea', 'quote', 'analysis', 'inspiration']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('draft'));
  static const VerificationMeta _noteCategoryMeta =
      const VerificationMeta('noteCategory');
  @override
  late final GeneratedColumn<String> noteCategory = GeneratedColumn<String>(
      'note_category', aliasedName, false,
      check: () => noteCategory.isIn([
            'all',
            'personal',
            'classical',
            'modern',
            'love',
            'nature',
            'social'
          ]),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('personal'));
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
      'mood', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _inspirationMeta =
      const VerificationMeta('inspiration');
  @override
  late final GeneratedColumn<String> inspiration = GeneratedColumn<String>(
      'inspiration', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _relatedPoemIdsMeta =
      const VerificationMeta('relatedPoemIds');
  @override
  late final GeneratedColumn<String> relatedPoemIds = GeneratedColumn<String>(
      'related_poem_ids', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isPublicMeta =
      const VerificationMeta('isPublic');
  @override
  late final GeneratedColumn<bool> isPublic = GeneratedColumn<bool>(
      'is_public', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_public" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _viewsCountMeta =
      const VerificationMeta('viewsCount');
  @override
  late final GeneratedColumn<int> viewsCount = GeneratedColumn<int>(
      'views_count', aliasedName, false,
      check: () =>
          ComparableExpr(viewsCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sharesCountMeta =
      const VerificationMeta('sharesCount');
  @override
  late final GeneratedColumn<int> sharesCount = GeneratedColumn<int>(
      'shares_count', aliasedName, false,
      check: () =>
          ComparableExpr(sharesCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        title,
        content,
        noteType,
        noteCategory,
        mood,
        inspiration,
        tags,
        relatedPoemIds,
        isFavorite,
        isPublic,
        viewsCount,
        sharesCount,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        version,
        syncStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'poetry_notes';
  @override
  VerificationContext validateIntegrity(Insertable<PoetryNoteEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('note_type')) {
      context.handle(_noteTypeMeta,
          noteType.isAcceptableOrUnknown(data['note_type']!, _noteTypeMeta));
    }
    if (data.containsKey('note_category')) {
      context.handle(
          _noteCategoryMeta,
          noteCategory.isAcceptableOrUnknown(
              data['note_category']!, _noteCategoryMeta));
    }
    if (data.containsKey('mood')) {
      context.handle(
          _moodMeta, mood.isAcceptableOrUnknown(data['mood']!, _moodMeta));
    }
    if (data.containsKey('inspiration')) {
      context.handle(
          _inspirationMeta,
          inspiration.isAcceptableOrUnknown(
              data['inspiration']!, _inspirationMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('related_poem_ids')) {
      context.handle(
          _relatedPoemIdsMeta,
          relatedPoemIds.isAcceptableOrUnknown(
              data['related_poem_ids']!, _relatedPoemIdsMeta));
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('is_public')) {
      context.handle(_isPublicMeta,
          isPublic.isAcceptableOrUnknown(data['is_public']!, _isPublicMeta));
    }
    if (data.containsKey('views_count')) {
      context.handle(
          _viewsCountMeta,
          viewsCount.isAcceptableOrUnknown(
              data['views_count']!, _viewsCountMeta));
    }
    if (data.containsKey('shares_count')) {
      context.handle(
          _sharesCountMeta,
          sharesCount.isAcceptableOrUnknown(
              data['shares_count']!, _sharesCountMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PoetryNoteEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PoetryNoteEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      noteType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note_type'])!,
      noteCategory: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note_category'])!,
      mood: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mood']),
      inspiration: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}inspiration']),
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      relatedPoemIds: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}related_poem_ids'])!,
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      isPublic: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_public'])!,
      viewsCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}views_count'])!,
      sharesCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}shares_count'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $PoetryNotesTable createAlias(String alias) {
    return $PoetryNotesTable(attachedDatabase, alias);
  }
}

class PoetryNoteEntity extends DataClass
    implements Insertable<PoetryNoteEntity> {
  final String id;

  /// مالكة الملاحظة — محلي دائمًا (FK سليم)
  final String userId;
  final String title;
  final String content;

  /// draft | idea | quote | analysis | inspiration (يطابق NoteType.name)
  final String noteType;

  /// all | personal | classical | modern | love | nature | social (يطابق NoteCategory.name)
  final String noteCategory;
  final String? mood;
  final String? inspiration;

  /// JSON arrays — tags و related_poem_ids
  final String tags;
  final String relatedPoemIds;
  final bool isFavorite;
  final bool isPublic;
  final int viewsCount;
  final int sharesCount;
  final bool isDeleted;
  final int? deletedAt;
  final int createdAt;
  final int updatedAt;
  final int version;
  final String syncStatus;
  const PoetryNoteEntity(
      {required this.id,
      required this.userId,
      required this.title,
      required this.content,
      required this.noteType,
      required this.noteCategory,
      this.mood,
      this.inspiration,
      required this.tags,
      required this.relatedPoemIds,
      required this.isFavorite,
      required this.isPublic,
      required this.viewsCount,
      required this.sharesCount,
      required this.isDeleted,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt,
      required this.version,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['note_type'] = Variable<String>(noteType);
    map['note_category'] = Variable<String>(noteCategory);
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<String>(mood);
    }
    if (!nullToAbsent || inspiration != null) {
      map['inspiration'] = Variable<String>(inspiration);
    }
    map['tags'] = Variable<String>(tags);
    map['related_poem_ids'] = Variable<String>(relatedPoemIds);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_public'] = Variable<bool>(isPublic);
    map['views_count'] = Variable<int>(viewsCount);
    map['shares_count'] = Variable<int>(sharesCount);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PoetryNotesCompanion toCompanion(bool nullToAbsent) {
    return PoetryNotesCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      content: Value(content),
      noteType: Value(noteType),
      noteCategory: Value(noteCategory),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      inspiration: inspiration == null && nullToAbsent
          ? const Value.absent()
          : Value(inspiration),
      tags: Value(tags),
      relatedPoemIds: Value(relatedPoemIds),
      isFavorite: Value(isFavorite),
      isPublic: Value(isPublic),
      viewsCount: Value(viewsCount),
      sharesCount: Value(sharesCount),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      syncStatus: Value(syncStatus),
    );
  }

  factory PoetryNoteEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PoetryNoteEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      noteType: serializer.fromJson<String>(json['noteType']),
      noteCategory: serializer.fromJson<String>(json['noteCategory']),
      mood: serializer.fromJson<String?>(json['mood']),
      inspiration: serializer.fromJson<String?>(json['inspiration']),
      tags: serializer.fromJson<String>(json['tags']),
      relatedPoemIds: serializer.fromJson<String>(json['relatedPoemIds']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isPublic: serializer.fromJson<bool>(json['isPublic']),
      viewsCount: serializer.fromJson<int>(json['viewsCount']),
      sharesCount: serializer.fromJson<int>(json['sharesCount']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'noteType': serializer.toJson<String>(noteType),
      'noteCategory': serializer.toJson<String>(noteCategory),
      'mood': serializer.toJson<String?>(mood),
      'inspiration': serializer.toJson<String?>(inspiration),
      'tags': serializer.toJson<String>(tags),
      'relatedPoemIds': serializer.toJson<String>(relatedPoemIds),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isPublic': serializer.toJson<bool>(isPublic),
      'viewsCount': serializer.toJson<int>(viewsCount),
      'sharesCount': serializer.toJson<int>(sharesCount),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  PoetryNoteEntity copyWith(
          {String? id,
          String? userId,
          String? title,
          String? content,
          String? noteType,
          String? noteCategory,
          Value<String?> mood = const Value.absent(),
          Value<String?> inspiration = const Value.absent(),
          String? tags,
          String? relatedPoemIds,
          bool? isFavorite,
          bool? isPublic,
          int? viewsCount,
          int? sharesCount,
          bool? isDeleted,
          Value<int?> deletedAt = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          int? version,
          String? syncStatus}) =>
      PoetryNoteEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        content: content ?? this.content,
        noteType: noteType ?? this.noteType,
        noteCategory: noteCategory ?? this.noteCategory,
        mood: mood.present ? mood.value : this.mood,
        inspiration: inspiration.present ? inspiration.value : this.inspiration,
        tags: tags ?? this.tags,
        relatedPoemIds: relatedPoemIds ?? this.relatedPoemIds,
        isFavorite: isFavorite ?? this.isFavorite,
        isPublic: isPublic ?? this.isPublic,
        viewsCount: viewsCount ?? this.viewsCount,
        sharesCount: sharesCount ?? this.sharesCount,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  PoetryNoteEntity copyWithCompanion(PoetryNotesCompanion data) {
    return PoetryNoteEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      noteType: data.noteType.present ? data.noteType.value : this.noteType,
      noteCategory: data.noteCategory.present
          ? data.noteCategory.value
          : this.noteCategory,
      mood: data.mood.present ? data.mood.value : this.mood,
      inspiration:
          data.inspiration.present ? data.inspiration.value : this.inspiration,
      tags: data.tags.present ? data.tags.value : this.tags,
      relatedPoemIds: data.relatedPoemIds.present
          ? data.relatedPoemIds.value
          : this.relatedPoemIds,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      isPublic: data.isPublic.present ? data.isPublic.value : this.isPublic,
      viewsCount:
          data.viewsCount.present ? data.viewsCount.value : this.viewsCount,
      sharesCount:
          data.sharesCount.present ? data.sharesCount.value : this.sharesCount,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PoetryNoteEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('noteType: $noteType, ')
          ..write('noteCategory: $noteCategory, ')
          ..write('mood: $mood, ')
          ..write('inspiration: $inspiration, ')
          ..write('tags: $tags, ')
          ..write('relatedPoemIds: $relatedPoemIds, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isPublic: $isPublic, ')
          ..write('viewsCount: $viewsCount, ')
          ..write('sharesCount: $sharesCount, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      title,
      content,
      noteType,
      noteCategory,
      mood,
      inspiration,
      tags,
      relatedPoemIds,
      isFavorite,
      isPublic,
      viewsCount,
      sharesCount,
      isDeleted,
      deletedAt,
      createdAt,
      updatedAt,
      version,
      syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PoetryNoteEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.content == this.content &&
          other.noteType == this.noteType &&
          other.noteCategory == this.noteCategory &&
          other.mood == this.mood &&
          other.inspiration == this.inspiration &&
          other.tags == this.tags &&
          other.relatedPoemIds == this.relatedPoemIds &&
          other.isFavorite == this.isFavorite &&
          other.isPublic == this.isPublic &&
          other.viewsCount == this.viewsCount &&
          other.sharesCount == this.sharesCount &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus);
}

class PoetryNotesCompanion extends UpdateCompanion<PoetryNoteEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> noteType;
  final Value<String> noteCategory;
  final Value<String?> mood;
  final Value<String?> inspiration;
  final Value<String> tags;
  final Value<String> relatedPoemIds;
  final Value<bool> isFavorite;
  final Value<bool> isPublic;
  final Value<int> viewsCount;
  final Value<int> sharesCount;
  final Value<bool> isDeleted;
  final Value<int?> deletedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PoetryNotesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.noteType = const Value.absent(),
    this.noteCategory = const Value.absent(),
    this.mood = const Value.absent(),
    this.inspiration = const Value.absent(),
    this.tags = const Value.absent(),
    this.relatedPoemIds = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.viewsCount = const Value.absent(),
    this.sharesCount = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PoetryNotesCompanion.insert({
    required String id,
    required String userId,
    required String title,
    required String content,
    this.noteType = const Value.absent(),
    this.noteCategory = const Value.absent(),
    this.mood = const Value.absent(),
    this.inspiration = const Value.absent(),
    this.tags = const Value.absent(),
    this.relatedPoemIds = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.viewsCount = const Value.absent(),
    this.sharesCount = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        title = Value(title),
        content = Value(content),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PoetryNoteEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? noteType,
    Expression<String>? noteCategory,
    Expression<String>? mood,
    Expression<String>? inspiration,
    Expression<String>? tags,
    Expression<String>? relatedPoemIds,
    Expression<bool>? isFavorite,
    Expression<bool>? isPublic,
    Expression<int>? viewsCount,
    Expression<int>? sharesCount,
    Expression<bool>? isDeleted,
    Expression<int>? deletedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (noteType != null) 'note_type': noteType,
      if (noteCategory != null) 'note_category': noteCategory,
      if (mood != null) 'mood': mood,
      if (inspiration != null) 'inspiration': inspiration,
      if (tags != null) 'tags': tags,
      if (relatedPoemIds != null) 'related_poem_ids': relatedPoemIds,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isPublic != null) 'is_public': isPublic,
      if (viewsCount != null) 'views_count': viewsCount,
      if (sharesCount != null) 'shares_count': sharesCount,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PoetryNotesCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? title,
      Value<String>? content,
      Value<String>? noteType,
      Value<String>? noteCategory,
      Value<String?>? mood,
      Value<String?>? inspiration,
      Value<String>? tags,
      Value<String>? relatedPoemIds,
      Value<bool>? isFavorite,
      Value<bool>? isPublic,
      Value<int>? viewsCount,
      Value<int>? sharesCount,
      Value<bool>? isDeleted,
      Value<int?>? deletedAt,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? version,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return PoetryNotesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      noteType: noteType ?? this.noteType,
      noteCategory: noteCategory ?? this.noteCategory,
      mood: mood ?? this.mood,
      inspiration: inspiration ?? this.inspiration,
      tags: tags ?? this.tags,
      relatedPoemIds: relatedPoemIds ?? this.relatedPoemIds,
      isFavorite: isFavorite ?? this.isFavorite,
      isPublic: isPublic ?? this.isPublic,
      viewsCount: viewsCount ?? this.viewsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (noteType.present) {
      map['note_type'] = Variable<String>(noteType.value);
    }
    if (noteCategory.present) {
      map['note_category'] = Variable<String>(noteCategory.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (inspiration.present) {
      map['inspiration'] = Variable<String>(inspiration.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (relatedPoemIds.present) {
      map['related_poem_ids'] = Variable<String>(relatedPoemIds.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isPublic.present) {
      map['is_public'] = Variable<bool>(isPublic.value);
    }
    if (viewsCount.present) {
      map['views_count'] = Variable<int>(viewsCount.value);
    }
    if (sharesCount.present) {
      map['shares_count'] = Variable<int>(sharesCount.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PoetryNotesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('noteType: $noteType, ')
          ..write('noteCategory: $noteCategory, ')
          ..write('mood: $mood, ')
          ..write('inspiration: $inspiration, ')
          ..write('tags: $tags, ')
          ..write('relatedPoemIds: $relatedPoemIds, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isPublic: $isPublic, ')
          ..write('viewsCount: $viewsCount, ')
          ..write('sharesCount: $sharesCount, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, CollectionEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        title,
        description,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        version,
        syncStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(Insertable<CollectionEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CollectionEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class CollectionEntity extends DataClass
    implements Insertable<CollectionEntity> {
  final String id;
  final String userId;
  final String title;
  final String description;
  final bool isDeleted;
  final int? deletedAt;
  final int createdAt;
  final int updatedAt;
  final int version;
  final String syncStatus;
  const CollectionEntity(
      {required this.id,
      required this.userId,
      required this.title,
      required this.description,
      required this.isDeleted,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt,
      required this.version,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['version'] = Variable<int>(version);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      description: Value(description),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      syncStatus: Value(syncStatus),
    );
  }

  factory CollectionEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'version': serializer.toJson<int>(version),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CollectionEntity copyWith(
          {String? id,
          String? userId,
          String? title,
          String? description,
          bool? isDeleted,
          Value<int?> deletedAt = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          int? version,
          String? syncStatus}) =>
      CollectionEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        description: description ?? this.description,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        version: version ?? this.version,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  CollectionEntity copyWithCompanion(CollectionsCompanion data) {
    return CollectionEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, title, description, isDeleted,
      deletedAt, createdAt, updatedAt, version, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.description == this.description &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.syncStatus == this.syncStatus);
}

class CollectionsCompanion extends UpdateCompanion<CollectionEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> description;
  final Value<bool> isDeleted;
  final Value<int?> deletedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> version;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectionsCompanion.insert({
    required String id,
    required String userId,
    required String title,
    this.description = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.version = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        title = Value(title),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CollectionEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<bool>? isDeleted,
    Expression<int>? deletedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? version,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? title,
      Value<String>? description,
      Value<bool>? isDeleted,
      Value<int?>? deletedAt,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? version,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return CollectionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CollectionPoemsTable extends CollectionPoems
    with TableInfo<$CollectionPoemsTable, CollectionPoemEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionPoemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionIdMeta =
      const VerificationMeta('collectionId');
  @override
  late final GeneratedColumn<String> collectionId = GeneratedColumn<String>(
      'collection_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES collections (id) ON DELETE CASCADE'));
  static const VerificationMeta _poemIdMeta = const VerificationMeta('poemId');
  @override
  late final GeneratedColumn<String> poemId = GeneratedColumn<String>(
      'poem_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES poems (id) ON DELETE CASCADE'));
  static const VerificationMeta _addedAtMeta =
      const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
      'added_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [collectionId, poemId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collection_poems';
  @override
  VerificationContext validateIntegrity(
      Insertable<CollectionPoemEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection_id')) {
      context.handle(
          _collectionIdMeta,
          collectionId.isAcceptableOrUnknown(
              data['collection_id']!, _collectionIdMeta));
    } else if (isInserting) {
      context.missing(_collectionIdMeta);
    }
    if (data.containsKey('poem_id')) {
      context.handle(_poemIdMeta,
          poemId.isAcceptableOrUnknown(data['poem_id']!, _poemIdMeta));
    } else if (isInserting) {
      context.missing(_poemIdMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta,
          addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collectionId, poemId};
  @override
  CollectionPoemEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionPoemEntity(
      collectionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}collection_id'])!,
      poemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_id'])!,
      addedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}added_at'])!,
    );
  }

  @override
  $CollectionPoemsTable createAlias(String alias) {
    return $CollectionPoemsTable(attachedDatabase, alias);
  }
}

class CollectionPoemEntity extends DataClass
    implements Insertable<CollectionPoemEntity> {
  final String collectionId;
  final String poemId;
  final int addedAt;
  const CollectionPoemEntity(
      {required this.collectionId,
      required this.poemId,
      required this.addedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection_id'] = Variable<String>(collectionId);
    map['poem_id'] = Variable<String>(poemId);
    map['added_at'] = Variable<int>(addedAt);
    return map;
  }

  CollectionPoemsCompanion toCompanion(bool nullToAbsent) {
    return CollectionPoemsCompanion(
      collectionId: Value(collectionId),
      poemId: Value(poemId),
      addedAt: Value(addedAt),
    );
  }

  factory CollectionPoemEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionPoemEntity(
      collectionId: serializer.fromJson<String>(json['collectionId']),
      poemId: serializer.fromJson<String>(json['poemId']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collectionId': serializer.toJson<String>(collectionId),
      'poemId': serializer.toJson<String>(poemId),
      'addedAt': serializer.toJson<int>(addedAt),
    };
  }

  CollectionPoemEntity copyWith(
          {String? collectionId, String? poemId, int? addedAt}) =>
      CollectionPoemEntity(
        collectionId: collectionId ?? this.collectionId,
        poemId: poemId ?? this.poemId,
        addedAt: addedAt ?? this.addedAt,
      );
  CollectionPoemEntity copyWithCompanion(CollectionPoemsCompanion data) {
    return CollectionPoemEntity(
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      poemId: data.poemId.present ? data.poemId.value : this.poemId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionPoemEntity(')
          ..write('collectionId: $collectionId, ')
          ..write('poemId: $poemId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collectionId, poemId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionPoemEntity &&
          other.collectionId == this.collectionId &&
          other.poemId == this.poemId &&
          other.addedAt == this.addedAt);
}

class CollectionPoemsCompanion extends UpdateCompanion<CollectionPoemEntity> {
  final Value<String> collectionId;
  final Value<String> poemId;
  final Value<int> addedAt;
  final Value<int> rowid;
  const CollectionPoemsCompanion({
    this.collectionId = const Value.absent(),
    this.poemId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectionPoemsCompanion.insert({
    required String collectionId,
    required String poemId,
    required int addedAt,
    this.rowid = const Value.absent(),
  })  : collectionId = Value(collectionId),
        poemId = Value(poemId),
        addedAt = Value(addedAt);
  static Insertable<CollectionPoemEntity> custom({
    Expression<String>? collectionId,
    Expression<String>? poemId,
    Expression<int>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collectionId != null) 'collection_id': collectionId,
      if (poemId != null) 'poem_id': poemId,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectionPoemsCompanion copyWith(
      {Value<String>? collectionId,
      Value<String>? poemId,
      Value<int>? addedAt,
      Value<int>? rowid}) {
    return CollectionPoemsCompanion(
      collectionId: collectionId ?? this.collectionId,
      poemId: poemId ?? this.poemId,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collectionId.present) {
      map['collection_id'] = Variable<String>(collectionId.value);
    }
    if (poemId.present) {
      map['poem_id'] = Variable<String>(poemId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionPoemsCompanion(')
          ..write('collectionId: $collectionId, ')
          ..write('poemId: $poemId, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftsTable extends Drafts with TableInfo<$DraftsTable, DraftEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _poemTypeMeta =
      const VerificationMeta('poemType');
  @override
  late final GeneratedColumn<String> poemType = GeneratedColumn<String>(
      'poem_type', aliasedName, false,
      check: () => poemType.isIn(['free', 'classical', 'prose']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('free'));
  static const VerificationMeta _mediaPathMeta =
      const VerificationMeta('mediaPath');
  @override
  late final GeneratedColumn<String> mediaPath = GeneratedColumn<String>(
      'media_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      check: () => syncStatus.isIn(
          ['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        title,
        content,
        poemType,
        mediaPath,
        createdAt,
        updatedAt,
        syncStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(Insertable<DraftEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    }
    if (data.containsKey('poem_type')) {
      context.handle(_poemTypeMeta,
          poemType.isAcceptableOrUnknown(data['poem_type']!, _poemTypeMeta));
    }
    if (data.containsKey('media_path')) {
      context.handle(_mediaPathMeta,
          mediaPath.isAcceptableOrUnknown(data['media_path']!, _mediaPathMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      poemType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poem_type'])!,
      mediaPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}media_path']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class DraftEntity extends DataClass implements Insertable<DraftEntity> {
  final String id;
  final String userId;
  final String title;
  final String content;

  /// free | classical | prose
  final String poemType;

  /// مسار ملف وسائط مرتبط بالمسودة (صوت/صورة) — لا ثنائيات في القاعدة
  final String? mediaPath;
  final int createdAt;
  final int updatedAt;
  final String syncStatus;
  const DraftEntity(
      {required this.id,
      required this.userId,
      required this.title,
      required this.content,
      required this.poemType,
      this.mediaPath,
      required this.createdAt,
      required this.updatedAt,
      required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['poem_type'] = Variable<String>(poemType);
    if (!nullToAbsent || mediaPath != null) {
      map['media_path'] = Variable<String>(mediaPath);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      content: Value(content),
      poemType: Value(poemType),
      mediaPath: mediaPath == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaPath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory DraftEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      poemType: serializer.fromJson<String>(json['poemType']),
      mediaPath: serializer.fromJson<String?>(json['mediaPath']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'poemType': serializer.toJson<String>(poemType),
      'mediaPath': serializer.toJson<String?>(mediaPath),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  DraftEntity copyWith(
          {String? id,
          String? userId,
          String? title,
          String? content,
          String? poemType,
          Value<String?> mediaPath = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          String? syncStatus}) =>
      DraftEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        content: content ?? this.content,
        poemType: poemType ?? this.poemType,
        mediaPath: mediaPath.present ? mediaPath.value : this.mediaPath,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  DraftEntity copyWithCompanion(DraftsCompanion data) {
    return DraftEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      poemType: data.poemType.present ? data.poemType.value : this.poemType,
      mediaPath: data.mediaPath.present ? data.mediaPath.value : this.mediaPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('poemType: $poemType, ')
          ..write('mediaPath: $mediaPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, title, content, poemType,
      mediaPath, createdAt, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.content == this.content &&
          other.poemType == this.poemType &&
          other.mediaPath == this.mediaPath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class DraftsCompanion extends UpdateCompanion<DraftEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> poemType;
  final Value<String?> mediaPath;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const DraftsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.poemType = const Value.absent(),
    this.mediaPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String id,
    required String userId,
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.poemType = const Value.absent(),
    this.mediaPath = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<DraftEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? poemType,
    Expression<String>? mediaPath,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (poemType != null) 'poem_type': poemType,
      if (mediaPath != null) 'media_path': mediaPath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? title,
      Value<String>? content,
      Value<String>? poemType,
      Value<String?>? mediaPath,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<String>? syncStatus,
      Value<int>? rowid}) {
    return DraftsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      poemType: poemType ?? this.poemType,
      mediaPath: mediaPath ?? this.mediaPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (poemType.present) {
      map['poem_type'] = Variable<String>(poemType.value);
    }
    if (mediaPath.present) {
      map['media_path'] = Variable<String>(mediaPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('poemType: $poemType, ')
          ..write('mediaPath: $mediaPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SearchHistoryTable extends SearchHistory
    with TableInfo<$SearchHistoryTable, SearchHistoryEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES users (id) ON DELETE CASCADE'));
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
      'query', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, userId, query, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_history';
  @override
  VerificationContext validateIntegrity(
      Insertable<SearchHistoryEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('query')) {
      context.handle(
          _queryMeta, query.isAcceptableOrUnknown(data['query']!, _queryMeta));
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SearchHistoryEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistoryEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      query: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}query'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SearchHistoryTable createAlias(String alias) {
    return $SearchHistoryTable(attachedDatabase, alias);
  }
}

class SearchHistoryEntity extends DataClass
    implements Insertable<SearchHistoryEntity> {
  final String id;
  final String userId;
  final String query;
  final int createdAt;
  const SearchHistoryEntity(
      {required this.id,
      required this.userId,
      required this.query,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['query'] = Variable<String>(query);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SearchHistoryCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoryCompanion(
      id: Value(id),
      userId: Value(userId),
      query: Value(query),
      createdAt: Value(createdAt),
    );
  }

  factory SearchHistoryEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistoryEntity(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      query: serializer.fromJson<String>(json['query']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'query': serializer.toJson<String>(query),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SearchHistoryEntity copyWith(
          {String? id, String? userId, String? query, int? createdAt}) =>
      SearchHistoryEntity(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        query: query ?? this.query,
        createdAt: createdAt ?? this.createdAt,
      );
  SearchHistoryEntity copyWithCompanion(SearchHistoryCompanion data) {
    return SearchHistoryEntity(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      query: data.query.present ? data.query.value : this.query,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryEntity(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('query: $query, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, query, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistoryEntity &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.query == this.query &&
          other.createdAt == this.createdAt);
}

class SearchHistoryCompanion extends UpdateCompanion<SearchHistoryEntity> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> query;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SearchHistoryCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.query = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchHistoryCompanion.insert({
    required String id,
    required String userId,
    required String query,
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        query = Value(query),
        createdAt = Value(createdAt);
  static Insertable<SearchHistoryEntity> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? query,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (query != null) 'query': query,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchHistoryCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? query,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return SearchHistoryCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      query: query ?? this.query,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('query: $query, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType =
      GeneratedColumn<String>('entity_type', aliasedName, false,
          check: () => entityType.isIn([
                'user',
                'poem',
                'poem_media',
                'comment',
                'like',
                'saved_poem',
                'share',
                'view',
                'follow',
                'notification',
                'poetry_note',
                'collection',
                'collection_poem',
                'draft',
                'settings',
                'session'
              ]),
          type: DriftSqlType.string,
          requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      check: () => operation.isIn(['create', 'update', 'delete']),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
      'priority', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(100));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      check: () =>
          ComparableExpr(retryCount).isBiggerOrEqual(const Constant(0)),
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      check: () =>
          status.isIn(['pending', 'running', 'done', 'failed', 'dead']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<int> sentAt = GeneratedColumn<int>(
      'sent_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lastAttemptAtMeta =
      const VerificationMeta('lastAttemptAt');
  @override
  late final GeneratedColumn<int> lastAttemptAt = GeneratedColumn<int>(
      'last_attempt_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityId,
        operation,
        payload,
        priority,
        createdAt,
        retryCount,
        lastError,
        status,
        sentAt,
        lastAttemptAt,
        userId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('sent_at')) {
      context.handle(_sentAtMeta,
          sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta));
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
          _lastAttemptAtMeta,
          lastAttemptAt.isAcceptableOrUnknown(
              data['last_attempt_at']!, _lastAttemptAtMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}priority'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      sentAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sent_at']),
      lastAttemptAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_attempt_at']),
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueItem extends DataClass implements Insertable<SyncQueueItem> {
  /// معرّف العملية UUID — يُعاد استخدامه عند إعادة المحاولة (idempotency)
  final String id;

  /// user | poem | poem_media | comment | like | saved_poem | share | view |
  /// follow | notification | poetry_note | collection | collection_poem |
  /// draft | settings | session
  final String entityType;

  /// معرّف الكيان المتأثر (UUID)
  final String entityId;

  /// create | update | delete
  final String operation;

  /// الحالة النهائية للصف بصيغة JSON — التطبيق مضمون لو نُفِّذت العملية
  final String payload;

  /// أولوية التنفيذ (SyncPriority) — الأصغر أولًا
  final int priority;
  final int createdAt;
  final int retryCount;
  final String? lastError;

  /// pending | running | done | failed | dead (نفاد المحاولات)
  final String status;

  /// وقت آخر إرسال ناجح (epoch ms UTC)
  final int? sentAt;

  /// وقت آخر محاولة إرسال (نجحت أو فشلت) — أساس التأخير الأُسّي
  final int? lastAttemptAt;

  /// هوية المستخدم الذي تنتمي إليه العملية (للفلترة عند تبديل الحساب)
  final String? userId;
  const SyncQueueItem(
      {required this.id,
      required this.entityType,
      required this.entityId,
      required this.operation,
      required this.payload,
      required this.priority,
      required this.createdAt,
      required this.retryCount,
      this.lastError,
      required this.status,
      this.sentAt,
      this.lastAttemptAt,
      this.userId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['priority'] = Variable<int>(priority);
    map['created_at'] = Variable<int>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<int>(sentAt);
    }
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<int>(lastAttemptAt);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payload: Value(payload),
      priority: Value(priority),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      status: Value(status),
      sentAt:
          sentAt == null && nullToAbsent ? const Value.absent() : Value(sentAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
    );
  }

  factory SyncQueueItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueItem(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      priority: serializer.fromJson<int>(json['priority']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      status: serializer.fromJson<String>(json['status']),
      sentAt: serializer.fromJson<int?>(json['sentAt']),
      lastAttemptAt: serializer.fromJson<int?>(json['lastAttemptAt']),
      userId: serializer.fromJson<String?>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'priority': serializer.toJson<int>(priority),
      'createdAt': serializer.toJson<int>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'status': serializer.toJson<String>(status),
      'sentAt': serializer.toJson<int?>(sentAt),
      'lastAttemptAt': serializer.toJson<int?>(lastAttemptAt),
      'userId': serializer.toJson<String?>(userId),
    };
  }

  SyncQueueItem copyWith(
          {String? id,
          String? entityType,
          String? entityId,
          String? operation,
          String? payload,
          int? priority,
          int? createdAt,
          int? retryCount,
          Value<String?> lastError = const Value.absent(),
          String? status,
          Value<int?> sentAt = const Value.absent(),
          Value<int?> lastAttemptAt = const Value.absent(),
          Value<String?> userId = const Value.absent()}) =>
      SyncQueueItem(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        operation: operation ?? this.operation,
        payload: payload ?? this.payload,
        priority: priority ?? this.priority,
        createdAt: createdAt ?? this.createdAt,
        retryCount: retryCount ?? this.retryCount,
        lastError: lastError.present ? lastError.value : this.lastError,
        status: status ?? this.status,
        sentAt: sentAt.present ? sentAt.value : this.sentAt,
        lastAttemptAt:
            lastAttemptAt.present ? lastAttemptAt.value : this.lastAttemptAt,
        userId: userId.present ? userId.value : this.userId,
      );
  SyncQueueItem copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueItem(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      priority: data.priority.present ? data.priority.value : this.priority,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      status: data.status.present ? data.status.value : this.status,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueItem(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('status: $status, ')
          ..write('sentAt: $sentAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      entityType,
      entityId,
      operation,
      payload,
      priority,
      createdAt,
      retryCount,
      lastError,
      status,
      sentAt,
      lastAttemptAt,
      userId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueItem &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.priority == this.priority &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.status == this.status &&
          other.sentAt == this.sentAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.userId == this.userId);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueItem> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payload;
  final Value<int> priority;
  final Value<int> createdAt;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<String> status;
  final Value<int?> sentAt;
  final Value<int?> lastAttemptAt;
  final Value<String?> userId;
  final Value<int> rowid;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.priority = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.status = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.userId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
    this.priority = const Value.absent(),
    required int createdAt,
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.status = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.userId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entityType = Value(entityType),
        entityId = Value(entityId),
        operation = Value(operation),
        payload = Value(payload),
        createdAt = Value(createdAt);
  static Insertable<SyncQueueItem> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<int>? priority,
    Expression<int>? createdAt,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<String>? status,
    Expression<int>? sentAt,
    Expression<int>? lastAttemptAt,
    Expression<String>? userId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (priority != null) 'priority': priority,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (status != null) 'status': status,
      if (sentAt != null) 'sent_at': sentAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (userId != null) 'user_id': userId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncQueueCompanion copyWith(
      {Value<String>? id,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? operation,
      Value<String>? payload,
      Value<int>? priority,
      Value<int>? createdAt,
      Value<int>? retryCount,
      Value<String?>? lastError,
      Value<String>? status,
      Value<int?>? sentAt,
      Value<int?>? lastAttemptAt,
      Value<String?>? userId,
      Value<int>? rowid}) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      status: status ?? this.status,
      sentAt: sentAt ?? this.sentAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      userId: userId ?? this.userId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<int>(sentAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<int>(lastAttemptAt.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('priority: $priority, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('status: $status, ')
          ..write('sentAt: $sentAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('userId: $userId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<int> lastSyncedAt = GeneratedColumn<int>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncCursorMeta =
      const VerificationMeta('lastSyncCursor');
  @override
  late final GeneratedColumn<String> lastSyncCursor = GeneratedColumn<String>(
      'last_sync_cursor', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncStatusMeta =
      const VerificationMeta('lastSyncStatus');
  @override
  late final GeneratedColumn<String> lastSyncStatus = GeneratedColumn<String>(
      'last_sync_status', aliasedName, false,
      check: () => lastSyncStatus.isIn(['never', 'ok', 'error']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('never'));
  static const VerificationMeta _lastErrorAtMeta =
      const VerificationMeta('lastErrorAt');
  @override
  late final GeneratedColumn<int> lastErrorAt = GeneratedColumn<int>(
      'last_error_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [entityType, lastSyncedAt, lastSyncCursor, lastSyncStatus, lastErrorAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMetadataEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('last_sync_cursor')) {
      context.handle(
          _lastSyncCursorMeta,
          lastSyncCursor.isAcceptableOrUnknown(
              data['last_sync_cursor']!, _lastSyncCursorMeta));
    }
    if (data.containsKey('last_sync_status')) {
      context.handle(
          _lastSyncStatusMeta,
          lastSyncStatus.isAcceptableOrUnknown(
              data['last_sync_status']!, _lastSyncStatusMeta));
    }
    if (data.containsKey('last_error_at')) {
      context.handle(
          _lastErrorAtMeta,
          lastErrorAt.isAcceptableOrUnknown(
              data['last_error_at']!, _lastErrorAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityType};
  @override
  SyncMetadataEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataEntity(
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      lastSyncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_synced_at']),
      lastSyncCursor: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_sync_cursor']),
      lastSyncStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_sync_status'])!,
      lastErrorAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_error_at']),
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataEntity extends DataClass
    implements Insertable<SyncMetadataEntity> {
  /// user | poem | comment | ... (اسم الكيان)
  final String entityType;

  /// آخر مزامنة ناجحة (epoch ms UTC)
  final int? lastSyncedAt;

  /// مؤشر آخر سحب (timestamp أو cursor string حسب المصدر)
  final String? lastSyncCursor;

  /// never | ok | error
  final String lastSyncStatus;
  final int? lastErrorAt;
  const SyncMetadataEntity(
      {required this.entityType,
      this.lastSyncedAt,
      this.lastSyncCursor,
      required this.lastSyncStatus,
      this.lastErrorAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_type'] = Variable<String>(entityType);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<int>(lastSyncedAt);
    }
    if (!nullToAbsent || lastSyncCursor != null) {
      map['last_sync_cursor'] = Variable<String>(lastSyncCursor);
    }
    map['last_sync_status'] = Variable<String>(lastSyncStatus);
    if (!nullToAbsent || lastErrorAt != null) {
      map['last_error_at'] = Variable<int>(lastErrorAt);
    }
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      entityType: Value(entityType),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      lastSyncCursor: lastSyncCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncCursor),
      lastSyncStatus: Value(lastSyncStatus),
      lastErrorAt: lastErrorAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorAt),
    );
  }

  factory SyncMetadataEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataEntity(
      entityType: serializer.fromJson<String>(json['entityType']),
      lastSyncedAt: serializer.fromJson<int?>(json['lastSyncedAt']),
      lastSyncCursor: serializer.fromJson<String?>(json['lastSyncCursor']),
      lastSyncStatus: serializer.fromJson<String>(json['lastSyncStatus']),
      lastErrorAt: serializer.fromJson<int?>(json['lastErrorAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityType': serializer.toJson<String>(entityType),
      'lastSyncedAt': serializer.toJson<int?>(lastSyncedAt),
      'lastSyncCursor': serializer.toJson<String?>(lastSyncCursor),
      'lastSyncStatus': serializer.toJson<String>(lastSyncStatus),
      'lastErrorAt': serializer.toJson<int?>(lastErrorAt),
    };
  }

  SyncMetadataEntity copyWith(
          {String? entityType,
          Value<int?> lastSyncedAt = const Value.absent(),
          Value<String?> lastSyncCursor = const Value.absent(),
          String? lastSyncStatus,
          Value<int?> lastErrorAt = const Value.absent()}) =>
      SyncMetadataEntity(
        entityType: entityType ?? this.entityType,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
        lastSyncCursor:
            lastSyncCursor.present ? lastSyncCursor.value : this.lastSyncCursor,
        lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
        lastErrorAt: lastErrorAt.present ? lastErrorAt.value : this.lastErrorAt,
      );
  SyncMetadataEntity copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataEntity(
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      lastSyncCursor: data.lastSyncCursor.present
          ? data.lastSyncCursor.value
          : this.lastSyncCursor,
      lastSyncStatus: data.lastSyncStatus.present
          ? data.lastSyncStatus.value
          : this.lastSyncStatus,
      lastErrorAt:
          data.lastErrorAt.present ? data.lastErrorAt.value : this.lastErrorAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataEntity(')
          ..write('entityType: $entityType, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastSyncCursor: $lastSyncCursor, ')
          ..write('lastSyncStatus: $lastSyncStatus, ')
          ..write('lastErrorAt: $lastErrorAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      entityType, lastSyncedAt, lastSyncCursor, lastSyncStatus, lastErrorAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataEntity &&
          other.entityType == this.entityType &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.lastSyncCursor == this.lastSyncCursor &&
          other.lastSyncStatus == this.lastSyncStatus &&
          other.lastErrorAt == this.lastErrorAt);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataEntity> {
  final Value<String> entityType;
  final Value<int?> lastSyncedAt;
  final Value<String?> lastSyncCursor;
  final Value<String> lastSyncStatus;
  final Value<int?> lastErrorAt;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.entityType = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastSyncCursor = const Value.absent(),
    this.lastSyncStatus = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String entityType,
    this.lastSyncedAt = const Value.absent(),
    this.lastSyncCursor = const Value.absent(),
    this.lastSyncStatus = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entityType = Value(entityType);
  static Insertable<SyncMetadataEntity> custom({
    Expression<String>? entityType,
    Expression<int>? lastSyncedAt,
    Expression<String>? lastSyncCursor,
    Expression<String>? lastSyncStatus,
    Expression<int>? lastErrorAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityType != null) 'entity_type': entityType,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (lastSyncCursor != null) 'last_sync_cursor': lastSyncCursor,
      if (lastSyncStatus != null) 'last_sync_status': lastSyncStatus,
      if (lastErrorAt != null) 'last_error_at': lastErrorAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataCompanion copyWith(
      {Value<String>? entityType,
      Value<int?>? lastSyncedAt,
      Value<String?>? lastSyncCursor,
      Value<String>? lastSyncStatus,
      Value<int?>? lastErrorAt,
      Value<int>? rowid}) {
    return SyncMetadataCompanion(
      entityType: entityType ?? this.entityType,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastSyncCursor: lastSyncCursor ?? this.lastSyncCursor,
      lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
      lastErrorAt: lastErrorAt ?? this.lastErrorAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<int>(lastSyncedAt.value);
    }
    if (lastSyncCursor.present) {
      map['last_sync_cursor'] = Variable<String>(lastSyncCursor.value);
    }
    if (lastSyncStatus.present) {
      map['last_sync_status'] = Variable<String>(lastSyncStatus.value);
    }
    if (lastErrorAt.present) {
      map['last_error_at'] = Variable<int>(lastErrorAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('entityType: $entityType, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastSyncCursor: $lastSyncCursor, ')
          ..write('lastSyncStatus: $lastSyncStatus, ')
          ..write('lastErrorAt: $lastErrorAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncConflictsTable extends SyncConflicts
    with TableInfo<$SyncConflictsTable, SyncConflictEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localPayloadMeta =
      const VerificationMeta('localPayload');
  @override
  late final GeneratedColumn<String> localPayload = GeneratedColumn<String>(
      'local_payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _remotePayloadMeta =
      const VerificationMeta('remotePayload');
  @override
  late final GeneratedColumn<String> remotePayload = GeneratedColumn<String>(
      'remote_payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detectedAtMeta =
      const VerificationMeta('detectedAt');
  @override
  late final GeneratedColumn<int> detectedAt = GeneratedColumn<int>(
      'detected_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _resolutionMeta =
      const VerificationMeta('resolution');
  @override
  late final GeneratedColumn<String> resolution = GeneratedColumn<String>(
      'resolution', aliasedName, false,
      check: () => resolution.isIn(['pending', 'local', 'remote', 'merged']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _resolvedAtMeta =
      const VerificationMeta('resolvedAt');
  @override
  late final GeneratedColumn<int> resolvedAt = GeneratedColumn<int>(
      'resolved_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityId,
        localPayload,
        remotePayload,
        detectedAt,
        resolution,
        resolvedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_conflicts';
  @override
  VerificationContext validateIntegrity(Insertable<SyncConflictEntity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('local_payload')) {
      context.handle(
          _localPayloadMeta,
          localPayload.isAcceptableOrUnknown(
              data['local_payload']!, _localPayloadMeta));
    } else if (isInserting) {
      context.missing(_localPayloadMeta);
    }
    if (data.containsKey('remote_payload')) {
      context.handle(
          _remotePayloadMeta,
          remotePayload.isAcceptableOrUnknown(
              data['remote_payload']!, _remotePayloadMeta));
    } else if (isInserting) {
      context.missing(_remotePayloadMeta);
    }
    if (data.containsKey('detected_at')) {
      context.handle(
          _detectedAtMeta,
          detectedAt.isAcceptableOrUnknown(
              data['detected_at']!, _detectedAtMeta));
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('resolution')) {
      context.handle(
          _resolutionMeta,
          resolution.isAcceptableOrUnknown(
              data['resolution']!, _resolutionMeta));
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
          _resolvedAtMeta,
          resolvedAt.isAcceptableOrUnknown(
              data['resolved_at']!, _resolvedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncConflictEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncConflictEntity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      localPayload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_payload'])!,
      remotePayload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_payload'])!,
      detectedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}detected_at'])!,
      resolution: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}resolution'])!,
      resolvedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}resolved_at']),
    );
  }

  @override
  $SyncConflictsTable createAlias(String alias) {
    return $SyncConflictsTable(attachedDatabase, alias);
  }
}

class SyncConflictEntity extends DataClass
    implements Insertable<SyncConflictEntity> {
  final String id;
  final String entityType;
  final String entityId;

  /// الحالة المحلية وقت الاكتشاف (JSON)
  final String localPayload;

  /// الحالة السحابية وقت الاكتشاف (JSON)
  final String remotePayload;
  final int detectedAt;

  /// pending | local | remote | merged
  final String resolution;
  final int? resolvedAt;
  const SyncConflictEntity(
      {required this.id,
      required this.entityType,
      required this.entityId,
      required this.localPayload,
      required this.remotePayload,
      required this.detectedAt,
      required this.resolution,
      this.resolvedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['local_payload'] = Variable<String>(localPayload);
    map['remote_payload'] = Variable<String>(remotePayload);
    map['detected_at'] = Variable<int>(detectedAt);
    map['resolution'] = Variable<String>(resolution);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<int>(resolvedAt);
    }
    return map;
  }

  SyncConflictsCompanion toCompanion(bool nullToAbsent) {
    return SyncConflictsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      localPayload: Value(localPayload),
      remotePayload: Value(remotePayload),
      detectedAt: Value(detectedAt),
      resolution: Value(resolution),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory SyncConflictEntity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncConflictEntity(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      localPayload: serializer.fromJson<String>(json['localPayload']),
      remotePayload: serializer.fromJson<String>(json['remotePayload']),
      detectedAt: serializer.fromJson<int>(json['detectedAt']),
      resolution: serializer.fromJson<String>(json['resolution']),
      resolvedAt: serializer.fromJson<int?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'localPayload': serializer.toJson<String>(localPayload),
      'remotePayload': serializer.toJson<String>(remotePayload),
      'detectedAt': serializer.toJson<int>(detectedAt),
      'resolution': serializer.toJson<String>(resolution),
      'resolvedAt': serializer.toJson<int?>(resolvedAt),
    };
  }

  SyncConflictEntity copyWith(
          {String? id,
          String? entityType,
          String? entityId,
          String? localPayload,
          String? remotePayload,
          int? detectedAt,
          String? resolution,
          Value<int?> resolvedAt = const Value.absent()}) =>
      SyncConflictEntity(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        localPayload: localPayload ?? this.localPayload,
        remotePayload: remotePayload ?? this.remotePayload,
        detectedAt: detectedAt ?? this.detectedAt,
        resolution: resolution ?? this.resolution,
        resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
      );
  SyncConflictEntity copyWithCompanion(SyncConflictsCompanion data) {
    return SyncConflictEntity(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      localPayload: data.localPayload.present
          ? data.localPayload.value
          : this.localPayload,
      remotePayload: data.remotePayload.present
          ? data.remotePayload.value
          : this.remotePayload,
      detectedAt:
          data.detectedAt.present ? data.detectedAt.value : this.detectedAt,
      resolution:
          data.resolution.present ? data.resolution.value : this.resolution,
      resolvedAt:
          data.resolvedAt.present ? data.resolvedAt.value : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictEntity(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('localPayload: $localPayload, ')
          ..write('remotePayload: $remotePayload, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('resolution: $resolution, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entityType, entityId, localPayload,
      remotePayload, detectedAt, resolution, resolvedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncConflictEntity &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.localPayload == this.localPayload &&
          other.remotePayload == this.remotePayload &&
          other.detectedAt == this.detectedAt &&
          other.resolution == this.resolution &&
          other.resolvedAt == this.resolvedAt);
}

class SyncConflictsCompanion extends UpdateCompanion<SyncConflictEntity> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> localPayload;
  final Value<String> remotePayload;
  final Value<int> detectedAt;
  final Value<String> resolution;
  final Value<int?> resolvedAt;
  final Value<int> rowid;
  const SyncConflictsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.localPayload = const Value.absent(),
    this.remotePayload = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.resolution = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncConflictsCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String localPayload,
    required String remotePayload,
    required int detectedAt,
    this.resolution = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entityType = Value(entityType),
        entityId = Value(entityId),
        localPayload = Value(localPayload),
        remotePayload = Value(remotePayload),
        detectedAt = Value(detectedAt);
  static Insertable<SyncConflictEntity> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? localPayload,
    Expression<String>? remotePayload,
    Expression<int>? detectedAt,
    Expression<String>? resolution,
    Expression<int>? resolvedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (localPayload != null) 'local_payload': localPayload,
      if (remotePayload != null) 'remote_payload': remotePayload,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (resolution != null) 'resolution': resolution,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncConflictsCompanion copyWith(
      {Value<String>? id,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? localPayload,
      Value<String>? remotePayload,
      Value<int>? detectedAt,
      Value<String>? resolution,
      Value<int?>? resolvedAt,
      Value<int>? rowid}) {
    return SyncConflictsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      localPayload: localPayload ?? this.localPayload,
      remotePayload: remotePayload ?? this.remotePayload,
      detectedAt: detectedAt ?? this.detectedAt,
      resolution: resolution ?? this.resolution,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (localPayload.present) {
      map['local_payload'] = Variable<String>(localPayload.value);
    }
    if (remotePayload.present) {
      map['remote_payload'] = Variable<String>(remotePayload.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<int>(detectedAt.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(resolution.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<int>(resolvedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('localPayload: $localPayload, ')
          ..write('remotePayload: $remotePayload, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('resolution: $resolution, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MigrationLogTable extends MigrationLog
    with TableInfo<$MigrationLogTable, MigrationLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MigrationLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      check: () => source.isIn(['hive', 'firebase']),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      check: () => status.isIn(['pending', 'migrated', 'failed', 'skipped']),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
      'error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _migratedAtMeta =
      const VerificationMeta('migratedAt');
  @override
  late final GeneratedColumn<int> migratedAt = GeneratedColumn<int>(
      'migrated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, source, entityType, entityId, status, error, migratedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'migration_log';
  @override
  VerificationContext validateIntegrity(Insertable<MigrationLogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('error')) {
      context.handle(
          _errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('migrated_at')) {
      context.handle(
          _migratedAtMeta,
          migratedAt.isAcceptableOrUnknown(
              data['migrated_at']!, _migratedAtMeta));
    } else if (isInserting) {
      context.missing(_migratedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MigrationLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MigrationLogEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      error: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error']),
      migratedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}migrated_at'])!,
    );
  }

  @override
  $MigrationLogTable createAlias(String alias) {
    return $MigrationLogTable(attachedDatabase, alias);
  }
}

class MigrationLogEntry extends DataClass
    implements Insertable<MigrationLogEntry> {
  /// ترقيم داخلي فقط (لا يُستخدم كمعرف مشترك بين القاعدتين)
  final int id;

  /// hive | firebase
  final String source;

  /// مجموعة المصدر: cached_poems | pending_likes | recent_searches | ...
  final String entityType;

  /// معرّف الصف الأصلي (إن وُجد) — لمنع التكرار عند إعادة الترحيل
  final String? entityId;

  /// pending | migrated | failed | skipped
  final String status;
  final String? error;
  final int migratedAt;
  const MigrationLogEntry(
      {required this.id,
      required this.source,
      required this.entityType,
      this.entityId,
      required this.status,
      this.error,
      required this.migratedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<String>(source);
    map['entity_type'] = Variable<String>(entityType);
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<String>(entityId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['migrated_at'] = Variable<int>(migratedAt);
    return map;
  }

  MigrationLogCompanion toCompanion(bool nullToAbsent) {
    return MigrationLogCompanion(
      id: Value(id),
      source: Value(source),
      entityType: Value(entityType),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      status: Value(status),
      error:
          error == null && nullToAbsent ? const Value.absent() : Value(error),
      migratedAt: Value(migratedAt),
    );
  }

  factory MigrationLogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MigrationLogEntry(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String?>(json['entityId']),
      status: serializer.fromJson<String>(json['status']),
      error: serializer.fromJson<String?>(json['error']),
      migratedAt: serializer.fromJson<int>(json['migratedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(source),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String?>(entityId),
      'status': serializer.toJson<String>(status),
      'error': serializer.toJson<String?>(error),
      'migratedAt': serializer.toJson<int>(migratedAt),
    };
  }

  MigrationLogEntry copyWith(
          {int? id,
          String? source,
          String? entityType,
          Value<String?> entityId = const Value.absent(),
          String? status,
          Value<String?> error = const Value.absent(),
          int? migratedAt}) =>
      MigrationLogEntry(
        id: id ?? this.id,
        source: source ?? this.source,
        entityType: entityType ?? this.entityType,
        entityId: entityId.present ? entityId.value : this.entityId,
        status: status ?? this.status,
        error: error.present ? error.value : this.error,
        migratedAt: migratedAt ?? this.migratedAt,
      );
  MigrationLogEntry copyWithCompanion(MigrationLogCompanion data) {
    return MigrationLogEntry(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      status: data.status.present ? data.status.value : this.status,
      error: data.error.present ? data.error.value : this.error,
      migratedAt:
          data.migratedAt.present ? data.migratedAt.value : this.migratedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MigrationLogEntry(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('migratedAt: $migratedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, source, entityType, entityId, status, error, migratedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MigrationLogEntry &&
          other.id == this.id &&
          other.source == this.source &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.status == this.status &&
          other.error == this.error &&
          other.migratedAt == this.migratedAt);
}

class MigrationLogCompanion extends UpdateCompanion<MigrationLogEntry> {
  final Value<int> id;
  final Value<String> source;
  final Value<String> entityType;
  final Value<String?> entityId;
  final Value<String> status;
  final Value<String?> error;
  final Value<int> migratedAt;
  const MigrationLogCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.status = const Value.absent(),
    this.error = const Value.absent(),
    this.migratedAt = const Value.absent(),
  });
  MigrationLogCompanion.insert({
    this.id = const Value.absent(),
    required String source,
    required String entityType,
    this.entityId = const Value.absent(),
    this.status = const Value.absent(),
    this.error = const Value.absent(),
    required int migratedAt,
  })  : source = Value(source),
        entityType = Value(entityType),
        migratedAt = Value(migratedAt);
  static Insertable<MigrationLogEntry> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? status,
    Expression<String>? error,
    Expression<int>? migratedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (status != null) 'status': status,
      if (error != null) 'error': error,
      if (migratedAt != null) 'migrated_at': migratedAt,
    });
  }

  MigrationLogCompanion copyWith(
      {Value<int>? id,
      Value<String>? source,
      Value<String>? entityType,
      Value<String?>? entityId,
      Value<String>? status,
      Value<String?>? error,
      Value<int>? migratedAt}) {
    return MigrationLogCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      status: status ?? this.status,
      error: error ?? this.error,
      migratedAt: migratedAt ?? this.migratedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (migratedAt.present) {
      map['migrated_at'] = Variable<int>(migratedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MigrationLogCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('migratedAt: $migratedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $LocalSessionsTable localSessions = $LocalSessionsTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $PoemsTable poems = $PoemsTable(this);
  late final $PoemMediaTable poemMedia = $PoemMediaTable(this);
  late final $CommentsTable comments = $CommentsTable(this);
  late final $CommentLikesTable commentLikes = $CommentLikesTable(this);
  late final $LikesTable likes = $LikesTable(this);
  late final $SavedPoemsTable savedPoems = $SavedPoemsTable(this);
  late final $SharesTable shares = $SharesTable(this);
  late final $ViewsTable views = $ViewsTable(this);
  late final $FollowsTable follows = $FollowsTable(this);
  late final $NotificationsTable notifications = $NotificationsTable(this);
  late final $PoetryNotesTable poetryNotes = $PoetryNotesTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $CollectionPoemsTable collectionPoems =
      $CollectionPoemsTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final $SearchHistoryTable searchHistory = $SearchHistoryTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  late final $SyncConflictsTable syncConflicts = $SyncConflictsTable(this);
  late final $MigrationLogTable migrationLog = $MigrationLogTable(this);
  late final Index idxUsersUsername = Index('idx_users_username',
      'CREATE INDEX idx_users_username ON users (username)');
  late final Index idxUsersSyncStatus = Index('idx_users_sync_status',
      'CREATE INDEX idx_users_sync_status ON users (sync_status)');
  late final Index idxPoemsPoetCreated = Index('idx_poems_poet_created',
      'CREATE INDEX idx_poems_poet_created ON poems (poet_id, created_at)');
  late final Index idxPoemsCreated = Index('idx_poems_created',
      'CREATE INDEX idx_poems_created ON poems (created_at)');
  late final Index idxPoemsType = Index(
      'idx_poems_type', 'CREATE INDEX idx_poems_type ON poems (poem_type)');
  late final Index idxPoemsTitle =
      Index('idx_poems_title', 'CREATE INDEX idx_poems_title ON poems (title)');
  late final Index idxPoemsSyncStatus = Index('idx_poems_sync_status',
      'CREATE INDEX idx_poems_sync_status ON poems (sync_status)');
  late final Index idxPoemMediaPoem = Index('idx_poem_media_poem',
      'CREATE INDEX idx_poem_media_poem ON poem_media (poem_id)');
  late final Index idxPoemMediaUpload = Index('idx_poem_media_upload',
      'CREATE INDEX idx_poem_media_upload ON poem_media (upload_status)');
  late final Index idxPoemMediaHash = Index('idx_poem_media_hash',
      'CREATE INDEX idx_poem_media_hash ON poem_media (content_hash)');
  late final Index idxCommentsPoemCreated = Index('idx_comments_poem_created',
      'CREATE INDEX idx_comments_poem_created ON comments (poem_id, created_at)');
  late final Index idxCommentsUser = Index('idx_comments_user',
      'CREATE INDEX idx_comments_user ON comments (user_id)');
  late final Index idxCommentsParent = Index('idx_comments_parent',
      'CREATE INDEX idx_comments_parent ON comments (parent_comment_id)');
  late final Index idxCommentLikesComment = Index('idx_comment_likes_comment',
      'CREATE INDEX idx_comment_likes_comment ON comment_likes (comment_id)');
  late final Index idxLikesPoem =
      Index('idx_likes_poem', 'CREATE INDEX idx_likes_poem ON likes (poem_id)');
  late final Index idxLikesUser =
      Index('idx_likes_user', 'CREATE INDEX idx_likes_user ON likes (user_id)');
  late final Index idxLikesUserPoem = Index('idx_likes_user_poem',
      'CREATE INDEX idx_likes_user_poem ON likes (user_id, poem_id)');
  late final Index idxSavedUser = Index(
      'idx_saved_user', 'CREATE INDEX idx_saved_user ON saved_poems (user_id)');
  late final Index idxSavedPoem = Index(
      'idx_saved_poem', 'CREATE INDEX idx_saved_poem ON saved_poems (poem_id)');
  late final Index idxSavedUserPoem = Index('idx_saved_user_poem',
      'CREATE INDEX idx_saved_user_poem ON saved_poems (user_id, poem_id)');
  late final Index idxSharesPoem = Index(
      'idx_shares_poem', 'CREATE INDEX idx_shares_poem ON shares (poem_id)');
  late final Index idxSharesUserPoem = Index('idx_shares_user_poem',
      'CREATE INDEX idx_shares_user_poem ON shares (user_id, poem_id)');
  late final Index idxViewsPoem =
      Index('idx_views_poem', 'CREATE INDEX idx_views_poem ON views (poem_id)');
  late final Index idxViewsUserPoem = Index('idx_views_user_poem',
      'CREATE INDEX idx_views_user_poem ON views (user_id, poem_id)');
  late final Index idxFollowsFollower = Index('idx_follows_follower',
      'CREATE INDEX idx_follows_follower ON follows (follower_id)');
  late final Index idxFollowsFollowing = Index('idx_follows_following',
      'CREATE INDEX idx_follows_following ON follows (following_id)');
  late final Index idxFollowsPair = Index('idx_follows_pair',
      'CREATE INDEX idx_follows_pair ON follows (follower_id, following_id)');
  late final Index idxNotificationsRecipient = Index(
      'idx_notifications_recipient',
      'CREATE INDEX idx_notifications_recipient ON notifications (recipient_id, is_read, created_at)');
  late final Index idxNotificationsReference = Index(
      'idx_notifications_reference',
      'CREATE INDEX idx_notifications_reference ON notifications (reference_id)');
  late final Index idxNotesUserUpdated = Index('idx_notes_user_updated',
      'CREATE INDEX idx_notes_user_updated ON poetry_notes (user_id, updated_at)');
  late final Index idxNotesType = Index('idx_notes_type',
      'CREATE INDEX idx_notes_type ON poetry_notes (note_type)');
  late final Index idxNotesCategory = Index('idx_notes_category',
      'CREATE INDEX idx_notes_category ON poetry_notes (note_category)');
  late final Index idxNotesFavorite = Index('idx_notes_favorite',
      'CREATE INDEX idx_notes_favorite ON poetry_notes (user_id, is_favorite)');
  late final Index idxCollectionsUser = Index('idx_collections_user',
      'CREATE INDEX idx_collections_user ON collections (user_id, updated_at)');
  late final Index idxCollectionPoemsPoem = Index('idx_collection_poems_poem',
      'CREATE INDEX idx_collection_poems_poem ON collection_poems (poem_id)');
  late final Index idxDraftsUserUpdated = Index('idx_drafts_user_updated',
      'CREATE INDEX idx_drafts_user_updated ON drafts (user_id, updated_at)');
  late final Index idxSearchHistoryUser = Index('idx_search_history_user',
      'CREATE INDEX idx_search_history_user ON search_history (user_id, created_at)');
  late final Index idxSyncQueueStatusPriority = Index(
      'idx_sync_queue_status_priority',
      'CREATE INDEX idx_sync_queue_status_priority ON sync_queue (status, priority, created_at)');
  late final Index idxSyncQueueEntity = Index('idx_sync_queue_entity',
      'CREATE INDEX idx_sync_queue_entity ON sync_queue (entity_type, entity_id)');
  late final Index idxConflictsEntity = Index('idx_conflicts_entity',
      'CREATE INDEX idx_conflicts_entity ON sync_conflicts (entity_type, entity_id)');
  late final Index idxConflictsResolution = Index('idx_conflicts_resolution',
      'CREATE INDEX idx_conflicts_resolution ON sync_conflicts (resolution)');
  late final Index idxMigrationLogStatus = Index('idx_migration_log_status',
      'CREATE INDEX idx_migration_log_status ON migration_log (source, status)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        users,
        localSessions,
        userSettings,
        poems,
        poemMedia,
        comments,
        commentLikes,
        likes,
        savedPoems,
        shares,
        views,
        follows,
        notifications,
        poetryNotes,
        collections,
        collectionPoems,
        drafts,
        searchHistory,
        syncQueue,
        syncMetadata,
        syncConflicts,
        migrationLog,
        idxUsersUsername,
        idxUsersSyncStatus,
        idxPoemsPoetCreated,
        idxPoemsCreated,
        idxPoemsType,
        idxPoemsTitle,
        idxPoemsSyncStatus,
        idxPoemMediaPoem,
        idxPoemMediaUpload,
        idxPoemMediaHash,
        idxCommentsPoemCreated,
        idxCommentsUser,
        idxCommentsParent,
        idxCommentLikesComment,
        idxLikesPoem,
        idxLikesUser,
        idxLikesUserPoem,
        idxSavedUser,
        idxSavedPoem,
        idxSavedUserPoem,
        idxSharesPoem,
        idxSharesUserPoem,
        idxViewsPoem,
        idxViewsUserPoem,
        idxFollowsFollower,
        idxFollowsFollowing,
        idxFollowsPair,
        idxNotificationsRecipient,
        idxNotificationsReference,
        idxNotesUserUpdated,
        idxNotesType,
        idxNotesCategory,
        idxNotesFavorite,
        idxCollectionsUser,
        idxCollectionPoemsPoem,
        idxDraftsUserUpdated,
        idxSearchHistoryUser,
        idxSyncQueueStatusPriority,
        idxSyncQueueEntity,
        idxConflictsEntity,
        idxConflictsResolution,
        idxMigrationLogStatus
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('local_sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('user_settings', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('poems',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('poem_media', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('poems',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('comments', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('comments',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('comment_likes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('poems',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('likes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('poems',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('saved_poems', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('poems',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('shares', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('poems',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('views', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('notifications', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('poetry_notes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('collections', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('collections',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('collection_poems', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('poems',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('collection_poems', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('drafts', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('users',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('search_history', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  Value<String?> username,
  Value<String> name,
  Value<String> email,
  Value<String> avatar,
  Value<String?> profileImage,
  Value<String> userType,
  Value<String> bio,
  Value<String> country,
  Value<String> poeticSchools,
  Value<String?> awards,
  Value<int?> joinedAt,
  Value<int> followersCount,
  Value<int> followingCount,
  Value<int> poemsCount,
  Value<bool> isActive,
  Value<bool> isGuest,
  required int createdAt,
  required int updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String?> username,
  Value<String> name,
  Value<String> email,
  Value<String> avatar,
  Value<String?> profileImage,
  Value<String> userType,
  Value<String> bio,
  Value<String> country,
  Value<String> poeticSchools,
  Value<String?> awards,
  Value<int?> joinedAt,
  Value<int> followersCount,
  Value<int> followingCount,
  Value<int> poemsCount,
  Value<bool> isActive,
  Value<bool> isGuest,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  Value<int> rowid,
});

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, UserEntity> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LocalSessionsTable, List<LocalSessionEntity>>
      _localSessionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.localSessions,
              aliasName:
                  $_aliasNameGenerator(db.users.id, db.localSessions.userId));

  $$LocalSessionsTableProcessedTableManager get localSessionsRefs {
    final manager = $$LocalSessionsTableTableManager($_db, $_db.localSessions)
        .filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$UserSettingsTable, List<UserSettingEntity>>
      _userSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.userSettings,
          aliasName: $_aliasNameGenerator(db.users.id, db.userSettings.userId));

  $$UserSettingsTableProcessedTableManager get userSettingsRefs {
    final manager = $$UserSettingsTableTableManager($_db, $_db.userSettings)
        .filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_userSettingsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$NotificationsTable, List<NotificationEntity>>
      _notificationsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.notifications,
              aliasName: $_aliasNameGenerator(
                  db.users.id, db.notifications.recipientId));

  $$NotificationsTableProcessedTableManager get notificationsRefs {
    final manager = $$NotificationsTableTableManager($_db, $_db.notifications)
        .filter((f) => f.recipientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notificationsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PoetryNotesTable, List<PoetryNoteEntity>>
      _poetryNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.poetryNotes,
          aliasName: $_aliasNameGenerator(db.users.id, db.poetryNotes.userId));

  $$PoetryNotesTableProcessedTableManager get poetryNotesRefs {
    final manager = $$PoetryNotesTableTableManager($_db, $_db.poetryNotes)
        .filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_poetryNotesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CollectionsTable, List<CollectionEntity>>
      _collectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.collections,
          aliasName: $_aliasNameGenerator(db.users.id, db.collections.userId));

  $$CollectionsTableProcessedTableManager get collectionsRefs {
    final manager = $$CollectionsTableTableManager($_db, $_db.collections)
        .filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_collectionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DraftsTable, List<DraftEntity>> _draftsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.drafts,
          aliasName: $_aliasNameGenerator(db.users.id, db.drafts.userId));

  $$DraftsTableProcessedTableManager get draftsRefs {
    final manager = $$DraftsTableTableManager($_db, $_db.drafts)
        .filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_draftsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SearchHistoryTable, List<SearchHistoryEntity>>
      _searchHistoryRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.searchHistory,
              aliasName:
                  $_aliasNameGenerator(db.users.id, db.searchHistory.userId));

  $$SearchHistoryTableProcessedTableManager get searchHistoryRefs {
    final manager = $$SearchHistoryTableTableManager($_db, $_db.searchHistory)
        .filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_searchHistoryRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get username => $composableBuilder(
      column: $table.username, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileImage => $composableBuilder(
      column: $table.profileImage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userType => $composableBuilder(
      column: $table.userType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poeticSchools => $composableBuilder(
      column: $table.poeticSchools, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get awards => $composableBuilder(
      column: $table.awards, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get followersCount => $composableBuilder(
      column: $table.followersCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get followingCount => $composableBuilder(
      column: $table.followingCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get poemsCount => $composableBuilder(
      column: $table.poemsCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> localSessionsRefs(
      Expression<bool> Function($$LocalSessionsTableFilterComposer f) f) {
    final $$LocalSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.localSessions,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalSessionsTableFilterComposer(
              $db: $db,
              $table: $db.localSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> userSettingsRefs(
      Expression<bool> Function($$UserSettingsTableFilterComposer f) f) {
    final $$UserSettingsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.userSettings,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserSettingsTableFilterComposer(
              $db: $db,
              $table: $db.userSettings,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> notificationsRefs(
      Expression<bool> Function($$NotificationsTableFilterComposer f) f) {
    final $$NotificationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.notifications,
        getReferencedColumn: (t) => t.recipientId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$NotificationsTableFilterComposer(
              $db: $db,
              $table: $db.notifications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> poetryNotesRefs(
      Expression<bool> Function($$PoetryNotesTableFilterComposer f) f) {
    final $$PoetryNotesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.poetryNotes,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoetryNotesTableFilterComposer(
              $db: $db,
              $table: $db.poetryNotes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> collectionsRefs(
      Expression<bool> Function($$CollectionsTableFilterComposer f) f) {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableFilterComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> draftsRefs(
      Expression<bool> Function($$DraftsTableFilterComposer f) f) {
    final $$DraftsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.drafts,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DraftsTableFilterComposer(
              $db: $db,
              $table: $db.drafts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> searchHistoryRefs(
      Expression<bool> Function($$SearchHistoryTableFilterComposer f) f) {
    final $$SearchHistoryTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.searchHistory,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SearchHistoryTableFilterComposer(
              $db: $db,
              $table: $db.searchHistory,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get username => $composableBuilder(
      column: $table.username, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileImage => $composableBuilder(
      column: $table.profileImage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userType => $composableBuilder(
      column: $table.userType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poeticSchools => $composableBuilder(
      column: $table.poeticSchools,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get awards => $composableBuilder(
      column: $table.awards, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get followersCount => $composableBuilder(
      column: $table.followersCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get followingCount => $composableBuilder(
      column: $table.followingCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get poemsCount => $composableBuilder(
      column: $table.poemsCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<String> get profileImage => $composableBuilder(
      column: $table.profileImage, builder: (column) => column);

  GeneratedColumn<String> get userType =>
      $composableBuilder(column: $table.userType, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get poeticSchools => $composableBuilder(
      column: $table.poeticSchools, builder: (column) => column);

  GeneratedColumn<String> get awards =>
      $composableBuilder(column: $table.awards, builder: (column) => column);

  GeneratedColumn<int> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<int> get followersCount => $composableBuilder(
      column: $table.followersCount, builder: (column) => column);

  GeneratedColumn<int> get followingCount => $composableBuilder(
      column: $table.followingCount, builder: (column) => column);

  GeneratedColumn<int> get poemsCount => $composableBuilder(
      column: $table.poemsCount, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isGuest =>
      $composableBuilder(column: $table.isGuest, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> localSessionsRefs<T extends Object>(
      Expression<T> Function($$LocalSessionsTableAnnotationComposer a) f) {
    final $$LocalSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.localSessions,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.localSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> userSettingsRefs<T extends Object>(
      Expression<T> Function($$UserSettingsTableAnnotationComposer a) f) {
    final $$UserSettingsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.userSettings,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserSettingsTableAnnotationComposer(
              $db: $db,
              $table: $db.userSettings,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> notificationsRefs<T extends Object>(
      Expression<T> Function($$NotificationsTableAnnotationComposer a) f) {
    final $$NotificationsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.notifications,
        getReferencedColumn: (t) => t.recipientId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$NotificationsTableAnnotationComposer(
              $db: $db,
              $table: $db.notifications,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> poetryNotesRefs<T extends Object>(
      Expression<T> Function($$PoetryNotesTableAnnotationComposer a) f) {
    final $$PoetryNotesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.poetryNotes,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoetryNotesTableAnnotationComposer(
              $db: $db,
              $table: $db.poetryNotes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> collectionsRefs<T extends Object>(
      Expression<T> Function($$CollectionsTableAnnotationComposer a) f) {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableAnnotationComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> draftsRefs<T extends Object>(
      Expression<T> Function($$DraftsTableAnnotationComposer a) f) {
    final $$DraftsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.drafts,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DraftsTableAnnotationComposer(
              $db: $db,
              $table: $db.drafts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> searchHistoryRefs<T extends Object>(
      Expression<T> Function($$SearchHistoryTableAnnotationComposer a) f) {
    final $$SearchHistoryTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.searchHistory,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SearchHistoryTableAnnotationComposer(
              $db: $db,
              $table: $db.searchHistory,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UsersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UsersTable,
    UserEntity,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (UserEntity, $$UsersTableReferences),
    UserEntity,
    PrefetchHooks Function(
        {bool localSessionsRefs,
        bool userSettingsRefs,
        bool notificationsRefs,
        bool poetryNotesRefs,
        bool collectionsRefs,
        bool draftsRefs,
        bool searchHistoryRefs})> {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> username = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> avatar = const Value.absent(),
            Value<String?> profileImage = const Value.absent(),
            Value<String> userType = const Value.absent(),
            Value<String> bio = const Value.absent(),
            Value<String> country = const Value.absent(),
            Value<String> poeticSchools = const Value.absent(),
            Value<String?> awards = const Value.absent(),
            Value<int?> joinedAt = const Value.absent(),
            Value<int> followersCount = const Value.absent(),
            Value<int> followingCount = const Value.absent(),
            Value<int> poemsCount = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion(
            id: id,
            username: username,
            name: name,
            email: email,
            avatar: avatar,
            profileImage: profileImage,
            userType: userType,
            bio: bio,
            country: country,
            poeticSchools: poeticSchools,
            awards: awards,
            joinedAt: joinedAt,
            followersCount: followersCount,
            followingCount: followingCount,
            poemsCount: poemsCount,
            isActive: isActive,
            isGuest: isGuest,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> username = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> avatar = const Value.absent(),
            Value<String?> profileImage = const Value.absent(),
            Value<String> userType = const Value.absent(),
            Value<String> bio = const Value.absent(),
            Value<String> country = const Value.absent(),
            Value<String> poeticSchools = const Value.absent(),
            Value<String?> awards = const Value.absent(),
            Value<int?> joinedAt = const Value.absent(),
            Value<int> followersCount = const Value.absent(),
            Value<int> followingCount = const Value.absent(),
            Value<int> poemsCount = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion.insert(
            id: id,
            username: username,
            name: name,
            email: email,
            avatar: avatar,
            profileImage: profileImage,
            userType: userType,
            bio: bio,
            country: country,
            poeticSchools: poeticSchools,
            awards: awards,
            joinedAt: joinedAt,
            followersCount: followersCount,
            followingCount: followingCount,
            poemsCount: poemsCount,
            isActive: isActive,
            isGuest: isGuest,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$UsersTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {localSessionsRefs = false,
              userSettingsRefs = false,
              notificationsRefs = false,
              poetryNotesRefs = false,
              collectionsRefs = false,
              draftsRefs = false,
              searchHistoryRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localSessionsRefs) db.localSessions,
                if (userSettingsRefs) db.userSettings,
                if (notificationsRefs) db.notifications,
                if (poetryNotesRefs) db.poetryNotes,
                if (collectionsRefs) db.collections,
                if (draftsRefs) db.drafts,
                if (searchHistoryRefs) db.searchHistory
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localSessionsRefs)
                    await $_getPrefetchedData<UserEntity, $UsersTable,
                            LocalSessionEntity>(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._localSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .localSessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (userSettingsRefs)
                    await $_getPrefetchedData<UserEntity, $UsersTable,
                            UserSettingEntity>(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._userSettingsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .userSettingsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (notificationsRefs)
                    await $_getPrefetchedData<UserEntity, $UsersTable,
                            NotificationEntity>(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._notificationsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .notificationsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.recipientId == item.id),
                        typedResults: items),
                  if (poetryNotesRefs)
                    await $_getPrefetchedData<UserEntity, $UsersTable,
                            PoetryNoteEntity>(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._poetryNotesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .poetryNotesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (collectionsRefs)
                    await $_getPrefetchedData<UserEntity, $UsersTable,
                            CollectionEntity>(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._collectionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .collectionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (draftsRefs)
                    await $_getPrefetchedData<UserEntity, $UsersTable,
                            DraftEntity>(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._draftsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0).draftsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (searchHistoryRefs)
                    await $_getPrefetchedData<UserEntity, $UsersTable,
                            SearchHistoryEntity>(
                        currentTable: table,
                        referencedTable:
                            $$UsersTableReferences._searchHistoryRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsersTableReferences(db, table, p0)
                                .searchHistoryRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$UsersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UsersTable,
    UserEntity,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (UserEntity, $$UsersTableReferences),
    UserEntity,
    PrefetchHooks Function(
        {bool localSessionsRefs,
        bool userSettingsRefs,
        bool notificationsRefs,
        bool poetryNotesRefs,
        bool collectionsRefs,
        bool draftsRefs,
        bool searchHistoryRefs})>;
typedef $$LocalSessionsTableCreateCompanionBuilder = LocalSessionsCompanion
    Function({
  required String userId,
  Value<String> displayName,
  Value<String> email,
  Value<String> userType,
  Value<String> avatar,
  Value<String> bio,
  Value<String> country,
  Value<String> authState,
  Value<bool> isGuest,
  Value<int?> lastServerCheckAt,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$LocalSessionsTableUpdateCompanionBuilder = LocalSessionsCompanion
    Function({
  Value<String> userId,
  Value<String> displayName,
  Value<String> email,
  Value<String> userType,
  Value<String> avatar,
  Value<String> bio,
  Value<String> country,
  Value<String> authState,
  Value<bool> isGuest,
  Value<int?> lastServerCheckAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$LocalSessionsTableReferences extends BaseReferences<_$AppDatabase,
    $LocalSessionsTable, LocalSessionEntity> {
  $$LocalSessionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.localSessions.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSessionsTable> {
  $$LocalSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userType => $composableBuilder(
      column: $table.userType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get authState => $composableBuilder(
      column: $table.authState, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastServerCheckAt => $composableBuilder(
      column: $table.lastServerCheckAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSessionsTable> {
  $$LocalSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userType => $composableBuilder(
      column: $table.userType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get authState => $composableBuilder(
      column: $table.authState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastServerCheckAt => $composableBuilder(
      column: $table.lastServerCheckAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSessionsTable> {
  $$LocalSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get userType =>
      $composableBuilder(column: $table.userType, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get authState =>
      $composableBuilder(column: $table.authState, builder: (column) => column);

  GeneratedColumn<bool> get isGuest =>
      $composableBuilder(column: $table.isGuest, builder: (column) => column);

  GeneratedColumn<int> get lastServerCheckAt => $composableBuilder(
      column: $table.lastServerCheckAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalSessionsTable,
    LocalSessionEntity,
    $$LocalSessionsTableFilterComposer,
    $$LocalSessionsTableOrderingComposer,
    $$LocalSessionsTableAnnotationComposer,
    $$LocalSessionsTableCreateCompanionBuilder,
    $$LocalSessionsTableUpdateCompanionBuilder,
    (LocalSessionEntity, $$LocalSessionsTableReferences),
    LocalSessionEntity,
    PrefetchHooks Function({bool userId})> {
  $$LocalSessionsTableTableManager(_$AppDatabase db, $LocalSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<String> displayName = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> userType = const Value.absent(),
            Value<String> avatar = const Value.absent(),
            Value<String> bio = const Value.absent(),
            Value<String> country = const Value.absent(),
            Value<String> authState = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            Value<int?> lastServerCheckAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSessionsCompanion(
            userId: userId,
            displayName: displayName,
            email: email,
            userType: userType,
            avatar: avatar,
            bio: bio,
            country: country,
            authState: authState,
            isGuest: isGuest,
            lastServerCheckAt: lastServerCheckAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            Value<String> displayName = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> userType = const Value.absent(),
            Value<String> avatar = const Value.absent(),
            Value<String> bio = const Value.absent(),
            Value<String> country = const Value.absent(),
            Value<String> authState = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            Value<int?> lastServerCheckAt = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalSessionsCompanion.insert(
            userId: userId,
            displayName: displayName,
            email: email,
            userType: userType,
            avatar: avatar,
            bio: bio,
            country: country,
            authState: authState,
            isGuest: isGuest,
            lastServerCheckAt: lastServerCheckAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$LocalSessionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$LocalSessionsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$LocalSessionsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LocalSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalSessionsTable,
    LocalSessionEntity,
    $$LocalSessionsTableFilterComposer,
    $$LocalSessionsTableOrderingComposer,
    $$LocalSessionsTableAnnotationComposer,
    $$LocalSessionsTableCreateCompanionBuilder,
    $$LocalSessionsTableUpdateCompanionBuilder,
    (LocalSessionEntity, $$LocalSessionsTableReferences),
    LocalSessionEntity,
    PrefetchHooks Function({bool userId})>;
typedef $$UserSettingsTableCreateCompanionBuilder = UserSettingsCompanion
    Function({
  required String userId,
  required String key,
  required String value,
  required int updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$UserSettingsTableUpdateCompanionBuilder = UserSettingsCompanion
    Function({
  Value<String> userId,
  Value<String> key,
  Value<String> value,
  Value<int> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$UserSettingsTableReferences extends BaseReferences<_$AppDatabase,
    $UserSettingsTable, UserSettingEntity> {
  $$UserSettingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.userSettings.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$UserSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$UserSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserSettingsTable,
    UserSettingEntity,
    $$UserSettingsTableFilterComposer,
    $$UserSettingsTableOrderingComposer,
    $$UserSettingsTableAnnotationComposer,
    $$UserSettingsTableCreateCompanionBuilder,
    $$UserSettingsTableUpdateCompanionBuilder,
    (UserSettingEntity, $$UserSettingsTableReferences),
    UserSettingEntity,
    PrefetchHooks Function({bool userId})> {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserSettingsCompanion(
            userId: userId,
            key: key,
            value: value,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required String key,
            required String value,
            required int updatedAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserSettingsCompanion.insert(
            userId: userId,
            key: key,
            value: value,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$UserSettingsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$UserSettingsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$UserSettingsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$UserSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserSettingsTable,
    UserSettingEntity,
    $$UserSettingsTableFilterComposer,
    $$UserSettingsTableOrderingComposer,
    $$UserSettingsTableAnnotationComposer,
    $$UserSettingsTableCreateCompanionBuilder,
    $$UserSettingsTableUpdateCompanionBuilder,
    (UserSettingEntity, $$UserSettingsTableReferences),
    UserSettingEntity,
    PrefetchHooks Function({bool userId})>;
typedef $$PoemsTableCreateCompanionBuilder = PoemsCompanion Function({
  required String id,
  required String poetId,
  Value<String> poetName,
  Value<String?> poetImage,
  required String title,
  required String content,
  Value<String> poemType,
  Value<String?> description,
  Value<String> visibility,
  Value<String> mediaType,
  Value<String?> audioUrl,
  Value<String?> backgroundMusic,
  Value<String?> videoUrl,
  Value<String> tags,
  Value<int> likesCount,
  Value<int> commentsCount,
  Value<int> sharesCount,
  Value<int> viewsCount,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  required int createdAt,
  required int updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$PoemsTableUpdateCompanionBuilder = PoemsCompanion Function({
  Value<String> id,
  Value<String> poetId,
  Value<String> poetName,
  Value<String?> poetImage,
  Value<String> title,
  Value<String> content,
  Value<String> poemType,
  Value<String?> description,
  Value<String> visibility,
  Value<String> mediaType,
  Value<String?> audioUrl,
  Value<String?> backgroundMusic,
  Value<String?> videoUrl,
  Value<String> tags,
  Value<int> likesCount,
  Value<int> commentsCount,
  Value<int> sharesCount,
  Value<int> viewsCount,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$PoemsTableReferences
    extends BaseReferences<_$AppDatabase, $PoemsTable, PoemEntity> {
  $$PoemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PoemMediaTable, List<PoemMediaEntity>>
      _poemMediaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.poemMedia,
          aliasName: $_aliasNameGenerator(db.poems.id, db.poemMedia.poemId));

  $$PoemMediaTableProcessedTableManager get poemMediaRefs {
    final manager = $$PoemMediaTableTableManager($_db, $_db.poemMedia)
        .filter((f) => f.poemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_poemMediaRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CommentsTable, List<CommentEntity>>
      _commentsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.comments,
              aliasName: $_aliasNameGenerator(db.poems.id, db.comments.poemId));

  $$CommentsTableProcessedTableManager get commentsRefs {
    final manager = $$CommentsTableTableManager($_db, $_db.comments)
        .filter((f) => f.poemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_commentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LikesTable, List<LikeEntity>> _likesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.likes,
          aliasName: $_aliasNameGenerator(db.poems.id, db.likes.poemId));

  $$LikesTableProcessedTableManager get likesRefs {
    final manager = $$LikesTableTableManager($_db, $_db.likes)
        .filter((f) => f.poemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_likesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SavedPoemsTable, List<SavedPoemEntity>>
      _savedPoemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.savedPoems,
          aliasName: $_aliasNameGenerator(db.poems.id, db.savedPoems.poemId));

  $$SavedPoemsTableProcessedTableManager get savedPoemsRefs {
    final manager = $$SavedPoemsTableTableManager($_db, $_db.savedPoems)
        .filter((f) => f.poemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedPoemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SharesTable, List<ShareEntity>> _sharesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.shares,
          aliasName: $_aliasNameGenerator(db.poems.id, db.shares.poemId));

  $$SharesTableProcessedTableManager get sharesRefs {
    final manager = $$SharesTableTableManager($_db, $_db.shares)
        .filter((f) => f.poemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sharesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ViewsTable, List<ViewEntity>> _viewsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.views,
          aliasName: $_aliasNameGenerator(db.poems.id, db.views.poemId));

  $$ViewsTableProcessedTableManager get viewsRefs {
    final manager = $$ViewsTableTableManager($_db, $_db.views)
        .filter((f) => f.poemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_viewsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CollectionPoemsTable, List<CollectionPoemEntity>>
      _collectionPoemsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.collectionPoems,
              aliasName:
                  $_aliasNameGenerator(db.poems.id, db.collectionPoems.poemId));

  $$CollectionPoemsTableProcessedTableManager get collectionPoemsRefs {
    final manager =
        $$CollectionPoemsTableTableManager($_db, $_db.collectionPoems)
            .filter((f) => f.poemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_collectionPoemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PoemsTableFilterComposer extends Composer<_$AppDatabase, $PoemsTable> {
  $$PoemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poetId => $composableBuilder(
      column: $table.poetId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poetName => $composableBuilder(
      column: $table.poetName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poetImage => $composableBuilder(
      column: $table.poetImage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poemType => $composableBuilder(
      column: $table.poemType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mediaType => $composableBuilder(
      column: $table.mediaType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get audioUrl => $composableBuilder(
      column: $table.audioUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backgroundMusic => $composableBuilder(
      column: $table.backgroundMusic,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get videoUrl => $composableBuilder(
      column: $table.videoUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get likesCount => $composableBuilder(
      column: $table.likesCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get commentsCount => $composableBuilder(
      column: $table.commentsCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sharesCount => $composableBuilder(
      column: $table.sharesCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get viewsCount => $composableBuilder(
      column: $table.viewsCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  Expression<bool> poemMediaRefs(
      Expression<bool> Function($$PoemMediaTableFilterComposer f) f) {
    final $$PoemMediaTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.poemMedia,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemMediaTableFilterComposer(
              $db: $db,
              $table: $db.poemMedia,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> commentsRefs(
      Expression<bool> Function($$CommentsTableFilterComposer f) f) {
    final $$CommentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.comments,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CommentsTableFilterComposer(
              $db: $db,
              $table: $db.comments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> likesRefs(
      Expression<bool> Function($$LikesTableFilterComposer f) f) {
    final $$LikesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.likes,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LikesTableFilterComposer(
              $db: $db,
              $table: $db.likes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> savedPoemsRefs(
      Expression<bool> Function($$SavedPoemsTableFilterComposer f) f) {
    final $$SavedPoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.savedPoems,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SavedPoemsTableFilterComposer(
              $db: $db,
              $table: $db.savedPoems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> sharesRefs(
      Expression<bool> Function($$SharesTableFilterComposer f) f) {
    final $$SharesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shares,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharesTableFilterComposer(
              $db: $db,
              $table: $db.shares,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> viewsRefs(
      Expression<bool> Function($$ViewsTableFilterComposer f) f) {
    final $$ViewsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.views,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ViewsTableFilterComposer(
              $db: $db,
              $table: $db.views,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> collectionPoemsRefs(
      Expression<bool> Function($$CollectionPoemsTableFilterComposer f) f) {
    final $$CollectionPoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collectionPoems,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionPoemsTableFilterComposer(
              $db: $db,
              $table: $db.collectionPoems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PoemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PoemsTable> {
  $$PoemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poetId => $composableBuilder(
      column: $table.poetId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poetName => $composableBuilder(
      column: $table.poetName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poetImage => $composableBuilder(
      column: $table.poetImage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poemType => $composableBuilder(
      column: $table.poemType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mediaType => $composableBuilder(
      column: $table.mediaType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get audioUrl => $composableBuilder(
      column: $table.audioUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backgroundMusic => $composableBuilder(
      column: $table.backgroundMusic,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get videoUrl => $composableBuilder(
      column: $table.videoUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get likesCount => $composableBuilder(
      column: $table.likesCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get commentsCount => $composableBuilder(
      column: $table.commentsCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sharesCount => $composableBuilder(
      column: $table.sharesCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get viewsCount => $composableBuilder(
      column: $table.viewsCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));
}

class $$PoemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PoemsTable> {
  $$PoemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get poetId =>
      $composableBuilder(column: $table.poetId, builder: (column) => column);

  GeneratedColumn<String> get poetName =>
      $composableBuilder(column: $table.poetName, builder: (column) => column);

  GeneratedColumn<String> get poetImage =>
      $composableBuilder(column: $table.poetImage, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get poemType =>
      $composableBuilder(column: $table.poemType, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  GeneratedColumn<String> get backgroundMusic => $composableBuilder(
      column: $table.backgroundMusic, builder: (column) => column);

  GeneratedColumn<String> get videoUrl =>
      $composableBuilder(column: $table.videoUrl, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<int> get likesCount => $composableBuilder(
      column: $table.likesCount, builder: (column) => column);

  GeneratedColumn<int> get commentsCount => $composableBuilder(
      column: $table.commentsCount, builder: (column) => column);

  GeneratedColumn<int> get sharesCount => $composableBuilder(
      column: $table.sharesCount, builder: (column) => column);

  GeneratedColumn<int> get viewsCount => $composableBuilder(
      column: $table.viewsCount, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  Expression<T> poemMediaRefs<T extends Object>(
      Expression<T> Function($$PoemMediaTableAnnotationComposer a) f) {
    final $$PoemMediaTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.poemMedia,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemMediaTableAnnotationComposer(
              $db: $db,
              $table: $db.poemMedia,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> commentsRefs<T extends Object>(
      Expression<T> Function($$CommentsTableAnnotationComposer a) f) {
    final $$CommentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.comments,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CommentsTableAnnotationComposer(
              $db: $db,
              $table: $db.comments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> likesRefs<T extends Object>(
      Expression<T> Function($$LikesTableAnnotationComposer a) f) {
    final $$LikesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.likes,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LikesTableAnnotationComposer(
              $db: $db,
              $table: $db.likes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> savedPoemsRefs<T extends Object>(
      Expression<T> Function($$SavedPoemsTableAnnotationComposer a) f) {
    final $$SavedPoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.savedPoems,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SavedPoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.savedPoems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> sharesRefs<T extends Object>(
      Expression<T> Function($$SharesTableAnnotationComposer a) f) {
    final $$SharesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shares,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SharesTableAnnotationComposer(
              $db: $db,
              $table: $db.shares,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> viewsRefs<T extends Object>(
      Expression<T> Function($$ViewsTableAnnotationComposer a) f) {
    final $$ViewsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.views,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ViewsTableAnnotationComposer(
              $db: $db,
              $table: $db.views,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> collectionPoemsRefs<T extends Object>(
      Expression<T> Function($$CollectionPoemsTableAnnotationComposer a) f) {
    final $$CollectionPoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collectionPoems,
        getReferencedColumn: (t) => t.poemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionPoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.collectionPoems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PoemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PoemsTable,
    PoemEntity,
    $$PoemsTableFilterComposer,
    $$PoemsTableOrderingComposer,
    $$PoemsTableAnnotationComposer,
    $$PoemsTableCreateCompanionBuilder,
    $$PoemsTableUpdateCompanionBuilder,
    (PoemEntity, $$PoemsTableReferences),
    PoemEntity,
    PrefetchHooks Function(
        {bool poemMediaRefs,
        bool commentsRefs,
        bool likesRefs,
        bool savedPoemsRefs,
        bool sharesRefs,
        bool viewsRefs,
        bool collectionPoemsRefs})> {
  $$PoemsTableTableManager(_$AppDatabase db, $PoemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PoemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PoemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PoemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> poetId = const Value.absent(),
            Value<String> poetName = const Value.absent(),
            Value<String?> poetImage = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String> poemType = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String> visibility = const Value.absent(),
            Value<String> mediaType = const Value.absent(),
            Value<String?> audioUrl = const Value.absent(),
            Value<String?> backgroundMusic = const Value.absent(),
            Value<String?> videoUrl = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<int> likesCount = const Value.absent(),
            Value<int> commentsCount = const Value.absent(),
            Value<int> sharesCount = const Value.absent(),
            Value<int> viewsCount = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PoemsCompanion(
            id: id,
            poetId: poetId,
            poetName: poetName,
            poetImage: poetImage,
            title: title,
            content: content,
            poemType: poemType,
            description: description,
            visibility: visibility,
            mediaType: mediaType,
            audioUrl: audioUrl,
            backgroundMusic: backgroundMusic,
            videoUrl: videoUrl,
            tags: tags,
            likesCount: likesCount,
            commentsCount: commentsCount,
            sharesCount: sharesCount,
            viewsCount: viewsCount,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String poetId,
            Value<String> poetName = const Value.absent(),
            Value<String?> poetImage = const Value.absent(),
            required String title,
            required String content,
            Value<String> poemType = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String> visibility = const Value.absent(),
            Value<String> mediaType = const Value.absent(),
            Value<String?> audioUrl = const Value.absent(),
            Value<String?> backgroundMusic = const Value.absent(),
            Value<String?> videoUrl = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<int> likesCount = const Value.absent(),
            Value<int> commentsCount = const Value.absent(),
            Value<int> sharesCount = const Value.absent(),
            Value<int> viewsCount = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PoemsCompanion.insert(
            id: id,
            poetId: poetId,
            poetName: poetName,
            poetImage: poetImage,
            title: title,
            content: content,
            poemType: poemType,
            description: description,
            visibility: visibility,
            mediaType: mediaType,
            audioUrl: audioUrl,
            backgroundMusic: backgroundMusic,
            videoUrl: videoUrl,
            tags: tags,
            likesCount: likesCount,
            commentsCount: commentsCount,
            sharesCount: sharesCount,
            viewsCount: viewsCount,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$PoemsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {poemMediaRefs = false,
              commentsRefs = false,
              likesRefs = false,
              savedPoemsRefs = false,
              sharesRefs = false,
              viewsRefs = false,
              collectionPoemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (poemMediaRefs) db.poemMedia,
                if (commentsRefs) db.comments,
                if (likesRefs) db.likes,
                if (savedPoemsRefs) db.savedPoems,
                if (sharesRefs) db.shares,
                if (viewsRefs) db.views,
                if (collectionPoemsRefs) db.collectionPoems
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (poemMediaRefs)
                    await $_getPrefetchedData<PoemEntity, $PoemsTable,
                            PoemMediaEntity>(
                        currentTable: table,
                        referencedTable:
                            $$PoemsTableReferences._poemMediaRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PoemsTableReferences(db, table, p0).poemMediaRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.poemId == item.id),
                        typedResults: items),
                  if (commentsRefs)
                    await $_getPrefetchedData<PoemEntity, $PoemsTable,
                            CommentEntity>(
                        currentTable: table,
                        referencedTable:
                            $$PoemsTableReferences._commentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PoemsTableReferences(db, table, p0).commentsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.poemId == item.id),
                        typedResults: items),
                  if (likesRefs)
                    await $_getPrefetchedData<PoemEntity, $PoemsTable,
                            LikeEntity>(
                        currentTable: table,
                        referencedTable:
                            $$PoemsTableReferences._likesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PoemsTableReferences(db, table, p0).likesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.poemId == item.id),
                        typedResults: items),
                  if (savedPoemsRefs)
                    await $_getPrefetchedData<PoemEntity, $PoemsTable,
                            SavedPoemEntity>(
                        currentTable: table,
                        referencedTable:
                            $$PoemsTableReferences._savedPoemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PoemsTableReferences(db, table, p0)
                                .savedPoemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.poemId == item.id),
                        typedResults: items),
                  if (sharesRefs)
                    await $_getPrefetchedData<PoemEntity, $PoemsTable,
                            ShareEntity>(
                        currentTable: table,
                        referencedTable:
                            $$PoemsTableReferences._sharesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PoemsTableReferences(db, table, p0).sharesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.poemId == item.id),
                        typedResults: items),
                  if (viewsRefs)
                    await $_getPrefetchedData<PoemEntity, $PoemsTable,
                            ViewEntity>(
                        currentTable: table,
                        referencedTable:
                            $$PoemsTableReferences._viewsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PoemsTableReferences(db, table, p0).viewsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.poemId == item.id),
                        typedResults: items),
                  if (collectionPoemsRefs)
                    await $_getPrefetchedData<PoemEntity, $PoemsTable,
                            CollectionPoemEntity>(
                        currentTable: table,
                        referencedTable: $$PoemsTableReferences
                            ._collectionPoemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PoemsTableReferences(db, table, p0)
                                .collectionPoemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.poemId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PoemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PoemsTable,
    PoemEntity,
    $$PoemsTableFilterComposer,
    $$PoemsTableOrderingComposer,
    $$PoemsTableAnnotationComposer,
    $$PoemsTableCreateCompanionBuilder,
    $$PoemsTableUpdateCompanionBuilder,
    (PoemEntity, $$PoemsTableReferences),
    PoemEntity,
    PrefetchHooks Function(
        {bool poemMediaRefs,
        bool commentsRefs,
        bool likesRefs,
        bool savedPoemsRefs,
        bool sharesRefs,
        bool viewsRefs,
        bool collectionPoemsRefs})>;
typedef $$PoemMediaTableCreateCompanionBuilder = PoemMediaCompanion Function({
  required String id,
  required String poemId,
  Value<String?> localPath,
  Value<String?> remoteUrl,
  required String mediaType,
  Value<int?> fileSize,
  Value<int?> duration,
  Value<String?> thumbnailPath,
  Value<String?> contentHash,
  Value<String> uploadStatus,
  Value<int> retryCount,
  required int createdAt,
  required int updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$PoemMediaTableUpdateCompanionBuilder = PoemMediaCompanion Function({
  Value<String> id,
  Value<String> poemId,
  Value<String?> localPath,
  Value<String?> remoteUrl,
  Value<String> mediaType,
  Value<int?> fileSize,
  Value<int?> duration,
  Value<String?> thumbnailPath,
  Value<String?> contentHash,
  Value<String> uploadStatus,
  Value<int> retryCount,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$PoemMediaTableReferences
    extends BaseReferences<_$AppDatabase, $PoemMediaTable, PoemMediaEntity> {
  $$PoemMediaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PoemsTable _poemIdTable(_$AppDatabase db) => db.poems
      .createAlias($_aliasNameGenerator(db.poemMedia.poemId, db.poems.id));

  $$PoemsTableProcessedTableManager get poemId {
    final $_column = $_itemColumn<String>('poem_id')!;

    final manager = $$PoemsTableTableManager($_db, $_db.poems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_poemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PoemMediaTableFilterComposer
    extends Composer<_$AppDatabase, $PoemMediaTable> {
  $$PoemMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remoteUrl => $composableBuilder(
      column: $table.remoteUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mediaType => $composableBuilder(
      column: $table.mediaType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
      column: $table.thumbnailPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get uploadStatus => $composableBuilder(
      column: $table.uploadStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$PoemsTableFilterComposer get poemId {
    final $$PoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableFilterComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PoemMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $PoemMediaTable> {
  $$PoemMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteUrl => $composableBuilder(
      column: $table.remoteUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mediaType => $composableBuilder(
      column: $table.mediaType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
      column: $table.thumbnailPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get uploadStatus => $composableBuilder(
      column: $table.uploadStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$PoemsTableOrderingComposer get poemId {
    final $$PoemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableOrderingComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PoemMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $PoemMediaTable> {
  $$PoemMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get remoteUrl =>
      $composableBuilder(column: $table.remoteUrl, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
      column: $table.thumbnailPath, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => column);

  GeneratedColumn<String> get uploadStatus => $composableBuilder(
      column: $table.uploadStatus, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$PoemsTableAnnotationComposer get poemId {
    final $$PoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PoemMediaTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PoemMediaTable,
    PoemMediaEntity,
    $$PoemMediaTableFilterComposer,
    $$PoemMediaTableOrderingComposer,
    $$PoemMediaTableAnnotationComposer,
    $$PoemMediaTableCreateCompanionBuilder,
    $$PoemMediaTableUpdateCompanionBuilder,
    (PoemMediaEntity, $$PoemMediaTableReferences),
    PoemMediaEntity,
    PrefetchHooks Function({bool poemId})> {
  $$PoemMediaTableTableManager(_$AppDatabase db, $PoemMediaTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PoemMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PoemMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PoemMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> poemId = const Value.absent(),
            Value<String?> localPath = const Value.absent(),
            Value<String?> remoteUrl = const Value.absent(),
            Value<String> mediaType = const Value.absent(),
            Value<int?> fileSize = const Value.absent(),
            Value<int?> duration = const Value.absent(),
            Value<String?> thumbnailPath = const Value.absent(),
            Value<String?> contentHash = const Value.absent(),
            Value<String> uploadStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PoemMediaCompanion(
            id: id,
            poemId: poemId,
            localPath: localPath,
            remoteUrl: remoteUrl,
            mediaType: mediaType,
            fileSize: fileSize,
            duration: duration,
            thumbnailPath: thumbnailPath,
            contentHash: contentHash,
            uploadStatus: uploadStatus,
            retryCount: retryCount,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String poemId,
            Value<String?> localPath = const Value.absent(),
            Value<String?> remoteUrl = const Value.absent(),
            required String mediaType,
            Value<int?> fileSize = const Value.absent(),
            Value<int?> duration = const Value.absent(),
            Value<String?> thumbnailPath = const Value.absent(),
            Value<String?> contentHash = const Value.absent(),
            Value<String> uploadStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PoemMediaCompanion.insert(
            id: id,
            poemId: poemId,
            localPath: localPath,
            remoteUrl: remoteUrl,
            mediaType: mediaType,
            fileSize: fileSize,
            duration: duration,
            thumbnailPath: thumbnailPath,
            contentHash: contentHash,
            uploadStatus: uploadStatus,
            retryCount: retryCount,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PoemMediaTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({poemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (poemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.poemId,
                    referencedTable:
                        $$PoemMediaTableReferences._poemIdTable(db),
                    referencedColumn:
                        $$PoemMediaTableReferences._poemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PoemMediaTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PoemMediaTable,
    PoemMediaEntity,
    $$PoemMediaTableFilterComposer,
    $$PoemMediaTableOrderingComposer,
    $$PoemMediaTableAnnotationComposer,
    $$PoemMediaTableCreateCompanionBuilder,
    $$PoemMediaTableUpdateCompanionBuilder,
    (PoemMediaEntity, $$PoemMediaTableReferences),
    PoemMediaEntity,
    PrefetchHooks Function({bool poemId})>;
typedef $$CommentsTableCreateCompanionBuilder = CommentsCompanion Function({
  required String id,
  required String poemId,
  required String userId,
  Value<String> userName,
  Value<String?> userImage,
  required String content,
  Value<String?> parentCommentId,
  Value<int> likesCount,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  required int createdAt,
  required int updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$CommentsTableUpdateCompanionBuilder = CommentsCompanion Function({
  Value<String> id,
  Value<String> poemId,
  Value<String> userId,
  Value<String> userName,
  Value<String?> userImage,
  Value<String> content,
  Value<String?> parentCommentId,
  Value<int> likesCount,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$CommentsTableReferences
    extends BaseReferences<_$AppDatabase, $CommentsTable, CommentEntity> {
  $$CommentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PoemsTable _poemIdTable(_$AppDatabase db) => db.poems
      .createAlias($_aliasNameGenerator(db.comments.poemId, db.poems.id));

  $$PoemsTableProcessedTableManager get poemId {
    final $_column = $_itemColumn<String>('poem_id')!;

    final manager = $$PoemsTableTableManager($_db, $_db.poems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_poemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CommentLikesTable, List<CommentLikeEntity>>
      _commentLikesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.commentLikes,
          aliasName:
              $_aliasNameGenerator(db.comments.id, db.commentLikes.commentId));

  $$CommentLikesTableProcessedTableManager get commentLikesRefs {
    final manager = $$CommentLikesTableTableManager($_db, $_db.commentLikes)
        .filter((f) => f.commentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_commentLikesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CommentsTableFilterComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userName => $composableBuilder(
      column: $table.userName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userImage => $composableBuilder(
      column: $table.userImage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parentCommentId => $composableBuilder(
      column: $table.parentCommentId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get likesCount => $composableBuilder(
      column: $table.likesCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$PoemsTableFilterComposer get poemId {
    final $$PoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableFilterComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> commentLikesRefs(
      Expression<bool> Function($$CommentLikesTableFilterComposer f) f) {
    final $$CommentLikesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentLikes,
        getReferencedColumn: (t) => t.commentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CommentLikesTableFilterComposer(
              $db: $db,
              $table: $db.commentLikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CommentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userName => $composableBuilder(
      column: $table.userName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userImage => $composableBuilder(
      column: $table.userImage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parentCommentId => $composableBuilder(
      column: $table.parentCommentId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get likesCount => $composableBuilder(
      column: $table.likesCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$PoemsTableOrderingComposer get poemId {
    final $$PoemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableOrderingComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CommentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommentsTable> {
  $$CommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);

  GeneratedColumn<String> get userImage =>
      $composableBuilder(column: $table.userImage, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get parentCommentId => $composableBuilder(
      column: $table.parentCommentId, builder: (column) => column);

  GeneratedColumn<int> get likesCount => $composableBuilder(
      column: $table.likesCount, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$PoemsTableAnnotationComposer get poemId {
    final $$PoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> commentLikesRefs<T extends Object>(
      Expression<T> Function($$CommentLikesTableAnnotationComposer a) f) {
    final $$CommentLikesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.commentLikes,
        getReferencedColumn: (t) => t.commentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CommentLikesTableAnnotationComposer(
              $db: $db,
              $table: $db.commentLikes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CommentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CommentsTable,
    CommentEntity,
    $$CommentsTableFilterComposer,
    $$CommentsTableOrderingComposer,
    $$CommentsTableAnnotationComposer,
    $$CommentsTableCreateCompanionBuilder,
    $$CommentsTableUpdateCompanionBuilder,
    (CommentEntity, $$CommentsTableReferences),
    CommentEntity,
    PrefetchHooks Function({bool poemId, bool commentLikesRefs})> {
  $$CommentsTableTableManager(_$AppDatabase db, $CommentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> poemId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> userName = const Value.absent(),
            Value<String?> userImage = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String?> parentCommentId = const Value.absent(),
            Value<int> likesCount = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CommentsCompanion(
            id: id,
            poemId: poemId,
            userId: userId,
            userName: userName,
            userImage: userImage,
            content: content,
            parentCommentId: parentCommentId,
            likesCount: likesCount,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String poemId,
            required String userId,
            Value<String> userName = const Value.absent(),
            Value<String?> userImage = const Value.absent(),
            required String content,
            Value<String?> parentCommentId = const Value.absent(),
            Value<int> likesCount = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CommentsCompanion.insert(
            id: id,
            poemId: poemId,
            userId: userId,
            userName: userName,
            userImage: userImage,
            content: content,
            parentCommentId: parentCommentId,
            likesCount: likesCount,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$CommentsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({poemId = false, commentLikesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (commentLikesRefs) db.commentLikes],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (poemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.poemId,
                    referencedTable: $$CommentsTableReferences._poemIdTable(db),
                    referencedColumn:
                        $$CommentsTableReferences._poemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (commentLikesRefs)
                    await $_getPrefetchedData<CommentEntity, $CommentsTable,
                            CommentLikeEntity>(
                        currentTable: table,
                        referencedTable: $$CommentsTableReferences
                            ._commentLikesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CommentsTableReferences(db, table, p0)
                                .commentLikesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.commentId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CommentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CommentsTable,
    CommentEntity,
    $$CommentsTableFilterComposer,
    $$CommentsTableOrderingComposer,
    $$CommentsTableAnnotationComposer,
    $$CommentsTableCreateCompanionBuilder,
    $$CommentsTableUpdateCompanionBuilder,
    (CommentEntity, $$CommentsTableReferences),
    CommentEntity,
    PrefetchHooks Function({bool poemId, bool commentLikesRefs})>;
typedef $$CommentLikesTableCreateCompanionBuilder = CommentLikesCompanion
    Function({
  required String id,
  required String commentId,
  required String userId,
  required int createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$CommentLikesTableUpdateCompanionBuilder = CommentLikesCompanion
    Function({
  Value<String> id,
  Value<String> commentId,
  Value<String> userId,
  Value<int> createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$CommentLikesTableReferences extends BaseReferences<_$AppDatabase,
    $CommentLikesTable, CommentLikeEntity> {
  $$CommentLikesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CommentsTable _commentIdTable(_$AppDatabase db) =>
      db.comments.createAlias(
          $_aliasNameGenerator(db.commentLikes.commentId, db.comments.id));

  $$CommentsTableProcessedTableManager get commentId {
    final $_column = $_itemColumn<String>('comment_id')!;

    final manager = $$CommentsTableTableManager($_db, $_db.comments)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CommentLikesTableFilterComposer
    extends Composer<_$AppDatabase, $CommentLikesTable> {
  $$CommentLikesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$CommentsTableFilterComposer get commentId {
    final $$CommentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.commentId,
        referencedTable: $db.comments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CommentsTableFilterComposer(
              $db: $db,
              $table: $db.comments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CommentLikesTableOrderingComposer
    extends Composer<_$AppDatabase, $CommentLikesTable> {
  $$CommentLikesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$CommentsTableOrderingComposer get commentId {
    final $$CommentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.commentId,
        referencedTable: $db.comments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CommentsTableOrderingComposer(
              $db: $db,
              $table: $db.comments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CommentLikesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommentLikesTable> {
  $$CommentLikesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$CommentsTableAnnotationComposer get commentId {
    final $$CommentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.commentId,
        referencedTable: $db.comments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CommentsTableAnnotationComposer(
              $db: $db,
              $table: $db.comments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CommentLikesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CommentLikesTable,
    CommentLikeEntity,
    $$CommentLikesTableFilterComposer,
    $$CommentLikesTableOrderingComposer,
    $$CommentLikesTableAnnotationComposer,
    $$CommentLikesTableCreateCompanionBuilder,
    $$CommentLikesTableUpdateCompanionBuilder,
    (CommentLikeEntity, $$CommentLikesTableReferences),
    CommentLikeEntity,
    PrefetchHooks Function({bool commentId})> {
  $$CommentLikesTableTableManager(_$AppDatabase db, $CommentLikesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommentLikesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommentLikesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommentLikesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> commentId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CommentLikesCompanion(
            id: id,
            commentId: commentId,
            userId: userId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String commentId,
            required String userId,
            required int createdAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CommentLikesCompanion.insert(
            id: id,
            commentId: commentId,
            userId: userId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CommentLikesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({commentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (commentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.commentId,
                    referencedTable:
                        $$CommentLikesTableReferences._commentIdTable(db),
                    referencedColumn:
                        $$CommentLikesTableReferences._commentIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CommentLikesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CommentLikesTable,
    CommentLikeEntity,
    $$CommentLikesTableFilterComposer,
    $$CommentLikesTableOrderingComposer,
    $$CommentLikesTableAnnotationComposer,
    $$CommentLikesTableCreateCompanionBuilder,
    $$CommentLikesTableUpdateCompanionBuilder,
    (CommentLikeEntity, $$CommentLikesTableReferences),
    CommentLikeEntity,
    PrefetchHooks Function({bool commentId})>;
typedef $$LikesTableCreateCompanionBuilder = LikesCompanion Function({
  required String id,
  required String userId,
  required String poemId,
  required int createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$LikesTableUpdateCompanionBuilder = LikesCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> poemId,
  Value<int> createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$LikesTableReferences
    extends BaseReferences<_$AppDatabase, $LikesTable, LikeEntity> {
  $$LikesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PoemsTable _poemIdTable(_$AppDatabase db) =>
      db.poems.createAlias($_aliasNameGenerator(db.likes.poemId, db.poems.id));

  $$PoemsTableProcessedTableManager get poemId {
    final $_column = $_itemColumn<String>('poem_id')!;

    final manager = $$PoemsTableTableManager($_db, $_db.poems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_poemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LikesTableFilterComposer extends Composer<_$AppDatabase, $LikesTable> {
  $$LikesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$PoemsTableFilterComposer get poemId {
    final $$PoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableFilterComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LikesTableOrderingComposer
    extends Composer<_$AppDatabase, $LikesTable> {
  $$LikesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$PoemsTableOrderingComposer get poemId {
    final $$PoemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableOrderingComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LikesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LikesTable> {
  $$LikesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$PoemsTableAnnotationComposer get poemId {
    final $$PoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LikesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LikesTable,
    LikeEntity,
    $$LikesTableFilterComposer,
    $$LikesTableOrderingComposer,
    $$LikesTableAnnotationComposer,
    $$LikesTableCreateCompanionBuilder,
    $$LikesTableUpdateCompanionBuilder,
    (LikeEntity, $$LikesTableReferences),
    LikeEntity,
    PrefetchHooks Function({bool poemId})> {
  $$LikesTableTableManager(_$AppDatabase db, $LikesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LikesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LikesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LikesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> poemId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LikesCompanion(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String poemId,
            required int createdAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LikesCompanion.insert(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$LikesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({poemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (poemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.poemId,
                    referencedTable: $$LikesTableReferences._poemIdTable(db),
                    referencedColumn:
                        $$LikesTableReferences._poemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LikesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LikesTable,
    LikeEntity,
    $$LikesTableFilterComposer,
    $$LikesTableOrderingComposer,
    $$LikesTableAnnotationComposer,
    $$LikesTableCreateCompanionBuilder,
    $$LikesTableUpdateCompanionBuilder,
    (LikeEntity, $$LikesTableReferences),
    LikeEntity,
    PrefetchHooks Function({bool poemId})>;
typedef $$SavedPoemsTableCreateCompanionBuilder = SavedPoemsCompanion Function({
  required String id,
  required String userId,
  required String poemId,
  required int createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$SavedPoemsTableUpdateCompanionBuilder = SavedPoemsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> poemId,
  Value<int> createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$SavedPoemsTableReferences
    extends BaseReferences<_$AppDatabase, $SavedPoemsTable, SavedPoemEntity> {
  $$SavedPoemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PoemsTable _poemIdTable(_$AppDatabase db) => db.poems
      .createAlias($_aliasNameGenerator(db.savedPoems.poemId, db.poems.id));

  $$PoemsTableProcessedTableManager get poemId {
    final $_column = $_itemColumn<String>('poem_id')!;

    final manager = $$PoemsTableTableManager($_db, $_db.poems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_poemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SavedPoemsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedPoemsTable> {
  $$SavedPoemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$PoemsTableFilterComposer get poemId {
    final $$PoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableFilterComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SavedPoemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedPoemsTable> {
  $$SavedPoemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$PoemsTableOrderingComposer get poemId {
    final $$PoemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableOrderingComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SavedPoemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedPoemsTable> {
  $$SavedPoemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$PoemsTableAnnotationComposer get poemId {
    final $$PoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SavedPoemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SavedPoemsTable,
    SavedPoemEntity,
    $$SavedPoemsTableFilterComposer,
    $$SavedPoemsTableOrderingComposer,
    $$SavedPoemsTableAnnotationComposer,
    $$SavedPoemsTableCreateCompanionBuilder,
    $$SavedPoemsTableUpdateCompanionBuilder,
    (SavedPoemEntity, $$SavedPoemsTableReferences),
    SavedPoemEntity,
    PrefetchHooks Function({bool poemId})> {
  $$SavedPoemsTableTableManager(_$AppDatabase db, $SavedPoemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedPoemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedPoemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedPoemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> poemId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavedPoemsCompanion(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String poemId,
            required int createdAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavedPoemsCompanion.insert(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SavedPoemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({poemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (poemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.poemId,
                    referencedTable:
                        $$SavedPoemsTableReferences._poemIdTable(db),
                    referencedColumn:
                        $$SavedPoemsTableReferences._poemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SavedPoemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SavedPoemsTable,
    SavedPoemEntity,
    $$SavedPoemsTableFilterComposer,
    $$SavedPoemsTableOrderingComposer,
    $$SavedPoemsTableAnnotationComposer,
    $$SavedPoemsTableCreateCompanionBuilder,
    $$SavedPoemsTableUpdateCompanionBuilder,
    (SavedPoemEntity, $$SavedPoemsTableReferences),
    SavedPoemEntity,
    PrefetchHooks Function({bool poemId})>;
typedef $$SharesTableCreateCompanionBuilder = SharesCompanion Function({
  required String id,
  required String userId,
  required String poemId,
  required int createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$SharesTableUpdateCompanionBuilder = SharesCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> poemId,
  Value<int> createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$SharesTableReferences
    extends BaseReferences<_$AppDatabase, $SharesTable, ShareEntity> {
  $$SharesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PoemsTable _poemIdTable(_$AppDatabase db) =>
      db.poems.createAlias($_aliasNameGenerator(db.shares.poemId, db.poems.id));

  $$PoemsTableProcessedTableManager get poemId {
    final $_column = $_itemColumn<String>('poem_id')!;

    final manager = $$PoemsTableTableManager($_db, $_db.poems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_poemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SharesTableFilterComposer
    extends Composer<_$AppDatabase, $SharesTable> {
  $$SharesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$PoemsTableFilterComposer get poemId {
    final $$PoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableFilterComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharesTableOrderingComposer
    extends Composer<_$AppDatabase, $SharesTable> {
  $$SharesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$PoemsTableOrderingComposer get poemId {
    final $$PoemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableOrderingComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SharesTable> {
  $$SharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$PoemsTableAnnotationComposer get poemId {
    final $$PoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SharesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SharesTable,
    ShareEntity,
    $$SharesTableFilterComposer,
    $$SharesTableOrderingComposer,
    $$SharesTableAnnotationComposer,
    $$SharesTableCreateCompanionBuilder,
    $$SharesTableUpdateCompanionBuilder,
    (ShareEntity, $$SharesTableReferences),
    ShareEntity,
    PrefetchHooks Function({bool poemId})> {
  $$SharesTableTableManager(_$AppDatabase db, $SharesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> poemId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharesCompanion(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String poemId,
            required int createdAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SharesCompanion.insert(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SharesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({poemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (poemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.poemId,
                    referencedTable: $$SharesTableReferences._poemIdTable(db),
                    referencedColumn:
                        $$SharesTableReferences._poemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SharesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SharesTable,
    ShareEntity,
    $$SharesTableFilterComposer,
    $$SharesTableOrderingComposer,
    $$SharesTableAnnotationComposer,
    $$SharesTableCreateCompanionBuilder,
    $$SharesTableUpdateCompanionBuilder,
    (ShareEntity, $$SharesTableReferences),
    ShareEntity,
    PrefetchHooks Function({bool poemId})>;
typedef $$ViewsTableCreateCompanionBuilder = ViewsCompanion Function({
  required String id,
  required String userId,
  required String poemId,
  required int createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$ViewsTableUpdateCompanionBuilder = ViewsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> poemId,
  Value<int> createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$ViewsTableReferences
    extends BaseReferences<_$AppDatabase, $ViewsTable, ViewEntity> {
  $$ViewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PoemsTable _poemIdTable(_$AppDatabase db) =>
      db.poems.createAlias($_aliasNameGenerator(db.views.poemId, db.poems.id));

  $$PoemsTableProcessedTableManager get poemId {
    final $_column = $_itemColumn<String>('poem_id')!;

    final manager = $$PoemsTableTableManager($_db, $_db.poems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_poemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ViewsTableFilterComposer extends Composer<_$AppDatabase, $ViewsTable> {
  $$ViewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$PoemsTableFilterComposer get poemId {
    final $$PoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableFilterComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ViewsTableOrderingComposer
    extends Composer<_$AppDatabase, $ViewsTable> {
  $$ViewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$PoemsTableOrderingComposer get poemId {
    final $$PoemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableOrderingComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ViewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ViewsTable> {
  $$ViewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$PoemsTableAnnotationComposer get poemId {
    final $$PoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ViewsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ViewsTable,
    ViewEntity,
    $$ViewsTableFilterComposer,
    $$ViewsTableOrderingComposer,
    $$ViewsTableAnnotationComposer,
    $$ViewsTableCreateCompanionBuilder,
    $$ViewsTableUpdateCompanionBuilder,
    (ViewEntity, $$ViewsTableReferences),
    ViewEntity,
    PrefetchHooks Function({bool poemId})> {
  $$ViewsTableTableManager(_$AppDatabase db, $ViewsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ViewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ViewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ViewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> poemId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ViewsCompanion(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String poemId,
            required int createdAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ViewsCompanion.insert(
            id: id,
            userId: userId,
            poemId: poemId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ViewsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({poemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (poemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.poemId,
                    referencedTable: $$ViewsTableReferences._poemIdTable(db),
                    referencedColumn:
                        $$ViewsTableReferences._poemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ViewsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ViewsTable,
    ViewEntity,
    $$ViewsTableFilterComposer,
    $$ViewsTableOrderingComposer,
    $$ViewsTableAnnotationComposer,
    $$ViewsTableCreateCompanionBuilder,
    $$ViewsTableUpdateCompanionBuilder,
    (ViewEntity, $$ViewsTableReferences),
    ViewEntity,
    PrefetchHooks Function({bool poemId})>;
typedef $$FollowsTableCreateCompanionBuilder = FollowsCompanion Function({
  required String id,
  required String followerId,
  required String followingId,
  required int createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$FollowsTableUpdateCompanionBuilder = FollowsCompanion Function({
  Value<String> id,
  Value<String> followerId,
  Value<String> followingId,
  Value<int> createdAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$FollowsTableFilterComposer
    extends Composer<_$AppDatabase, $FollowsTable> {
  $$FollowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get followerId => $composableBuilder(
      column: $table.followerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get followingId => $composableBuilder(
      column: $table.followingId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));
}

class $$FollowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FollowsTable> {
  $$FollowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get followerId => $composableBuilder(
      column: $table.followerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get followingId => $composableBuilder(
      column: $table.followingId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));
}

class $$FollowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FollowsTable> {
  $$FollowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get followerId => $composableBuilder(
      column: $table.followerId, builder: (column) => column);

  GeneratedColumn<String> get followingId => $composableBuilder(
      column: $table.followingId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);
}

class $$FollowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FollowsTable,
    FollowEntity,
    $$FollowsTableFilterComposer,
    $$FollowsTableOrderingComposer,
    $$FollowsTableAnnotationComposer,
    $$FollowsTableCreateCompanionBuilder,
    $$FollowsTableUpdateCompanionBuilder,
    (FollowEntity, BaseReferences<_$AppDatabase, $FollowsTable, FollowEntity>),
    FollowEntity,
    PrefetchHooks Function()> {
  $$FollowsTableTableManager(_$AppDatabase db, $FollowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FollowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FollowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FollowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> followerId = const Value.absent(),
            Value<String> followingId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FollowsCompanion(
            id: id,
            followerId: followerId,
            followingId: followingId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String followerId,
            required String followingId,
            required int createdAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FollowsCompanion.insert(
            id: id,
            followerId: followerId,
            followingId: followingId,
            createdAt: createdAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FollowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FollowsTable,
    FollowEntity,
    $$FollowsTableFilterComposer,
    $$FollowsTableOrderingComposer,
    $$FollowsTableAnnotationComposer,
    $$FollowsTableCreateCompanionBuilder,
    $$FollowsTableUpdateCompanionBuilder,
    (FollowEntity, BaseReferences<_$AppDatabase, $FollowsTable, FollowEntity>),
    FollowEntity,
    PrefetchHooks Function()>;
typedef $$NotificationsTableCreateCompanionBuilder = NotificationsCompanion
    Function({
  required String id,
  required String recipientId,
  Value<String?> senderId,
  required String notificationType,
  Value<String?> referenceId,
  Value<String> title,
  Value<String> body,
  Value<String?> content,
  Value<bool> isRead,
  required int createdAt,
  Value<int?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$NotificationsTableUpdateCompanionBuilder = NotificationsCompanion
    Function({
  Value<String> id,
  Value<String> recipientId,
  Value<String?> senderId,
  Value<String> notificationType,
  Value<String?> referenceId,
  Value<String> title,
  Value<String> body,
  Value<String?> content,
  Value<bool> isRead,
  Value<int> createdAt,
  Value<int?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$NotificationsTableReferences extends BaseReferences<_$AppDatabase,
    $NotificationsTable, NotificationEntity> {
  $$NotificationsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _recipientIdTable(_$AppDatabase db) =>
      db.users.createAlias(
          $_aliasNameGenerator(db.notifications.recipientId, db.users.id));

  $$UsersTableProcessedTableManager get recipientId {
    final $_column = $_itemColumn<String>('recipient_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$NotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notificationType => $composableBuilder(
      column: $table.notificationType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceId => $composableBuilder(
      column: $table.referenceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$UsersTableFilterComposer get recipientId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recipientId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$NotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notificationType => $composableBuilder(
      column: $table.notificationType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceId => $composableBuilder(
      column: $table.referenceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$UsersTableOrderingComposer get recipientId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recipientId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$NotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get notificationType => $composableBuilder(
      column: $table.notificationType, builder: (column) => column);

  GeneratedColumn<String> get referenceId => $composableBuilder(
      column: $table.referenceId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$UsersTableAnnotationComposer get recipientId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.recipientId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$NotificationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationsTable,
    NotificationEntity,
    $$NotificationsTableFilterComposer,
    $$NotificationsTableOrderingComposer,
    $$NotificationsTableAnnotationComposer,
    $$NotificationsTableCreateCompanionBuilder,
    $$NotificationsTableUpdateCompanionBuilder,
    (NotificationEntity, $$NotificationsTableReferences),
    NotificationEntity,
    PrefetchHooks Function({bool recipientId})> {
  $$NotificationsTableTableManager(_$AppDatabase db, $NotificationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> recipientId = const Value.absent(),
            Value<String?> senderId = const Value.absent(),
            Value<String> notificationType = const Value.absent(),
            Value<String?> referenceId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String?> content = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsCompanion(
            id: id,
            recipientId: recipientId,
            senderId: senderId,
            notificationType: notificationType,
            referenceId: referenceId,
            title: title,
            body: body,
            content: content,
            isRead: isRead,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String recipientId,
            Value<String?> senderId = const Value.absent(),
            required String notificationType,
            Value<String?> referenceId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String?> content = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            required int createdAt,
            Value<int?> updatedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsCompanion.insert(
            id: id,
            recipientId: recipientId,
            senderId: senderId,
            notificationType: notificationType,
            referenceId: referenceId,
            title: title,
            body: body,
            content: content,
            isRead: isRead,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$NotificationsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({recipientId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (recipientId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.recipientId,
                    referencedTable:
                        $$NotificationsTableReferences._recipientIdTable(db),
                    referencedColumn:
                        $$NotificationsTableReferences._recipientIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$NotificationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NotificationsTable,
    NotificationEntity,
    $$NotificationsTableFilterComposer,
    $$NotificationsTableOrderingComposer,
    $$NotificationsTableAnnotationComposer,
    $$NotificationsTableCreateCompanionBuilder,
    $$NotificationsTableUpdateCompanionBuilder,
    (NotificationEntity, $$NotificationsTableReferences),
    NotificationEntity,
    PrefetchHooks Function({bool recipientId})>;
typedef $$PoetryNotesTableCreateCompanionBuilder = PoetryNotesCompanion
    Function({
  required String id,
  required String userId,
  required String title,
  required String content,
  Value<String> noteType,
  Value<String> noteCategory,
  Value<String?> mood,
  Value<String?> inspiration,
  Value<String> tags,
  Value<String> relatedPoemIds,
  Value<bool> isFavorite,
  Value<bool> isPublic,
  Value<int> viewsCount,
  Value<int> sharesCount,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  required int createdAt,
  required int updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$PoetryNotesTableUpdateCompanionBuilder = PoetryNotesCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> title,
  Value<String> content,
  Value<String> noteType,
  Value<String> noteCategory,
  Value<String?> mood,
  Value<String?> inspiration,
  Value<String> tags,
  Value<String> relatedPoemIds,
  Value<bool> isFavorite,
  Value<bool> isPublic,
  Value<int> viewsCount,
  Value<int> sharesCount,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$PoetryNotesTableReferences
    extends BaseReferences<_$AppDatabase, $PoetryNotesTable, PoetryNoteEntity> {
  $$PoetryNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.poetryNotes.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PoetryNotesTableFilterComposer
    extends Composer<_$AppDatabase, $PoetryNotesTable> {
  $$PoetryNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get noteType => $composableBuilder(
      column: $table.noteType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get noteCategory => $composableBuilder(
      column: $table.noteCategory, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mood => $composableBuilder(
      column: $table.mood, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inspiration => $composableBuilder(
      column: $table.inspiration, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get relatedPoemIds => $composableBuilder(
      column: $table.relatedPoemIds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPublic => $composableBuilder(
      column: $table.isPublic, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get viewsCount => $composableBuilder(
      column: $table.viewsCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sharesCount => $composableBuilder(
      column: $table.sharesCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PoetryNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $PoetryNotesTable> {
  $$PoetryNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get noteType => $composableBuilder(
      column: $table.noteType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get noteCategory => $composableBuilder(
      column: $table.noteCategory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mood => $composableBuilder(
      column: $table.mood, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inspiration => $composableBuilder(
      column: $table.inspiration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get relatedPoemIds => $composableBuilder(
      column: $table.relatedPoemIds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPublic => $composableBuilder(
      column: $table.isPublic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get viewsCount => $composableBuilder(
      column: $table.viewsCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sharesCount => $composableBuilder(
      column: $table.sharesCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PoetryNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PoetryNotesTable> {
  $$PoetryNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get noteType =>
      $composableBuilder(column: $table.noteType, builder: (column) => column);

  GeneratedColumn<String> get noteCategory => $composableBuilder(
      column: $table.noteCategory, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get inspiration => $composableBuilder(
      column: $table.inspiration, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get relatedPoemIds => $composableBuilder(
      column: $table.relatedPoemIds, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => column);

  GeneratedColumn<bool> get isPublic =>
      $composableBuilder(column: $table.isPublic, builder: (column) => column);

  GeneratedColumn<int> get viewsCount => $composableBuilder(
      column: $table.viewsCount, builder: (column) => column);

  GeneratedColumn<int> get sharesCount => $composableBuilder(
      column: $table.sharesCount, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PoetryNotesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PoetryNotesTable,
    PoetryNoteEntity,
    $$PoetryNotesTableFilterComposer,
    $$PoetryNotesTableOrderingComposer,
    $$PoetryNotesTableAnnotationComposer,
    $$PoetryNotesTableCreateCompanionBuilder,
    $$PoetryNotesTableUpdateCompanionBuilder,
    (PoetryNoteEntity, $$PoetryNotesTableReferences),
    PoetryNoteEntity,
    PrefetchHooks Function({bool userId})> {
  $$PoetryNotesTableTableManager(_$AppDatabase db, $PoetryNotesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PoetryNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PoetryNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PoetryNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String> noteType = const Value.absent(),
            Value<String> noteCategory = const Value.absent(),
            Value<String?> mood = const Value.absent(),
            Value<String?> inspiration = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<String> relatedPoemIds = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<bool> isPublic = const Value.absent(),
            Value<int> viewsCount = const Value.absent(),
            Value<int> sharesCount = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PoetryNotesCompanion(
            id: id,
            userId: userId,
            title: title,
            content: content,
            noteType: noteType,
            noteCategory: noteCategory,
            mood: mood,
            inspiration: inspiration,
            tags: tags,
            relatedPoemIds: relatedPoemIds,
            isFavorite: isFavorite,
            isPublic: isPublic,
            viewsCount: viewsCount,
            sharesCount: sharesCount,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String title,
            required String content,
            Value<String> noteType = const Value.absent(),
            Value<String> noteCategory = const Value.absent(),
            Value<String?> mood = const Value.absent(),
            Value<String?> inspiration = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<String> relatedPoemIds = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<bool> isPublic = const Value.absent(),
            Value<int> viewsCount = const Value.absent(),
            Value<int> sharesCount = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PoetryNotesCompanion.insert(
            id: id,
            userId: userId,
            title: title,
            content: content,
            noteType: noteType,
            noteCategory: noteCategory,
            mood: mood,
            inspiration: inspiration,
            tags: tags,
            relatedPoemIds: relatedPoemIds,
            isFavorite: isFavorite,
            isPublic: isPublic,
            viewsCount: viewsCount,
            sharesCount: sharesCount,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PoetryNotesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$PoetryNotesTableReferences._userIdTable(db),
                    referencedColumn:
                        $$PoetryNotesTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PoetryNotesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PoetryNotesTable,
    PoetryNoteEntity,
    $$PoetryNotesTableFilterComposer,
    $$PoetryNotesTableOrderingComposer,
    $$PoetryNotesTableAnnotationComposer,
    $$PoetryNotesTableCreateCompanionBuilder,
    $$PoetryNotesTableUpdateCompanionBuilder,
    (PoetryNoteEntity, $$PoetryNotesTableReferences),
    PoetryNoteEntity,
    PrefetchHooks Function({bool userId})>;
typedef $$CollectionsTableCreateCompanionBuilder = CollectionsCompanion
    Function({
  required String id,
  required String userId,
  required String title,
  Value<String> description,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  required int createdAt,
  required int updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$CollectionsTableUpdateCompanionBuilder = CollectionsCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> title,
  Value<String> description,
  Value<bool> isDeleted,
  Value<int?> deletedAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> version,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$CollectionsTableReferences
    extends BaseReferences<_$AppDatabase, $CollectionsTable, CollectionEntity> {
  $$CollectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.collections.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CollectionPoemsTable, List<CollectionPoemEntity>>
      _collectionPoemsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.collectionPoems,
              aliasName: $_aliasNameGenerator(
                  db.collections.id, db.collectionPoems.collectionId));

  $$CollectionPoemsTableProcessedTableManager get collectionPoemsRefs {
    final manager =
        $$CollectionPoemsTableTableManager($_db, $_db.collectionPoems).filter(
            (f) => f.collectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_collectionPoemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> collectionPoemsRefs(
      Expression<bool> Function($$CollectionPoemsTableFilterComposer f) f) {
    final $$CollectionPoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collectionPoems,
        getReferencedColumn: (t) => t.collectionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionPoemsTableFilterComposer(
              $db: $db,
              $table: $db.collectionPoems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> collectionPoemsRefs<T extends Object>(
      Expression<T> Function($$CollectionPoemsTableAnnotationComposer a) f) {
    final $$CollectionPoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.collectionPoems,
        getReferencedColumn: (t) => t.collectionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionPoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.collectionPoems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CollectionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CollectionsTable,
    CollectionEntity,
    $$CollectionsTableFilterComposer,
    $$CollectionsTableOrderingComposer,
    $$CollectionsTableAnnotationComposer,
    $$CollectionsTableCreateCompanionBuilder,
    $$CollectionsTableUpdateCompanionBuilder,
    (CollectionEntity, $$CollectionsTableReferences),
    CollectionEntity,
    PrefetchHooks Function({bool userId, bool collectionPoemsRefs})> {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CollectionsCompanion(
            id: id,
            userId: userId,
            title: title,
            description: description,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String title,
            Value<String> description = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> version = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CollectionsCompanion.insert(
            id: id,
            userId: userId,
            title: title,
            description: description,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: version,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CollectionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {userId = false, collectionPoemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (collectionPoemsRefs) db.collectionPoems
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$CollectionsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$CollectionsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (collectionPoemsRefs)
                    await $_getPrefetchedData<CollectionEntity,
                            $CollectionsTable, CollectionPoemEntity>(
                        currentTable: table,
                        referencedTable: $$CollectionsTableReferences
                            ._collectionPoemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CollectionsTableReferences(db, table, p0)
                                .collectionPoemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.collectionId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CollectionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CollectionsTable,
    CollectionEntity,
    $$CollectionsTableFilterComposer,
    $$CollectionsTableOrderingComposer,
    $$CollectionsTableAnnotationComposer,
    $$CollectionsTableCreateCompanionBuilder,
    $$CollectionsTableUpdateCompanionBuilder,
    (CollectionEntity, $$CollectionsTableReferences),
    CollectionEntity,
    PrefetchHooks Function({bool userId, bool collectionPoemsRefs})>;
typedef $$CollectionPoemsTableCreateCompanionBuilder = CollectionPoemsCompanion
    Function({
  required String collectionId,
  required String poemId,
  required int addedAt,
  Value<int> rowid,
});
typedef $$CollectionPoemsTableUpdateCompanionBuilder = CollectionPoemsCompanion
    Function({
  Value<String> collectionId,
  Value<String> poemId,
  Value<int> addedAt,
  Value<int> rowid,
});

final class $$CollectionPoemsTableReferences extends BaseReferences<
    _$AppDatabase, $CollectionPoemsTable, CollectionPoemEntity> {
  $$CollectionPoemsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CollectionsTable _collectionIdTable(_$AppDatabase db) =>
      db.collections.createAlias($_aliasNameGenerator(
          db.collectionPoems.collectionId, db.collections.id));

  $$CollectionsTableProcessedTableManager get collectionId {
    final $_column = $_itemColumn<String>('collection_id')!;

    final manager = $$CollectionsTableTableManager($_db, $_db.collections)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_collectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PoemsTable _poemIdTable(_$AppDatabase db) => db.poems.createAlias(
      $_aliasNameGenerator(db.collectionPoems.poemId, db.poems.id));

  $$PoemsTableProcessedTableManager get poemId {
    final $_column = $_itemColumn<String>('poem_id')!;

    final manager = $$PoemsTableTableManager($_db, $_db.poems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_poemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CollectionPoemsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionPoemsTable> {
  $$CollectionPoemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnFilters(column));

  $$CollectionsTableFilterComposer get collectionId {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.collectionId,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableFilterComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PoemsTableFilterComposer get poemId {
    final $$PoemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableFilterComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CollectionPoemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionPoemsTable> {
  $$CollectionPoemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  $$CollectionsTableOrderingComposer get collectionId {
    final $$CollectionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.collectionId,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableOrderingComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PoemsTableOrderingComposer get poemId {
    final $$PoemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableOrderingComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CollectionPoemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionPoemsTable> {
  $$CollectionPoemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$CollectionsTableAnnotationComposer get collectionId {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.collectionId,
        referencedTable: $db.collections,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CollectionsTableAnnotationComposer(
              $db: $db,
              $table: $db.collections,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PoemsTableAnnotationComposer get poemId {
    final $$PoemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.poemId,
        referencedTable: $db.poems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PoemsTableAnnotationComposer(
              $db: $db,
              $table: $db.poems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CollectionPoemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CollectionPoemsTable,
    CollectionPoemEntity,
    $$CollectionPoemsTableFilterComposer,
    $$CollectionPoemsTableOrderingComposer,
    $$CollectionPoemsTableAnnotationComposer,
    $$CollectionPoemsTableCreateCompanionBuilder,
    $$CollectionPoemsTableUpdateCompanionBuilder,
    (CollectionPoemEntity, $$CollectionPoemsTableReferences),
    CollectionPoemEntity,
    PrefetchHooks Function({bool collectionId, bool poemId})> {
  $$CollectionPoemsTableTableManager(
      _$AppDatabase db, $CollectionPoemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionPoemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionPoemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionPoemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> collectionId = const Value.absent(),
            Value<String> poemId = const Value.absent(),
            Value<int> addedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CollectionPoemsCompanion(
            collectionId: collectionId,
            poemId: poemId,
            addedAt: addedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String collectionId,
            required String poemId,
            required int addedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CollectionPoemsCompanion.insert(
            collectionId: collectionId,
            poemId: poemId,
            addedAt: addedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CollectionPoemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({collectionId = false, poemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (collectionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.collectionId,
                    referencedTable:
                        $$CollectionPoemsTableReferences._collectionIdTable(db),
                    referencedColumn: $$CollectionPoemsTableReferences
                        ._collectionIdTable(db)
                        .id,
                  ) as T;
                }
                if (poemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.poemId,
                    referencedTable:
                        $$CollectionPoemsTableReferences._poemIdTable(db),
                    referencedColumn:
                        $$CollectionPoemsTableReferences._poemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CollectionPoemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CollectionPoemsTable,
    CollectionPoemEntity,
    $$CollectionPoemsTableFilterComposer,
    $$CollectionPoemsTableOrderingComposer,
    $$CollectionPoemsTableAnnotationComposer,
    $$CollectionPoemsTableCreateCompanionBuilder,
    $$CollectionPoemsTableUpdateCompanionBuilder,
    (CollectionPoemEntity, $$CollectionPoemsTableReferences),
    CollectionPoemEntity,
    PrefetchHooks Function({bool collectionId, bool poemId})>;
typedef $$DraftsTableCreateCompanionBuilder = DraftsCompanion Function({
  required String id,
  required String userId,
  Value<String> title,
  Value<String> content,
  Value<String> poemType,
  Value<String?> mediaPath,
  required int createdAt,
  required int updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$DraftsTableUpdateCompanionBuilder = DraftsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> title,
  Value<String> content,
  Value<String> poemType,
  Value<String?> mediaPath,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$DraftsTableReferences
    extends BaseReferences<_$AppDatabase, $DraftsTable, DraftEntity> {
  $$DraftsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias($_aliasNameGenerator(db.drafts.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DraftsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poemType => $composableBuilder(
      column: $table.poemType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mediaPath => $composableBuilder(
      column: $table.mediaPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poemType => $composableBuilder(
      column: $table.poemType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mediaPath => $composableBuilder(
      column: $table.mediaPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get poemType =>
      $composableBuilder(column: $table.poemType, builder: (column) => column);

  GeneratedColumn<String> get mediaPath =>
      $composableBuilder(column: $table.mediaPath, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DraftsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DraftsTable,
    DraftEntity,
    $$DraftsTableFilterComposer,
    $$DraftsTableOrderingComposer,
    $$DraftsTableAnnotationComposer,
    $$DraftsTableCreateCompanionBuilder,
    $$DraftsTableUpdateCompanionBuilder,
    (DraftEntity, $$DraftsTableReferences),
    DraftEntity,
    PrefetchHooks Function({bool userId})> {
  $$DraftsTableTableManager(_$AppDatabase db, $DraftsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String> poemType = const Value.absent(),
            Value<String?> mediaPath = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DraftsCompanion(
            id: id,
            userId: userId,
            title: title,
            content: content,
            poemType: poemType,
            mediaPath: mediaPath,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            Value<String> title = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String> poemType = const Value.absent(),
            Value<String?> mediaPath = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<String> syncStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DraftsCompanion.insert(
            id: id,
            userId: userId,
            title: title,
            content: content,
            poemType: poemType,
            mediaPath: mediaPath,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncStatus: syncStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$DraftsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable: $$DraftsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$DraftsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DraftsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DraftsTable,
    DraftEntity,
    $$DraftsTableFilterComposer,
    $$DraftsTableOrderingComposer,
    $$DraftsTableAnnotationComposer,
    $$DraftsTableCreateCompanionBuilder,
    $$DraftsTableUpdateCompanionBuilder,
    (DraftEntity, $$DraftsTableReferences),
    DraftEntity,
    PrefetchHooks Function({bool userId})>;
typedef $$SearchHistoryTableCreateCompanionBuilder = SearchHistoryCompanion
    Function({
  required String id,
  required String userId,
  required String query,
  required int createdAt,
  Value<int> rowid,
});
typedef $$SearchHistoryTableUpdateCompanionBuilder = SearchHistoryCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> query,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$SearchHistoryTableReferences extends BaseReferences<_$AppDatabase,
    $SearchHistoryTable, SearchHistoryEntity> {
  $$SearchHistoryTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users
      .createAlias($_aliasNameGenerator(db.searchHistory.userId, db.users.id));

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager($_db, $_db.users)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SearchHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get query => $composableBuilder(
      column: $table.query, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableFilterComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SearchHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get query => $composableBuilder(
      column: $table.query, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableOrderingComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SearchHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsersTableAnnotationComposer(
              $db: $db,
              $table: $db.users,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SearchHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SearchHistoryTable,
    SearchHistoryEntity,
    $$SearchHistoryTableFilterComposer,
    $$SearchHistoryTableOrderingComposer,
    $$SearchHistoryTableAnnotationComposer,
    $$SearchHistoryTableCreateCompanionBuilder,
    $$SearchHistoryTableUpdateCompanionBuilder,
    (SearchHistoryEntity, $$SearchHistoryTableReferences),
    SearchHistoryEntity,
    PrefetchHooks Function({bool userId})> {
  $$SearchHistoryTableTableManager(_$AppDatabase db, $SearchHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SearchHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> query = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SearchHistoryCompanion(
            id: id,
            userId: userId,
            query: query,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String query,
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SearchHistoryCompanion.insert(
            id: id,
            userId: userId,
            query: query,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SearchHistoryTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$SearchHistoryTableReferences._userIdTable(db),
                    referencedColumn:
                        $$SearchHistoryTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SearchHistoryTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SearchHistoryTable,
    SearchHistoryEntity,
    $$SearchHistoryTableFilterComposer,
    $$SearchHistoryTableOrderingComposer,
    $$SearchHistoryTableAnnotationComposer,
    $$SearchHistoryTableCreateCompanionBuilder,
    $$SearchHistoryTableUpdateCompanionBuilder,
    (SearchHistoryEntity, $$SearchHistoryTableReferences),
    SearchHistoryEntity,
    PrefetchHooks Function({bool userId})>;
typedef $$SyncQueueTableCreateCompanionBuilder = SyncQueueCompanion Function({
  required String id,
  required String entityType,
  required String entityId,
  required String operation,
  required String payload,
  Value<int> priority,
  required int createdAt,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<String> status,
  Value<int?> sentAt,
  Value<int?> lastAttemptAt,
  Value<String?> userId,
  Value<int> rowid,
});
typedef $$SyncQueueTableUpdateCompanionBuilder = SyncQueueCompanion Function({
  Value<String> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> operation,
  Value<String> payload,
  Value<int> priority,
  Value<int> createdAt,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<String> status,
  Value<int?> sentAt,
  Value<int?> lastAttemptAt,
  Value<String?> userId,
  Value<int> rowid,
});

class $$SyncQueueTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sentAt => $composableBuilder(
      column: $table.sentAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sentAt => $composableBuilder(
      column: $table.sentAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<int> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);
}

class $$SyncQueueTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncQueueTable,
    SyncQueueItem,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueItem,
      BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueItem>
    ),
    SyncQueueItem,
    PrefetchHooks Function()> {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> sentAt = const Value.absent(),
            Value<int?> lastAttemptAt = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncQueueCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payload: payload,
            priority: priority,
            createdAt: createdAt,
            retryCount: retryCount,
            lastError: lastError,
            status: status,
            sentAt: sentAt,
            lastAttemptAt: lastAttemptAt,
            userId: userId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String entityType,
            required String entityId,
            required String operation,
            required String payload,
            Value<int> priority = const Value.absent(),
            required int createdAt,
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> sentAt = const Value.absent(),
            Value<int?> lastAttemptAt = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncQueueCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payload: payload,
            priority: priority,
            createdAt: createdAt,
            retryCount: retryCount,
            lastError: lastError,
            status: status,
            sentAt: sentAt,
            lastAttemptAt: lastAttemptAt,
            userId: userId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncQueueTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncQueueTable,
    SyncQueueItem,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueItem,
      BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueItem>
    ),
    SyncQueueItem,
    PrefetchHooks Function()>;
typedef $$SyncMetadataTableCreateCompanionBuilder = SyncMetadataCompanion
    Function({
  required String entityType,
  Value<int?> lastSyncedAt,
  Value<String?> lastSyncCursor,
  Value<String> lastSyncStatus,
  Value<int?> lastErrorAt,
  Value<int> rowid,
});
typedef $$SyncMetadataTableUpdateCompanionBuilder = SyncMetadataCompanion
    Function({
  Value<String> entityType,
  Value<int?> lastSyncedAt,
  Value<String?> lastSyncCursor,
  Value<String> lastSyncStatus,
  Value<int?> lastErrorAt,
  Value<int> rowid,
});

class $$SyncMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastSyncCursor => $composableBuilder(
      column: $table.lastSyncCursor,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastSyncStatus => $composableBuilder(
      column: $table.lastSyncStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastErrorAt => $composableBuilder(
      column: $table.lastErrorAt, builder: (column) => ColumnFilters(column));
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastSyncCursor => $composableBuilder(
      column: $table.lastSyncCursor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastSyncStatus => $composableBuilder(
      column: $table.lastSyncStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastErrorAt => $composableBuilder(
      column: $table.lastErrorAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<int> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<String> get lastSyncCursor => $composableBuilder(
      column: $table.lastSyncCursor, builder: (column) => column);

  GeneratedColumn<String> get lastSyncStatus => $composableBuilder(
      column: $table.lastSyncStatus, builder: (column) => column);

  GeneratedColumn<int> get lastErrorAt => $composableBuilder(
      column: $table.lastErrorAt, builder: (column) => column);
}

class $$SyncMetadataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMetadataTable,
    SyncMetadataEntity,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataEntity,
      BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataEntity>
    ),
    SyncMetadataEntity,
    PrefetchHooks Function()> {
  $$SyncMetadataTableTableManager(_$AppDatabase db, $SyncMetadataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> entityType = const Value.absent(),
            Value<int?> lastSyncedAt = const Value.absent(),
            Value<String?> lastSyncCursor = const Value.absent(),
            Value<String> lastSyncStatus = const Value.absent(),
            Value<int?> lastErrorAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion(
            entityType: entityType,
            lastSyncedAt: lastSyncedAt,
            lastSyncCursor: lastSyncCursor,
            lastSyncStatus: lastSyncStatus,
            lastErrorAt: lastErrorAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String entityType,
            Value<int?> lastSyncedAt = const Value.absent(),
            Value<String?> lastSyncCursor = const Value.absent(),
            Value<String> lastSyncStatus = const Value.absent(),
            Value<int?> lastErrorAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion.insert(
            entityType: entityType,
            lastSyncedAt: lastSyncedAt,
            lastSyncCursor: lastSyncCursor,
            lastSyncStatus: lastSyncStatus,
            lastErrorAt: lastErrorAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetadataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMetadataTable,
    SyncMetadataEntity,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataEntity,
      BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataEntity>
    ),
    SyncMetadataEntity,
    PrefetchHooks Function()>;
typedef $$SyncConflictsTableCreateCompanionBuilder = SyncConflictsCompanion
    Function({
  required String id,
  required String entityType,
  required String entityId,
  required String localPayload,
  required String remotePayload,
  required int detectedAt,
  Value<String> resolution,
  Value<int?> resolvedAt,
  Value<int> rowid,
});
typedef $$SyncConflictsTableUpdateCompanionBuilder = SyncConflictsCompanion
    Function({
  Value<String> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> localPayload,
  Value<String> remotePayload,
  Value<int> detectedAt,
  Value<String> resolution,
  Value<int?> resolvedAt,
  Value<int> rowid,
});

class $$SyncConflictsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPayload => $composableBuilder(
      column: $table.localPayload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remotePayload => $composableBuilder(
      column: $table.remotePayload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get detectedAt => $composableBuilder(
      column: $table.detectedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resolution => $composableBuilder(
      column: $table.resolution, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncConflictsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPayload => $composableBuilder(
      column: $table.localPayload,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remotePayload => $composableBuilder(
      column: $table.remotePayload,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get detectedAt => $composableBuilder(
      column: $table.detectedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resolution => $composableBuilder(
      column: $table.resolution, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncConflictsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get localPayload => $composableBuilder(
      column: $table.localPayload, builder: (column) => column);

  GeneratedColumn<String> get remotePayload => $composableBuilder(
      column: $table.remotePayload, builder: (column) => column);

  GeneratedColumn<int> get detectedAt => $composableBuilder(
      column: $table.detectedAt, builder: (column) => column);

  GeneratedColumn<String> get resolution => $composableBuilder(
      column: $table.resolution, builder: (column) => column);

  GeneratedColumn<int> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => column);
}

class $$SyncConflictsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncConflictsTable,
    SyncConflictEntity,
    $$SyncConflictsTableFilterComposer,
    $$SyncConflictsTableOrderingComposer,
    $$SyncConflictsTableAnnotationComposer,
    $$SyncConflictsTableCreateCompanionBuilder,
    $$SyncConflictsTableUpdateCompanionBuilder,
    (
      SyncConflictEntity,
      BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflictEntity>
    ),
    SyncConflictEntity,
    PrefetchHooks Function()> {
  $$SyncConflictsTableTableManager(_$AppDatabase db, $SyncConflictsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> localPayload = const Value.absent(),
            Value<String> remotePayload = const Value.absent(),
            Value<int> detectedAt = const Value.absent(),
            Value<String> resolution = const Value.absent(),
            Value<int?> resolvedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncConflictsCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            localPayload: localPayload,
            remotePayload: remotePayload,
            detectedAt: detectedAt,
            resolution: resolution,
            resolvedAt: resolvedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String entityType,
            required String entityId,
            required String localPayload,
            required String remotePayload,
            required int detectedAt,
            Value<String> resolution = const Value.absent(),
            Value<int?> resolvedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncConflictsCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            localPayload: localPayload,
            remotePayload: remotePayload,
            detectedAt: detectedAt,
            resolution: resolution,
            resolvedAt: resolvedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncConflictsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncConflictsTable,
    SyncConflictEntity,
    $$SyncConflictsTableFilterComposer,
    $$SyncConflictsTableOrderingComposer,
    $$SyncConflictsTableAnnotationComposer,
    $$SyncConflictsTableCreateCompanionBuilder,
    $$SyncConflictsTableUpdateCompanionBuilder,
    (
      SyncConflictEntity,
      BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflictEntity>
    ),
    SyncConflictEntity,
    PrefetchHooks Function()>;
typedef $$MigrationLogTableCreateCompanionBuilder = MigrationLogCompanion
    Function({
  Value<int> id,
  required String source,
  required String entityType,
  Value<String?> entityId,
  Value<String> status,
  Value<String?> error,
  required int migratedAt,
});
typedef $$MigrationLogTableUpdateCompanionBuilder = MigrationLogCompanion
    Function({
  Value<int> id,
  Value<String> source,
  Value<String> entityType,
  Value<String?> entityId,
  Value<String> status,
  Value<String?> error,
  Value<int> migratedAt,
});

class $$MigrationLogTableFilterComposer
    extends Composer<_$AppDatabase, $MigrationLogTable> {
  $$MigrationLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get migratedAt => $composableBuilder(
      column: $table.migratedAt, builder: (column) => ColumnFilters(column));
}

class $$MigrationLogTableOrderingComposer
    extends Composer<_$AppDatabase, $MigrationLogTable> {
  $$MigrationLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error => $composableBuilder(
      column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get migratedAt => $composableBuilder(
      column: $table.migratedAt, builder: (column) => ColumnOrderings(column));
}

class $$MigrationLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $MigrationLogTable> {
  $$MigrationLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get migratedAt => $composableBuilder(
      column: $table.migratedAt, builder: (column) => column);
}

class $$MigrationLogTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MigrationLogTable,
    MigrationLogEntry,
    $$MigrationLogTableFilterComposer,
    $$MigrationLogTableOrderingComposer,
    $$MigrationLogTableAnnotationComposer,
    $$MigrationLogTableCreateCompanionBuilder,
    $$MigrationLogTableUpdateCompanionBuilder,
    (
      MigrationLogEntry,
      BaseReferences<_$AppDatabase, $MigrationLogTable, MigrationLogEntry>
    ),
    MigrationLogEntry,
    PrefetchHooks Function()> {
  $$MigrationLogTableTableManager(_$AppDatabase db, $MigrationLogTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MigrationLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MigrationLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MigrationLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String?> entityId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> error = const Value.absent(),
            Value<int> migratedAt = const Value.absent(),
          }) =>
              MigrationLogCompanion(
            id: id,
            source: source,
            entityType: entityType,
            entityId: entityId,
            status: status,
            error: error,
            migratedAt: migratedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String source,
            required String entityType,
            Value<String?> entityId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> error = const Value.absent(),
            required int migratedAt,
          }) =>
              MigrationLogCompanion.insert(
            id: id,
            source: source,
            entityType: entityType,
            entityId: entityId,
            status: status,
            error: error,
            migratedAt: migratedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MigrationLogTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MigrationLogTable,
    MigrationLogEntry,
    $$MigrationLogTableFilterComposer,
    $$MigrationLogTableOrderingComposer,
    $$MigrationLogTableAnnotationComposer,
    $$MigrationLogTableCreateCompanionBuilder,
    $$MigrationLogTableUpdateCompanionBuilder,
    (
      MigrationLogEntry,
      BaseReferences<_$AppDatabase, $MigrationLogTable, MigrationLogEntry>
    ),
    MigrationLogEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$LocalSessionsTableTableManager get localSessions =>
      $$LocalSessionsTableTableManager(_db, _db.localSessions);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$PoemsTableTableManager get poems =>
      $$PoemsTableTableManager(_db, _db.poems);
  $$PoemMediaTableTableManager get poemMedia =>
      $$PoemMediaTableTableManager(_db, _db.poemMedia);
  $$CommentsTableTableManager get comments =>
      $$CommentsTableTableManager(_db, _db.comments);
  $$CommentLikesTableTableManager get commentLikes =>
      $$CommentLikesTableTableManager(_db, _db.commentLikes);
  $$LikesTableTableManager get likes =>
      $$LikesTableTableManager(_db, _db.likes);
  $$SavedPoemsTableTableManager get savedPoems =>
      $$SavedPoemsTableTableManager(_db, _db.savedPoems);
  $$SharesTableTableManager get shares =>
      $$SharesTableTableManager(_db, _db.shares);
  $$ViewsTableTableManager get views =>
      $$ViewsTableTableManager(_db, _db.views);
  $$FollowsTableTableManager get follows =>
      $$FollowsTableTableManager(_db, _db.follows);
  $$NotificationsTableTableManager get notifications =>
      $$NotificationsTableTableManager(_db, _db.notifications);
  $$PoetryNotesTableTableManager get poetryNotes =>
      $$PoetryNotesTableTableManager(_db, _db.poetryNotes);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$CollectionPoemsTableTableManager get collectionPoems =>
      $$CollectionPoemsTableTableManager(_db, _db.collectionPoems);
  $$DraftsTableTableManager get drafts =>
      $$DraftsTableTableManager(_db, _db.drafts);
  $$SearchHistoryTableTableManager get searchHistory =>
      $$SearchHistoryTableTableManager(_db, _db.searchHistory);
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
  $$SyncConflictsTableTableManager get syncConflicts =>
      $$SyncConflictsTableTableManager(_db, _db.syncConflicts);
  $$MigrationLogTableTableManager get migrationLog =>
      $$MigrationLogTableTableManager(_db, _db.migrationLog);
}
