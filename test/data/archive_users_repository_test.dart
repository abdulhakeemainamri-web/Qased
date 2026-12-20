import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';

import 'repository_test_base.dart';

void main() {
  late RepoTestEnv env;

  setUp(() async {
    env = await RepoTestEnv.create();
  });

  tearDown(() {
    env.dispose();
  });

  PoetryNote sampleNote({String id = 'note-1', String title = 'ملاحظة'}) {
    return PoetryNote(
      id: id,
      userId: 'user-1',
      title: title,
      content: 'محتوى الملاحظة',
      type: NoteType.draft,
      category: NoteCategory.personal,
      createdAt: DateTime.utc(2026, 1, 5),
      updatedAt: DateTime.utc(2026, 1, 5),
      tags: const ['أفكار'],
      isFavorite: false,
      inspiration: null,
      relatedPoemIds: const [],
      viewsCount: 0,
      sharesCount: 0,
      isPublic: false,
    );
  }

  group('ArchiveRepository — الملاحظات', () {
    test('saveNote: إنشاء محلي + طابور + رفع', () async {
      final repo = env.locator.archiveRepository;
      await repo.saveNote(sampleNote());

      final notes = await env.db.select(env.db.poetryNotes).get();
      expect(notes, hasLength(1));
      expect(notes.single.syncStatus, 'synced');

      final queue = await env.queueRows();
      expect(queue.single.entityType, 'poetry_note');
      expect(queue.single.operation, 'create');
      expect(queue.single.status, 'done');
      expect(env.cloud.calls, contains('createNote:note-1'));
    });

    test('تعديل ملاحظة: زيادة الإصدار + عملية update', () async {
      final repo = env.locator.archiveRepository;
      await repo.saveNote(sampleNote());
      await repo.saveNote(sampleNote(title: 'عنوان محدث'));

      final row = await (env.db.select(env.db.poetryNotes)
            ..where((n) => n.id.equals('note-1')))
          .getSingle();
      expect(row.title, 'عنوان محدث');
      expect(row.version, 2);

      final queue = await env.queueRows();
      expect(queue.where((q) => q.operation == 'update'), hasLength(1));
      expect(env.cloud.calls, contains('updateNote:note-1'));
    });

    test('deleteNote: tombstone + رفع حذف', () async {
      final repo = env.locator.archiveRepository;
      await repo.saveNote(sampleNote());
      await repo.deleteNote('note-1');

      final row = await (env.db.select(env.db.poetryNotes)
            ..where((n) => n.id.equals('note-1')))
          .getSingle();
      expect(row.isDeleted, isTrue);

      final visible = await repo.getNote('note-1');
      expect(visible, isNull, reason: 'المحذوف لا يُقرأ');

      expect(env.cloud.calls, contains('deleteNote:note-1'));
    });

    test('المجموعات: محلية localOnly — بلا طابور مزامنة (موثق)', () async {
      final repo = env.locator.archiveRepository;
      await repo.createCollection('أغانيي');

      final collections = await env.db.select(env.db.collections).get();
      expect(collections, hasLength(1));
      expect(collections.single.syncStatus, 'local_only');

      final queue = await env.queueRows();
      expect(queue, isEmpty, reason: 'لا سحاب للمجموعات حاليًا');
      expect(env.cloud.calls, isEmpty);
    });
  });

  group('UsersRepository — المستخدمون والإعدادات', () {
    UserModel sampleUser() => UserModel(
          id: 'user-1',
          name: 'مستخدم',
          email: 'u@example.com',
          avatar: '',
          userType: UserType.reader,
          createdAt: DateTime.utc(2026, 1, 1),
          poeticSchools: const [],
        );

    test('saveProfile: محلي فورًا + طابور update + رفع', () async {
      final repo = env.locator.usersRepository;
      await repo.saveProfile(sampleUser());

      final row = await (env.db.select(env.db.users)
            ..where((u) => u.id.equals('user-1')))
          .getSingle();
      expect(row.name, 'مستخدم');
      expect(row.syncStatus, 'synced');

      final queue = await env.queueRows();
      expect(queue.single.entityType, 'user');
      expect(queue.single.operation, 'update');
      expect(queue.single.status, 'done');
      expect(env.cloud.calls, contains('updateUser:user-1'));
    });

    test('refreshUser: سحابة → SQLite كـ synced', () async {
      env.cloud.userToReturn = sampleUser().copyWith(name: 'من السحابة');

      final repo = env.locator.usersRepository;
      final result = await repo.refreshUser('user-1');

      expect(result?.name, 'من السحابة');
      final row = await (env.db.select(env.db.users)
            ..where((u) => u.id.equals('user-1')))
          .getSingle();
      expect(row.syncStatus, 'synced');
      expect(env.cloud.calls, contains('getUser:user-1'));
    });

    test('putSetting: تحديث فوري + رفع المفتاح', () async {
      final repo = env.locator.usersRepository;

      await repo.putSetting('user-1', 'isDarkMode', 'true');
      final settings = await repo.getSettings('user-1');
      expect(settings['isDarkMode'], 'true');

      final queue = await env.queueRows();
      expect(queue.single.entityType, 'settings');
      expect(queue.single.status, 'done');
      expect(env.cloud.calls, contains('putSetting:user-1:isDarkMode=true'));
    });

    test('refreshSettings: من السحابة كـ synced بلا طابور', () async {
      env.cloud.settingsToReturn = {'isDarkMode': 'true', 'showEmail': 'false'};

      final repo = env.locator.usersRepository;
      await repo.refreshSettings('user-1');

      final settings = await repo.getSettings('user-1');
      expect(settings['isDarkMode'], 'true');
      expect(settings['showEmail'], 'false');

      final rows = await env.db.select(env.db.userSettings).get();
      expect(rows.every((r) => r.syncStatus == 'synced'), isTrue);
      expect(env.queueRows(), completion(isEmpty));
    });
  });
}
