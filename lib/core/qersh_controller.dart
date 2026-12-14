import 'package:flutter/foundation.dart';

import '../features/transactions/data/qersh_repository.dart';
import '../features/transactions/domain/qersh_transaction.dart';

class QershController extends ChangeNotifier {
  QershController(this._repository)
      : _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  final QershRepository _repository;
  final List<QershTransaction> _transactions = [];
  Map<String, int> _budgets = {};
  DateTime _selectedMonth;
  bool isLoading = true;
  Object? loadError;

  DateTime get selectedMonth => _selectedMonth;

  List<QershTransaction> get allTransactions =>
      List.unmodifiable(_transactions);

  List<QershTransaction> get monthTransactions => _transactions.where((item) {
        return item.date.year == _selectedMonth.year &&
            item.date.month == _selectedMonth.month;
      }).toList();

  int get monthIncome => _sum(TransactionType.income);
  int get monthExpenses => _sum(TransactionType.expense);
  int get monthNet => monthIncome - monthExpenses;
  int get monthBudget => _budgets[monthKey(_selectedMonth)] ?? 0;

  int _sum(TransactionType type) => monthTransactions
      .where((item) => item.type == type)
      .fold(0, (total, item) => total + item.amountMinor);

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    try {
      final transactions = await _repository.getTransactions();
      final budgets = await _repository.getBudgets();
      _transactions
        ..clear()
        ..addAll(transactions);
      _budgets = budgets;
      loadError = null;
    } catch (error) {
      loadError = error;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveTransaction(QershTransaction transaction) async {
    final existingIndex =
        _transactions.indexWhere((item) => item.id == transaction.id);
    if (existingIndex == -1) {
      await _repository.insertTransaction(transaction);
      _transactions.add(transaction);
    } else {
      await _repository.updateTransaction(transaction);
      _transactions[existingIndex] = transaction;
    }
    _sortTransactions();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
    _transactions.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> saveBudget(int amountMinor) async {
    final key = monthKey(_selectedMonth);
    await _repository.saveBudget(key, amountMinor);
    _budgets[key] = amountMinor;
    notifyListeners();
  }

  void moveMonth(int offset) {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + offset,
    );
    notifyListeners();
  }

  void _sortTransactions() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }
}

String monthKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';
