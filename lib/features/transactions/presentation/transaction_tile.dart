import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../domain/qersh_transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
  });

  final QershTransaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? const Color(0xFF21866A) : const Color(0xFFE47755);
    final title =
        transaction.note.isEmpty ? transaction.category : transaction.note;
    final sign = isIncome ? '+' : '−';

    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(25),
          child: Icon(
            isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
            color: color,
          ),
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle:
            Text('${transaction.category} · ${formatDate(transaction.date)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$sign ${formatMoney(transaction.amountMinor)}',
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
            if (onDelete != null)
              IconButton(
                tooltip: 'حذف العملية',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}
