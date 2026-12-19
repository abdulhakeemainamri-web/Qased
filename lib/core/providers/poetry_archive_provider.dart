import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/services/poetry_archive_service.dart';
import 'package:qased/core/services/app_logger.dart';

class PoetryArchiveProvider extends ChangeNotifier {
  final PoetryArchiveService _service = PoetryArchiveService();

  List<PoetryNote> _notes = [];
  List<PoetryNote> _filteredNotes = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  NoteCategory _selectedCategory = NoteCategory.all;
  NoteType? _selectedType;

  List<PoetryNote> get notes => _filteredNotes.isEmpty && _searchQuery.isEmpty && _selectedCategory == NoteCategory.all && _selectedType == null 
      ? _notes 
      : _filteredNotes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  NoteCategory get selectedCategory => _selectedCategory;
  NoteType? get selectedType => _selectedType;

  Future<void> loadNotes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notes = await _service.getUserNotes();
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
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('يجب تسجيل الدخول أولاً');
      }
      
      final noteWithUserId = note.copyWith(userId: currentUser.uid);
      await _service.addNote(noteWithUserId);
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
      await _service.updateNote(note);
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
      await _service.deleteNote(noteId);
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
      // البحث
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesSearch = note.title.toLowerCase().contains(query) ||
            note.content.toLowerCase().contains(query) ||
            note.tags.any((tag) => tag.toLowerCase().contains(query)) ||
            (note.mood?.toLowerCase().contains(query) ?? false) ||
            (note.inspiration?.toLowerCase().contains(query) ?? false);
        
        if (!matchesSearch) return false;
      }

      // التصفية حسب الفئة
      if (_selectedCategory != NoteCategory.all && note.category != _selectedCategory) {
        return false;
      }

      // التصفية حسب النوع
      if (_selectedType != null && note.type != _selectedType) {
        return false;
      }

      return true;
    }).toList();

    notifyListeners();
  }

  Future<void> toggleFavorite(String noteId, bool isFavorite) async {
    try {
      await _service.toggleFavorite(noteId, isFavorite);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _notes[index] = _notes[index].copyWith(isFavorite: isFavorite);
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في تحديث المفضلة: $e';
      notifyListeners();
    }
  }

  Future<void> addTagToNote(String noteId, String tag) async {
    try {
      await _service.addTagToNote(noteId, tag);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        final updatedTags = [..._notes[index].tags, tag];
        _notes[index] = _notes[index].copyWith(tags: updatedTags);
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في إضافة الوسم: $e';
      notifyListeners();
    }
  }

  Future<void> removeTagFromNote(String noteId, String tag) async {
    try {
      await _service.removeTagFromNote(noteId, tag);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        final updatedTags = _notes[index].tags.where((t) => t != tag).toList();
        _notes[index] = _notes[index].copyWith(tags: updatedTags);
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في حذف الوسم: $e';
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

  Future<void> togglePublic(String noteId, bool isPublic) async {
    try {
      await _service.togglePublic(noteId, isPublic);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _notes[index] = _notes[index].copyWith(isPublic: isPublic);
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في تحديث الخصوصية: $e';
      notifyListeners();
    }
  }

  Future<void> incrementViews(String noteId) async {
    try {
      await _service.incrementViews(noteId);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _notes[index] = _notes[index].copyWith(
          viewsCount: _notes[index].viewsCount + 1,
        );
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      AppLogger.info('❌ Error incrementing views: $e');
    }
  }

  Future<void> incrementShares(String noteId) async {
    try {
      await _service.incrementShares(noteId);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _notes[index] = _notes[index].copyWith(
          sharesCount: _notes[index].sharesCount + 1,
        );
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في المشاركة: $e';
      notifyListeners();
    }
  }

  Future<void> addRelatedPoem(String noteId, String poemId) async {
    try {
      await _service.addRelatedPoem(noteId, poemId);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        final updatedPoemIds = [..._notes[index].relatedPoemIds, poemId];
        _notes[index] = _notes[index].copyWith(relatedPoemIds: updatedPoemIds);
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في ربط القصيدة: $e';
      notifyListeners();
    }
  }

  Future<void> removeRelatedPoem(String noteId, String poemId) async {
    try {
      await _service.removeRelatedPoem(noteId, poemId);
      final index = _notes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        final updatedPoemIds = _notes[index].relatedPoemIds
            .where((id) => id != poemId)
            .toList();
        _notes[index] = _notes[index].copyWith(relatedPoemIds: updatedPoemIds);
        _filteredNotes = _notes;
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في إزالة الربط: $e';
      notifyListeners();
    }
  }

  String generateShareableLink(String noteId) {
    return _service.generateShareableLink(noteId);
  }

  String exportAsText(PoetryNote note) {
    return _service.exportAsText(note);
  }
}
