import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/qersh_controller.dart';
import '../domain/qersh_transaction.dart';
import 'transaction_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.controller,
    required this.onEdit,
    required this.onDelete,
  });

  final QershController controller;
  final ValueChanged<QershTransaction> onEdit;
  final ValueChanged<QershTransaction> onDelete;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionType? _filter;
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final transactions = widget.controller.monthTransactions.where((item) {
      final matchesType = _filter == null || item.type == _filter;
      final matchesCategory =
          _categoryFilter == null || item.category == _categoryFilter;
      return matchesType && matchesCategory;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'الشهر السابق',
                onPressed: () => widget.controller.moveMonth(-1),
                icon: const Icon(Icons.chevron_right),
              ),
              Text(formatMonth(widget.controller.selectedMonth),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              IconButton(
                tooltip: 'الشهر التالي',
                onPressed: () => widget.controller.moveMonth(1),
                icon: const Icon(Icons.chevron_left),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                _filterChip('الكل', null),
                _filterChip('دخل', TransactionType.income),
                _filterChip('مصروف', TransactionType.expense),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
            child: DropdownButtonFormField<String>(
              value: _categoryFilter ?? 'كل التصنيفات',
              decoration: const InputDecoration(
                labelText: 'التصنيف',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                    value: 'كل التصنيفات', child: Text('كل التصنيفات')),
                ...{...incomeCategories, ...expenseCategories}.map(
                  (category) =>
                      DropdownMenuItem(value: category, child: Text(category)),
                ),
              ],
              onChanged: (value) => setState(
                () => _categoryFilter = value == 'كل التصنيفات' ? null : value,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: transactions.isEmpty
                ? const Center(child: Text('مفيش عمليات مطابقة'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = transactions[index];
                      return TransactionTile(
                        transaction: transaction,
                        onTap: () => widget.onEdit(transaction),
                        onDelete: () => widget.onDelete(transaction),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, TransactionType? type) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == type,
      onSelected: (_) => setState(() => _filter = type),
    );
  }
}
