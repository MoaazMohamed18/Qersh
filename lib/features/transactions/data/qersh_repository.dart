import 'package:sqflite/sqflite.dart';

import '../../../core/database/qersh_database.dart';
import '../domain/qersh_transaction.dart';

class QershRepository {
  QershRepository(this._database);

  final QershDatabase _database;

  Future<List<QershTransaction>> getTransactions() async {
    final db = await _database.database;
    final rows = await db.query('transactions', orderBy: 'date DESC');
    return rows.map(QershTransaction.fromMap).toList();
  }

  Future<void> insertTransaction(QershTransaction transaction) async {
    final db = await _database.database;
    await db.insert('transactions', transaction.toMap());
  }

  Future<void> updateTransaction(QershTransaction transaction) async {
    final db = await _database.database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await _database.database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getBudgets() async {
    final db = await _database.database;
    final rows = await db.query('budgets');
    return {
      for (final row in rows)
        row['month_key']! as String: row['amount_minor']! as int,
    };
  }

  Future<void> saveBudget(String monthKey, int amountMinor) async {
    final db = await _database.database;
    await db.insert(
      'budgets',
      {'month_key': monthKey, 'amount_minor': amountMinor},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
