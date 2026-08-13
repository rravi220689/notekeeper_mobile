import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_helper.dart';
import '../services/api_service.dart';

enum NoteViewMode { workspace, pinned, archived, trash }

class NoteProvider extends ChangeNotifier {
  List<Note> _notes = [];
  Map<String, int> _stats = {
    'total': 0,
    'pinned': 0,
    'archived': 0,
    'trash': 0,
    'today': 0,
    'assets': 0,
  };
  
  NoteViewMode _currentViewMode = NoteViewMode.workspace;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isLoading = true;
  bool _isSyncing = false;

  List<Note> get notes => _notes;
  Map<String, int> get stats => _stats;
  NoteViewMode get currentViewMode => _currentViewMode;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;

  NoteProvider() {
    loadNotes();
  }

  Future<void> syncWithServer() async {
    _isSyncing = true;
    notifyListeners();

    await ApiService.syncNotesWithServer();

    _isSyncing = false;
    await _refreshLocalState();
  }

  Future<void> _refreshLocalState() async {
    bool? isPinnedFilter;
    bool? isArchivedFilter;
    bool? isDeletedFilter;

    switch (_currentViewMode) {
      case NoteViewMode.workspace:
        isDeletedFilter = false;
        isArchivedFilter = false;
        break;
      case NoteViewMode.pinned:
        isDeletedFilter = false;
        isArchivedFilter = false;
        isPinnedFilter = true;
        break;
      case NoteViewMode.archived:
        isDeletedFilter = false;
        isArchivedFilter = true;
        break;
      case NoteViewMode.trash:
        isDeletedFilter = true;
        break;
    }

    _notes = await DatabaseHelper.instance.getNotes(
      query: _searchQuery,
      isPinned: isPinnedFilter,
      isArchived: isArchivedFilter,
      isDeleted: isDeletedFilter,
      category: _selectedCategory,
    );

    _stats = await DatabaseHelper.instance.getStats();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    await _refreshLocalState();

    // Trigger async background sync with server
    syncWithServer();
  }

  void setViewMode(NoteViewMode mode) {
    _currentViewMode = mode;
    loadNotes();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadNotes();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    loadNotes();
  }

  void setCategoryFilter(String? category) {
    _selectedCategory = category ?? 'All';
    loadNotes();
  }

  Future<void> addNote(Note note) async {
    await DatabaseHelper.instance.insertNote(note);
    await loadNotes();
    ApiService.syncNotesWithServer();
  }

  Future<void> updateNote(Note note) async {
    await DatabaseHelper.instance.updateNote(note.copyWith(isSynced: false));
    await loadNotes();
    ApiService.syncNotesWithServer();
  }

  Future<void> togglePin(Note note) async {
    final updated = note.copyWith(
      isPinned: !note.isPinned,
      isSynced: false,
      updatedAt: DateTime.now(),
    );
    await DatabaseHelper.instance.updateNote(updated);
    await loadNotes();
    ApiService.syncNotesWithServer();
  }

  Future<void> toggleArchive(Note note) async {
    final updated = note.copyWith(
      isArchived: !note.isArchived,
      isSynced: false,
      updatedAt: DateTime.now(),
    );
    await DatabaseHelper.instance.updateNote(updated);
    await loadNotes();
    ApiService.syncNotesWithServer();
  }

  Future<void> moveToTrash(Note note) async {
    final updated = note.copyWith(
      isDeleted: true,
      isSynced: false,
      updatedAt: DateTime.now(),
    );
    await DatabaseHelper.instance.updateNote(updated);
    await loadNotes();
    ApiService.syncNotesWithServer();
  }

  Future<void> restoreFromTrash(Note note) async {
    final updated = note.copyWith(
      isDeleted: false,
      isSynced: false,
      updatedAt: DateTime.now(),
    );
    await DatabaseHelper.instance.updateNote(updated);
    await loadNotes();
    ApiService.syncNotesWithServer();
  }

  Future<void> deletePermanently(int noteId) async {
    await DatabaseHelper.instance.deleteNotePermanent(noteId);
    await loadNotes();
  }
}
