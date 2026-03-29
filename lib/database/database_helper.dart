import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/constants.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._();
    return _instance!;
  }

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<String> get databasePath async {
    final dir = await getApplicationDocumentsDirectory();
    return join(dir.path, dbName);
  }

  Future<Database> _initDatabase() async {
    final path = await databasePath;
    return await openDatabase(
      path,
      version: dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        device_type TEXT NOT NULL,
        device_model TEXT,
        address TEXT,
        notes TEXT,
        qr_code TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE charging_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        drop_off_at TEXT NOT NULL,
        pick_up_at TEXT,
        fee REAL,
        status TEXT NOT NULL DEFAULT 'charging',
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Indexes
    await db.execute(
      'CREATE INDEX idx_sessions_customer_id ON charging_sessions(customer_id)',
    );
    await db.execute(
      'CREATE INDEX idx_sessions_status ON charging_sessions(status)',
    );
    await db.execute(
      'CREATE INDEX idx_sessions_drop_off_at ON charging_sessions(drop_off_at)',
    );
    await db.execute(
      'CREATE INDEX idx_customers_qr_code ON customers(qr_code)',
    );
    await db.execute('CREATE INDEX idx_customers_phone ON customers(phone)');

    // Default settings
    await db.insert('settings', {
      'key': settingDefaultFee,
      'value': defaultFee.toString(),
    });
    await db.insert('settings', {
      'key': settingVendorName,
      'value': defaultVendorName,
    });
    await db.insert('settings', {
      'key': settingVendorPhone,
      'value': defaultVendorPhone,
    });
    await db.insert('settings', {
      'key': settingCurrencySymbol,
      'value': defaultCurrencySymbol,
    });
    await db.insert('settings', {
      'key': settingAutoBackup,
      'value': 'false',
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations go here
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }

  Future<void> reopen() async {
    await close();
    _database = await _initDatabase();
  }

  // Settings helpers
  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (result.isEmpty) return null;
    return result.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, String>> getAllSettings() async {
    final db = await database;
    final result = await db.query('settings');
    return {for (final row in result) row['key'] as String: row['value'] as String};
  }
}
