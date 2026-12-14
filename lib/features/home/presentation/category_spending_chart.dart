import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../transactions/domain/qersh_transaction.dart';

class CategorySpendingChart extends StatelessWidget {
  const CategorySpendingChart({
    super.key,
    required this.transactions,
  });

  final List<QershTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final totals = <String, int>{};

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.expense) {
        totals.update(
          transaction.category,
              (amount) => amount + transaction.amountMinor,
          ifAbsent: () => transaction.amountMinor,
        );
      }
    }

    final categories = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalExpenses = categories.fold<int>(
      0,
          (total, category) => total + category.value,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مصروفاتي حسب التصنيف',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'أعلى 5 تصنيفات صرفًا هذا الشهر',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            if (categories.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('سجّل مصروفًا عشان يظهر الرسم هنا'),
                ),
              )
            else
              ...categories.take(5).map((category) {
                final share = category.value / totalExpenses;
                final percentage = (share * 100).round();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              category.key,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '$percentage% · ${formatMoney(category.value)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      LinearProgressIndicator(
                        value: share,
                        minHeight: 8,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}