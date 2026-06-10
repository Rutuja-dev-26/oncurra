import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'oncocura_session.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE user_info(mobile TEXT PRIMARY KEY, name TEXT, role INTEGER, clinic TEXT)',
        );
      },
    );
  }

  Future<void> saveUser(AppUser user) async {
    final db = await database;
    await db.insert(
      'user_info',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AppUser?> getUser() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('user_info');
    if (maps.isNotEmpty) {
      return AppUser.fromMap(maps.first);
    }
    return null;
  }

  Future<void> clearUser() async {
    final db = await database;
    await db.delete('user_info');
  }
}
