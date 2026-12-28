import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class SqliteIdea {
  final int? id;
  final String title;
  final String category;
  final String description;
  final String createdAt;

  const SqliteIdea({
    this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.createdAt,
  });

  factory SqliteIdea.fromMap(Map<String, dynamic> map) => SqliteIdea(
        id: map['id'] as int?,
        title: (map['title'] ?? '').toString(),
        category: (map['category'] ?? 'Technology').toString(),
        description: (map['description'] ?? '').toString(),
        createdAt: (map['createdAt'] ?? '').toString(),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'category': category,
        'description': description,
        'createdAt': createdAt,
      };
}

/// SQLite database helper for Experiment 3.
class SqliteDbService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'ideasphere_exp3.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE ideas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<int> insertIdea(SqliteIdea idea) async {
    final db = await database;
    return db.insert('ideas', idea.toMap());
  }

  static Future<List<SqliteIdea>> getIdeas() async {
    final db = await database;
    final rows = await db.query('ideas', orderBy: 'id DESC');
    return rows.map(SqliteIdea.fromMap).toList();
  }

  static Future<int> updateIdea(SqliteIdea idea) async {
    final db = await database;
    return db.update(
      'ideas',
      idea.toMap(),
      where: 'id = ?',
      whereArgs: [idea.id],
    );
  }

  static Future<int> deleteIdea(int id) async {
    final db = await database;
    return db.delete('ideas', where: 'id = ?', whereArgs: [id]);
  }
}
