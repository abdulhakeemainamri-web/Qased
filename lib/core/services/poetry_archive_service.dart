import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qased/core/models/poetry_note_model.dart';

class PoetryArchiveService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? '';

  bool get isAuthenticated => _auth.currentUser != null;

  Future<void> addNote(PoetryNote note) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    await _firestore
        .collection('poetry_notes')
        .doc(note.id)
        .set(note.toJson());
  }

  Future<void> updateNote(PoetryNote note) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    final updatedNote = note.copyWith(updatedAt: DateTime.now());
    await _firestore
        .collection('poetry_notes')
        .doc(note.id)
        .update(updatedNote.toJson());
  }

  Future<void> deleteNote(String noteId) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    await _firestore
        .collection('poetry_notes')
        .doc(noteId)
        .delete();
  }

  Future<PoetryNote?> getNote(String noteId) async {
    if (!isAuthenticated) return null;

    final doc = await _firestore
        .collection('poetry_notes')
        .doc(noteId)
        .get();

    if (!doc.exists) return null;

    return PoetryNote.fromJson({...doc.data() ?? {}, 'id': doc.id});
  }

  Future<List<PoetryNote>> getUserNotes() async {
    if (!isAuthenticated) return [];

    final snapshot = await _firestore
        .collection('poetry_notes')
        .where('userId', isEqualTo: _userId)
        .orderBy('updatedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PoetryNote.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<List<PoetryNote>> getNotesByCategory(NoteCategory category) async {
    if (!isAuthenticated) return [];

    final categoryStr = category.toString().split('.').last;

    final snapshot = await _firestore
        .collection('poetry_notes')
        .where('userId', isEqualTo: _userId)
        .where('category', isEqualTo: categoryStr)
        .orderBy('updatedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PoetryNote.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<List<PoetryNote>> getNotesByType(NoteType type) async {
    if (!isAuthenticated) return [];

    final typeStr = type.toString().split('.').last;

    final snapshot = await _firestore
        .collection('poetry_notes')
        .where('userId', isEqualTo: _userId)
        .where('type', isEqualTo: typeStr)
        .orderBy('updatedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PoetryNote.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<List<PoetryNote>> searchNotes(String query) async {
    if (!isAuthenticated) return [];
    if (query.isEmpty) return getUserNotes();

    final allNotes = await getUserNotes();

    return allNotes.where((note) {
      final searchQuery = query.toLowerCase();
      return note.title.toLowerCase().contains(searchQuery) ||
          note.content.toLowerCase().contains(searchQuery) ||
          note.tags.any((tag) => tag.toLowerCase().contains(searchQuery)) ||
          (note.mood?.toLowerCase().contains(searchQuery) ?? false) ||
          (note.inspiration?.toLowerCase().contains(searchQuery) ?? false);
    }).toList();
  }

  Future<List<PoetryNote>> getFavoriteNotes() async {
    if (!isAuthenticated) return [];

    final snapshot = await _firestore
        .collection('poetry_notes')
        .where('userId', isEqualTo: _userId)
        .where('isFavorite', isEqualTo: true)
        .orderBy('updatedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PoetryNote.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<void> toggleFavorite(String noteId, bool isFavorite) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    await _firestore
        .collection('poetry_notes')
        .doc(noteId)
        .update({
          'isFavorite': isFavorite,
          'updatedAt': Timestamp.now(),
        });
  }

  Stream<List<PoetryNote>> streamUserNotes() {
    if (!isAuthenticated) {
      return Stream.value([]);
    }

    return _firestore
        .collection('poetry_notes')
        .where('userId', isEqualTo: _userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PoetryNote.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<List<PoetryNote>> streamNotesByCategory(NoteCategory category) {
    if (!isAuthenticated) {
      return Stream.value([]);
    }

    final categoryStr = category.toString().split('.').last;

    return _firestore
        .collection('poetry_notes')
        .where('userId', isEqualTo: _userId)
        .where('category', isEqualTo: categoryStr)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PoetryNote.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<void> addTagToNote(String noteId, String tag) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    final doc = await _firestore.collection('poetry_notes').doc(noteId).get();
    if (!doc.exists) throw Exception('الملاحظة غير موجودة');

    final note = PoetryNote.fromJson({...doc.data() ?? {}, 'id': doc.id});
    if (!note.tags.contains(tag)) {
      final updatedTags = [...note.tags, tag];
      await _firestore.collection('poetry_notes').doc(noteId).update({
        'tags': updatedTags,
        'updatedAt': Timestamp.now(),
      });
    }
  }

  Future<void> removeTagFromNote(String noteId, String tag) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    final doc = await _firestore.collection('poetry_notes').doc(noteId).get();
    if (!doc.exists) throw Exception('الملاحظة غير موجودة');

    final note = PoetryNote.fromJson({...doc.data() ?? {}, 'id': doc.id});
    final updatedTags = note.tags.where((t) => t != tag).toList();
    await _firestore.collection('poetry_notes').doc(noteId).update({
      'tags': updatedTags,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<int> getNotesCount() async {
    if (!isAuthenticated) return 0;

    final snapshot = await _firestore
        .collection('poetry_notes')
        .where('userId', isEqualTo: _userId)
        .count()
        .get();

    return snapshot.count ?? 0;
  }

  Future<void> togglePublic(String noteId, bool isPublic) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    await _firestore.collection('poetry_notes').doc(noteId).update({
      'isPublic': isPublic,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> incrementViews(String noteId) async {
    await _firestore.collection('poetry_notes').doc(noteId).update({
      'viewsCount': FieldValue.increment(1),
    });
  }

  Future<void> incrementShares(String noteId) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    await _firestore.collection('poetry_notes').doc(noteId).update({
      'sharesCount': FieldValue.increment(1),
    });
  }

  Future<void> addRelatedPoem(String noteId, String poemId) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    final doc = await _firestore.collection('poetry_notes').doc(noteId).get();
    if (!doc.exists) throw Exception('الملاحظة غير موجودة');

    final note = PoetryNote.fromJson({...doc.data() ?? {}, 'id': doc.id});
    if (!note.relatedPoemIds.contains(poemId)) {
      final updatedPoemIds = [...note.relatedPoemIds, poemId];
      await _firestore.collection('poetry_notes').doc(noteId).update({
        'relatedPoemIds': updatedPoemIds,
        'updatedAt': Timestamp.now(),
      });
    }
  }

  Future<void> removeRelatedPoem(String noteId, String poemId) async {
    if (!isAuthenticated) throw Exception('يجب تسجيل الدخول');

    final doc = await _firestore.collection('poetry_notes').doc(noteId).get();
    if (!doc.exists) throw Exception('الملاحظة غير موجودة');

    final note = PoetryNote.fromJson({...doc.data() ?? {}, 'id': doc.id});
    final updatedPoemIds =
        note.relatedPoemIds.where((id) => id != poemId).toList();
    await _firestore.collection('poetry_notes').doc(noteId).update({
      'relatedPoemIds': updatedPoemIds,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<List<PoetryNote>> getPublicNotes() async {
    final snapshot = await _firestore
        .collection('poetry_notes')
        .where('isPublic', isEqualTo: true)
        .orderBy('sharesCount', descending: true)
        .orderBy('viewsCount', descending: true)
        .limit(50)
        .get();

    return snapshot.docs
        .map((doc) => PoetryNote.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  String generateShareableLink(String noteId) {
    return 'https://qased.app/poetry-notes/$noteId';
  }

  String exportAsText(PoetryNote note) {
    final buffer = StringBuffer();
    buffer.writeln('═══════════════════════════════════════════');
    buffer.writeln('📝 ${note.title}');
    buffer.writeln('═══════════════════════════════════════════');
    buffer.writeln('');
    buffer.writeln('نوع: ${note.type.arabicName}');
    buffer.writeln('فئة: ${note.category.arabicName}');
    buffer.writeln('التاريخ: ${_formatDate(note.createdAt)}');
    buffer.writeln('');
    buffer.writeln(note.content);
    buffer.writeln('');
    if (note.mood != null) {
      buffer.writeln('المزاج: ${note.mood}');
    }
    if (note.inspiration != null) {
      buffer.writeln('مصدر الإلهام: ${note.inspiration}');
    }
    if (note.tags.isNotEmpty) {
      buffer.writeln('الوسوم: ${note.tags.join(', ')}');
    }
    buffer.writeln('');
    buffer.writeln('═══════════════════════════════════════════');
    return buffer.toString();
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month}/${date.day} - ${date.hour}:${date.minute}';
  }
}
