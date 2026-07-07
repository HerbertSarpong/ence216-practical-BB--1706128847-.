import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    final dbPath = await getDatabasesPath();

    return openDatabase(
      join(dbPath, 'booknest.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            category TEXT NOT NULL,
            year INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> insertBook(Book book) async {
    final db = await database;
    return db.insert(
      'books',
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ
  Future<List<Book>> getBooks() async {
    final db = await database;

    final rows = await db.query('books', orderBy: 'title ASC');

    return rows.map(Book.fromMap).toList();
  }

  // UPDATE
  Future<int> updateBook(Book book) async {
    final db = await database;

    return db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  // DELETE
  Future<int> deleteBook(int id) async {
    final db = await database;

    return db.delete('books', where: 'id = ?', whereArgs: [id]);
  }
}
