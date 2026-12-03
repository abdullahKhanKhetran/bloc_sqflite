import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'todo_model.dart';

abstract interface class TodoRepository {
  Future<int> create(Todo todo);
  Future<List<Todo>> readAllTodos();
  Future<int> update(Todo todo);
  Future<int> delete(int id);
}

class DatabaseHelper implements TodoRepository {
  DatabaseHelper._init();

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDB('todos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        isDone INTEGER NOT NULL
      )
    ''');
  }

  @override
  Future<int> create(Todo todo) async {
    final db = await database;
    return db.insert('todos', todo.toMap()..remove('id'));
  }

  @override
  Future<List<Todo>> readAllTodos() async {
    final db = await database;
    final result = await db.query('todos', orderBy: 'id DESC');
    return result.map(Todo.fromMap).toList();
  }

  @override
  Future<int> update(Todo todo) async {
    final id = todo.id;
    if (id == null) {
      throw ArgumentError.value(todo, 'todo', 'Todo must have an id to update');
    }
    final db = await database;
    return db.update(
      'todos',
      todo.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}
