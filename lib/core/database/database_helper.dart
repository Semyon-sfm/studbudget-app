import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  static Database? _database;

  DatabaseHelper._();
  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = join(await getDatabasesPath(), 'studbudget.db');
    return openDatabase(dbPath, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        firstname TEXT NOT NULL,
        lastname TEXT NOT NULL,
        theme TEXT DEFAULT 'light',
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        is_default INTEGER DEFAULT 0,
        type TEXT DEFAULT 'expense',
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        total_amount REAL NOT NULL,
        month TEXT NOT NULL,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE budget_limits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        budget_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        created_at TEXT,
        updated_at TEXT,
        FOREIGN KEY (budget_id) REFERENCES budgets(id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        uuid TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL,
        budget_id INTEGER,
        category_id INTEGER,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        description TEXT,
        transaction_at TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    final now = DateTime.now().toIso8601String();

    await db.insert('users', {
      'id': 1,
      'email': 'student@urfu.ru',
      'firstname': 'Студент',
      'lastname': 'УрФУ',
      'theme': 'light',
      'created_at': now,
      'updated_at': now,
    });

    final categories = [
      {'name': 'Еда', 'icon': 'restaurant', 'color': '#003F87', 'is_default': 1, 'type': 'expense'},
      {'name': 'Транспорт', 'icon': 'directions_bus', 'color': '#5B3FB8', 'is_default': 1, 'type': 'expense'},
      {'name': 'Учёба', 'icon': 'school', 'color': '#B8860B', 'is_default': 1, 'type': 'expense'},
      {'name': 'Развлечения', 'icon': 'sports_esports', 'color': '#C8102E', 'is_default': 1, 'type': 'expense'},
      {'name': 'Кофе', 'icon': 'coffee', 'color': '#B8860B', 'is_default': 0, 'user_id': 1, 'type': 'expense'},
      {'name': 'Здоровье', 'icon': 'favorite', 'color': '#C8102E', 'is_default': 0, 'user_id': 1, 'type': 'expense'},
      {'name': 'Одежда', 'icon': 'checkroom', 'color': '#0D6E5A', 'is_default': 0, 'user_id': 1, 'type': 'expense'},
      {'name': 'Зарплата', 'icon': 'account_balance_wallet', 'color': '#0F8B3E', 'is_default': 1, 'type': 'income'},
    ];

    for (final cat in categories) {
      await db.insert('categories', {...cat, 'created_at': now, 'updated_at': now});
    }
  }
}
