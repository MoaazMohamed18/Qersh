import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class QershDatabase {
  QershDatabase._();

  static final QershDatabase instance = QershDatabase._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasePath = await getDatabasesPath();
    final path = p.join(databasePath, 'qersh.db');
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            amount_minor INTEGER NOT NULL,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE budgets (
            month_key TEXT PRIMARY KEY,
            amount_minor INTEGER NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }
}
