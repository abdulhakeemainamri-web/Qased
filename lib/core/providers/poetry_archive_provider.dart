import 'package:flutter/material.dart';
import 'package:qased/core/data/di/service_locator.dart';
import 'package:qased/core/data/repositories/archive_repository.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/services/app_logger.dart';

/// مزود الأرشيف الشعري — فوق ArchiveRepository (SQLite أولًا).
/// القراءة من الجدول المحلي، والكتابة محلي + طابور مزامنة تلقائي.
/// الواجهة العامة مطابقة للنسخة السابقة.
class PoetryArchiveProvider extends ChangeNotifier {
  PoetryArchiveProvider({ArchiveRepository? repository})
      : _repo = repository ?? ServiceLocator.instance.archiveRepository;

  final ArchiveRepository _repo;

  List<PoetryNote> _notes = [];
  List<PoetryNote> _filteredNotes = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  NoteCategory _selectedCategory = NoteCategory.all;
  NoteType? _selectedType;

  List<PoetryNote> get notes =>
      _filteredNotes.isEmpty &&
              _searchQuery.isEmpty &&
              _selectedCategory == NoteCategory.all &&
              _selectedType == null
          ? _notes
          : _filteredNotes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  NoteCategory get selectedCategory => _selectedCategory;
  NoteType? get selectedType => _selectedType;

  /// تحميل الملاحظات: سحب من السحابة عند التوفر + قراءة SQLite
  Future<void> loadNotes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.refreshNotes();
      _notes = await _repo.getLocalNotes();
      _filteredNotes = _notes;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'خطأ في تحميل الملاحظات: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addNote(PoetryNote note) async {
    try {
      // الهوية من الجلسة المحلية المربوطة بالمستودع (بلا Firebase)
      final uid = _repo.currentUserId;
      if (uid == null) {
        throw Exception('يجب تسجيل الدخول أولاً');
      }

      final noteWithUserId = note.copyWith(userId: uid);
      await _repo.saveNote(noteWithUserId);
      _notes.insert(0, noteWithUserId);
      _filteredNotes = _notes;
      notifyListeners();
    } catch (e) {
      _error = 'خطأ في إضافة الملاحظة: $e';
      notifyListeners();
    }
  }

  Future<void> updateNote(PoetryNote note) async {
    try {
      await _repo.saveNote(note);
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = note;
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في تحديث الملاحظة: $e';
      notifyListeners();
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      await _repo.deleteNote(noteId);
      _notes.removeWhere((n) => n.id == noteId);
      _filteredNotes = _notes;
      notifyListeners();
    } catch (e) {
      _error = 'خطأ في حذف الملاحظة: $e';
      notifyListeners();
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void updateSelectedCategory(NoteCategory category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void updateSelectedType(NoteType? type) {
    _selectedType = type;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredNotes = _notes.where((note) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesSearch = note.title.toLowerCase().contains(query) ||
            note.content.toLowerCase().contains(query) ||
            note.tags.any((tag) => tag.toLowerCase().contains(query)) ||
            (note.mood?.toLowerCase().contains(query) ?? false) ||
            (note.inspiration?.toLowerCase().contains(query) ?? false);

        if (!matchesSearch) return false;
      }

      if (_selectedCategory != NoteCategory.all &&
          note.category != _selectedCategory) {
        return false;
      }

      if (_selectedType != null && note.type != _selectedType) {
        return false;
      }

      return true;
    }).toList();

    notifyListeners();
  }

  // ==================== تعديلات على ملاحظة مفردة ====================
  // كل عملية: تعديل النسخة محليًا ثم saveNote (SQLite + طابور)

  Future<void> toggleFavorite(String noteId, bool isFavorite) =>
      _mutateNote(noteId, (n) => n.copyWith(isFavorite: isFavorite),
          errorLabel: 'خطأ في تحديث المفضلة');

  Future<void> addTagToNote(String noteId, String tag) => _mutateNote(
        noteId,
        (n) => n.copyWith(tags: [...n.tags, tag]),
        errorLabel: 'خطأ في إضافة الوسم',
      );

  Future<void> removeTagFromNote(String noteId, String tag) => _mutateNote(
        noteId,
        (n) =>
            n.copyWith(tags: n.tags.where((t) => t != tag).toList()),
        errorLabel: 'خطأ في حذف الوسم',
      );

  Future<void> togglePublic(String noteId, bool isPublic) => _mutateNote(
        noteId,
        (n) => n.copyWith(isPublic: isPublic),
        errorLabel: 'خطأ في تحديث الخصوصية',
      );

  Future<void> incrementViews(String noteId) async {
    try {
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index == -1) return;
      final updated = _notes[index]
          .copyWith(viewsCount: _notes[index].viewsCount + 1);
      await _repo.saveNote(updated);
      _notes[index] = updated;
      _filteredNotes = _notes;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error incrementing views: $e');
    }
  }

  Future<void> incrementShares(String noteId) async {
    try {
      await _mutateNote(
        noteId,
        (n) => n.copyWith(sharesCount: n.sharesCount + 1),
        errorLabel: 'خطأ في المشاركة',
      );
    } catch (e) {
      AppLogger.info('❌ Error incrementing shares: $e');
    }
  }

  Future<void> addRelatedPoem(String noteId, String poemId) => _mutateNote(
        noteId,
        (n) => n.copyWith(relatedPoemIds: [...n.relatedPoemIds, poemId]),
        errorLabel: 'خطأ في ربط القصيدة',
      );

  Future<void> removeRelatedPoem(String noteId, String poemId) =>
      _mutateNote(
        noteId,
        (n) => n.copyWith(
            relatedPoemIds:
                n.relatedPoemIds.where((id) => id != poemId).toList()),
        errorLabel: 'خطأ في إزالة الربط',
      );

  /// مساعد عام: تعديل ملاحظة محليًا + حفظها (محلي/سحابي)
  Future<void> _mutateNote(
    String noteId,
    PoetryNote Function(PoetryNote) transform, {
    required String errorLabel,
  }) async {
    try {
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index == -1) return;
      final updated = transform(_notes[index]);
      await _repo.saveNote(updated);
      _notes[index] = updated;
      _filteredNotes = _notes;
      notifyListeners();
    } catch (e) {
      _error = '$errorLabel: $e';
      notifyListeners();
    }
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = NoteCategory.all;
    _selectedType = null;
    _filteredNotes = _notes;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String generateShareableLink(String noteId) =>
      'https://qased.app/poetry-notes/$noteId';

  /// تصدير الملاحظة كنص منسّق (مُنقل من الخدمة القديمة — بلا Firebase)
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

  String _formatDate(DateTime date) =>
      '${date.year}/${date.month}/${date.day} - ${date.hour}:${date.minute}';
}
