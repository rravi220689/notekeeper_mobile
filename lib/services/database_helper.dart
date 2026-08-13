import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notekeeper.db');
    return _database!;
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
    final db = await instance.database;
    return await db.insert('notes', note.toMap());
  }

  Future<List<Note>> getNotes({
    String? query,
    bool? isPinned,
    bool? isArchived,
    bool? isDeleted,
    String? category,
  }) async {
    final db = await instance.database;
    List<String> whereClauses = [];
    List<dynamic> whereArgs = [];

    // Filter deleted notes (trash vs active workspace)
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

  Future<List<Note>> getUnsyncedNotes() async {
    final db = await instance.database;
    final result = await db.query(
      'notes',
      where: 'is_synced = 0 AND is_deleted = 0',
    );
    return result.map((json) => Note.fromMap(json)).toList();
  }

  Future<void> markAsSynced(int id) async {
    final db = await instance.database;
    await db.update(
      'notes',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> upsertRemoteNotes(List<Note> remoteNotes) async {
    final db = await instance.database;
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
    final db = await instance.database;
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
    final db = await instance.database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNotePermanent(int id) async {
    final db = await instance.database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Dashboard Statistics
  Future<Map<String, int>> getStats() async {
    final db = await instance.database;

    final totalResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0');
    final pinnedResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0 AND is_pinned = 1');
    final archivedResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0 AND is_archived = 1');
    final trashResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 1');
    
    // Updated today count
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayResult = await db.rawQuery("SELECT COUNT(*) as cnt FROM notes WHERE is_deleted = 0 AND updated_at LIKE '$today%'");

    // Assets count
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
