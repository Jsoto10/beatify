import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    String path = join(dbPath, 'beatify.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tabla de usuarios
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            email TEXT,
            password TEXT
          )
        ''');

        // Tabla de historial de canciones
        await db.execute('''
          CREATE TABLE songs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            thumbnail TEXT,
            videoId TEXT,
            userId INTEGER
          )
        ''');
      },
    );
  }

  // CRUD Usuarios
  Future<int> insertUser(String username, String email, String password) async {
    final db = await database;
    return await db.insert('users', {
      'username': username,
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password]);
    return res.isNotEmpty ? res.first : null;
  }

  // Canciones (Historial)
  Future<void> insertSong(String title, String thumbnail, String videoId, int userId) async {
    final db = await database;
    await db.insert('songs', {'title': title, 'thumbnail': thumbnail, 'videoId': videoId, 'userId': userId});
  }

  Future<List<Map<String, dynamic>>> getHistory(int userId) async {
    final db = await database;
    return await db.query('songs', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
  }

  /// ✅ NUEVO: Limpiar historial de un usuario
  Future<void> clearHistory(int userId) async {
    final db = await database;
    await db.delete('songs', where: 'userId = ?', whereArgs: [userId]);
  }
}
