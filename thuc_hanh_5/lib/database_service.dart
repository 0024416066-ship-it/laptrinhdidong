import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'user_model.dart';

class DatabaseService {
  DatabaseService._();
  static final instance = DatabaseService._();
  Future<Database>? _database;

  Future<Database> get database => _database ??= initDatabase();

  Future<Database> initDatabase() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      return await openDatabase(
        '${directory.path}/users.db',
        version: 1,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE Users (id TEXT PRIMARY KEY, name TEXT, email TEXT, age INTEGER)',
          );
        },
      );
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert('Users', user.toMap());
  }

  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final rows = await db.query('Users', orderBy: 'rowid DESC');
    return rows.map(UserModel.fromJson).toList();
  }

  Future<void> editUser(UserModel user) async {
    final db = await database;
    await db.update(
      'Users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(String id) async {
    final db = await database;
    await db.delete('Users', where: 'id = ?', whereArgs: [id]);
  }
}
