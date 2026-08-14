import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  final List<Note> _webInMemoryNotes = [];

  DatabaseHelper._init() {
    if (kIsWeb) {
      _initWebSamples();
    }
  }

  void _initWebSamples() {
    if (_webInMemoryNotes.isEmpty) {
      _webInMemoryNotes.addAll([
        Note(
          id: 1,
          title: '🚀 Welcome to NoteKeeper Mobile',
          content: 'This mobile app is synchronized in styling, functionality, and features with **NoteKeeper Web**. You can create, edit, pin, archive, search, and manage notes seamlessly!',
          isPinned: true,
          category: 'General',
          tags: ['Welcome', 'Mobile'],
        ),
        Note(
          id: 2,
          title: '📌 Glassmorphism & Dark Mode',
          content: 'Toggle theme anytime using the top bar theme icon. NoteKeeper features smooth glass cards, brand gradient backgrounds, and responsive stat counters.',
          isPinned: true,
          category: 'Design',
          tags: ['Theme', 'UI'],
        ),
        Note(
          id: 3,
          title: '💡 Quick Tips & Features',
          content: '- **Search**: Use top search bar to filter instantly.\n- **Archive**: Hide completed notes from main workspace.\n- **Trash**: Soft delete notes and restore whenever needed.\n- **Backend Sync**: Automatically syncs with http://rravi.ddns.net:4000 when online.',
          isPinned: false,
          category: 'Features',
          tags: ['Tips', 'Guide'],
        ),
      ]);
    }
  }

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    try {
      _database = await _initDB('notekeeper.db');
      return _database!;
    } catch (_) {
      return null;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        is_pinned INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 0,
        category TEXT NOT NULL DEFAULT 'General',
        tags TEXT,
        share_email TEXT,
        attachment_paths TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Insert initial sample notes
    await db.insert('notes', Note(
      title: '🚀 Welcome to NoteKeeper Mobile',
      content: 'This mobile app is synchronized in styling, functionality, and features with **NoteKeeper Web**. You can create, edit, pin, archive, search, and manage notes seamlessly offline!',
      isPinned: true,
      category: 'General',
      tags: ['Welcome', 'Mobile'],
    ).toMap());

    await db.insert('notes', Note(
      title: '📌 Glassmorphism & Dark Mode',
      content: 'Toggle theme anytime using the top bar theme icon. NoteKeeper features smooth glass cards, brand gradient backgrounds, and responsive stat counters.',
      isPinned: true,
      category: 'Design',
      tags: ['Theme', 'UI'],
    ).toMap());

    await db.insert('notes', Note(
      title: '💡 Quick Tips & Features',
      content: '- **Search**: Use top search bar to filter instantly.\n- **Archive**: Hide completed notes from main workspace.\n- **Trash**: Soft delete notes and restore whenever needed.\n- **Backend Sync**: Automatically syncs with http://rravi.ddns.net:4000 when online.',
      isPinned: false,
      category: 'Features',
      tags: ['Tips', 'Guide'],
    ).toMap());
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE notes ADD COLUMN is_synced INTEGER NOT NULL DEFAULT 0');
      } catch (_) {}
    }
  }

  Future<int> insertNote(Note note) async {
    if (kIsWeb) {
      final newId = _webInMemoryNotes.isEmpty ? 1 : ((_webInMemoryNotes.map((n) => n.id ?? 0).reduce((a, b) => a > b ? a : b)) + 1);
      final newNote = note.copyWith(id: newId);
      _webInMemoryNotes.add(newNote);
      return newId;
    }
    final db = await database;
    if (db == null) {
      final newId = _webInMemoryNotes.isEmpty ? 1 : ((_webInMemoryNotes.map((n) => n.id ?? 0).reduce((a, b) => a > b ? a : b)) + 1);
      _webInMemoryNotes.add(note.copyWith(id: newId));
      return newId;
    }
    return await db.insert('notes', note.toMap());
  }

  Future<List<Note>> getNotes({
    String? query,
    bool? isPinned,
    bool? isArchived,
    bool? isDeleted,
    String? category,
  }) async {
    if (kIsWeb) {
      return _filterWebNotes(query: query, isPinned: isPinned, isArchived: isArchived, isDeleted: isDeleted, category: category);
    }
    final db = await database;
    if (db == null) {
      return _filterWebNotes(query: query, isPinned: isPinned, isArchived: isArchived, isDeleted: isDeleted, category: category);
    }

    List<String> whereClauses = [];
    List<dynamic> whereArgs = [];

    if (isDeleted != null) {
      whereClauses.add('is_deleted = ?');
      whereArgs.add(isDeleted ? 1 : 0);
    } else {
      whereClauses.add('is_deleted = 0');
    }

    if (isArchived != null) {
      whereClauses.add('is_archived = ?');
      whereArgs.add(isArchived ? 1 : 0);
    }

    if (isPinned != null) {
      whereClauses.add('is_pinned = ?');
      whereArgs.add(isPinned ? 1 : 0);
    }

    if (category != null && category.isNotEmpty && category != 'All') {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add('(title LIKE ? OR content LIKE ? OR tags LIKE ?)');
      final term = '%${query.trim()}%';
      whereArgs.addAll([term, term, term]);
    }

    final whereString = whereClauses.isNotEmpty ? whereClauses.join(' AND ') : null;

    final result = await db.query(
      'notes',
      where: whereString,
      whereArgs: whereArgs,
      orderBy: 'is_pinned DESC, updated_at DESC',
    );

    return result.map((json) => Note.fromMap(json)).toList();
  }

  List<Note> _filterWebNotes({
    String? query,
    bool? isPinned,
    bool? isArchived,
    bool? isDeleted,
    String? category,
  }) {
    final targetDeleted = isDeleted ?? false;
    var filtered = _webInMemoryNotes.where((n) {
      if (n.isDeleted != targetDeleted) return false;
      if (isArchived != null && n.isArchived != isArchived) return false;
      if (isPinned != null && n.isPinned != isPinned) return false;
      if (category != null && category.isNotEmpty && category != 'All' && n.category != category) return false;
      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final inTitle = n.title.toLowerCase().contains(q);
        final inContent = n.content.toLowerCase().contains(q);
        final inTags = n.tags.any((t) => t.toLowerCase().contains(q));
        if (!inTitle && !inContent && !inTags) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }

  Future<List<Note>> getUnsyncedNotes() async {
    if (kIsWeb) {
      return _webInMemoryNotes.where((n) => !n.isSynced && !n.isDeleted).toList();
    }
    final db = await database;
    if (db == null) return _webInMemoryNotes.where((n) => !n.isSynced && !n.isDeleted).toList();

    final result = await db.query(
      'notes',
      where: 'is_synced = 0 AND is_deleted = 0',
    );
    return result.map((json) => Note.fromMap(json)).toList();
  }

  Future<void> markAsSynced(int id) async {
    if (kIsWeb) {
      final idx = _webInMemoryNotes.indexWhere((n) => n.id == id);
      if (idx != -1) {
        _webInMemoryNotes[idx] = _webInMemoryNotes[idx].copyWith(isSynced: true);
      }
      return;
    }
    final db = await database;
    if (db == null) return;
    await db.update(
      'notes',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> upsertRemoteNotes(List<Note> remoteNotes) async {
    if (kIsWeb) {
      for (var rNote in remoteNotes) {
        final idx = _webInMemoryNotes.indexWhere((n) => n.id == rNote.id);
        if (idx != -1) {
          _webInMemoryNotes[idx] = rNote.copyWith(isSynced: true);
        } else {
          _webInMemoryNotes.add(rNote.copyWith(isSynced: true));
        }
      }
      return;
    }
    final db = await database;
    if (db == null) return;

    for (var rNote in remoteNotes) {
      final existing = await db.query(
        'notes',
        where: 'id = ?',
        whereArgs: [rNote.id],
      );
      if (existing.isNotEmpty) {
        await db.update(
          'notes',
          rNote.copyWith(isSynced: true).toMap(),
          where: 'id = ?',
          whereArgs: [rNote.id],
        );
      } else {
        await db.insert(
          'notes',
          rNote.copyWith(isSynced: true).toMap(),
        );
      }
    }
  }

  Future<Note?> getNoteById(int id) async {
    if (kIsWeb) {
      try {
        return _webInMemoryNotes.firstWhere((n) => n.id == id);
      } catch (_) {
        return null;
      }
    }
    final db = await database;
    if (db == null) return null;
    final maps = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Note.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateNote(Note note) async {
    if (kIsWeb) {
      final idx = _webInMemoryNotes.indexWhere((n) => n.id == note.id);
      if (idx != -1) {
        _webInMemoryNotes[idx] = note;
        return 1;
      }
      return 0;
    }
    final db = await database;
    if (db == null) return 0;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNotePermanent(int id) async {
    if (kIsWeb) {
      _webInMemoryNotes.removeWhere((n) => n.id == id);
      return 1;
    }
    final db = await database;
    if (db == null) return 0;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Dashboard Statistics
  Future<Map<String, int>> getStats() async {
    if (kIsWeb) {
      final total = _webInMemoryNotes.where((n) => !n.isDeleted).length;
      final pinned = _webInMemoryNotes.where((n) => !n.isDeleted && n.isPinned).length;
      final archived = _webInMemoryNotes.where((n) => !n.isDeleted && n.isArchived).length;
      final trash = _webInMemoryNotes.where((n) => n.isDeleted).length;
      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      final today = _webInMemoryNotes.where((n) => !n.isDeleted && n.updatedAt.toIso8601String().startsWith(todayStr)).length;
      int assets = 0;
      for (var n in _webInMemoryNotes.where((n) => !n.isDeleted)) {
        assets += n.attachmentPaths.length;
      }
      return {
        'total': total,
        'pinned': pinned,
        'archived': archived,
        'trash': trash,
        'today': today,
        'assets': assets,
      };
    }
    final db = await database;
    if (db == null) return getStats();

    final totalResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0');
    final pinnedResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0 AND is_pinned = 1');
    final archivedResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0 AND is_archived = 1');
    final trashResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 1');
    
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayResult = await db.rawQuery("SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0 AND updated_at LIKE '$today%'");

    final notes = await getNotes(isDeleted: false);
    int assetCount = 0;
    for (var n in notes) {
      assetCount += n.attachmentPaths.length;
    }

    return {
      'total': Sqflite.firstIntValue(totalResult) ?? 0,
      'pinned': Sqflite.firstIntValue(pinnedResult) ?? 0,
      'archived': Sqflite.firstIntValue(archivedResult) ?? 0,
      'trash': Sqflite.firstIntValue(trashResult) ?? 0,
      'today': Sqflite.firstIntValue(todayResult) ?? 0,
      'assets': assetCount,
    };
  }
}

