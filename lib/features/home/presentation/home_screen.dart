import 'package:flutter/material.dart';
import 'category_spending_chart.dart';
import '../../../core/branding/qersh_logo.dart';
import '../../../core/formatters.dart';
import '../../../core/qersh_controller.dart';
import '../../transactions/domain/qersh_transaction.dart';
import '../../transactions/presentation/transaction_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onAdd,
    required this.onSeeAll,
    required this.onEdit,
  });

  final QershController controller;
  final VoidCallback onAdd;
  final VoidCallback onSeeAll;
  final ValueChanged<QershTransaction> onEdit;

  @override
  Widget build(BuildContext context) {
    final spent = controller.monthExpenses;
    final budget = controller.monthBudget;
    final budgetProgress =
        budget == 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0).toDouble();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          Row(
            children: [
              const QershLogo(size: 50),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('أهلاً بيك 👋',
                        style: TextStyle(color: Colors.black54)),
                    SizedBox(height: 4),
                    Text('ملخصك المالي',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'إضافة عملية',
                onPressed: onAdd,
                icon: const Icon(Icons.add_circle_outline, size: 30),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _MonthSelector(controller: controller),
          const SizedBox(height: 14),
          _BalanceCard(amount: formatMoney(controller.monthNet)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'الدخل',
                  amount: formatMoney(controller.monthIncome),
                  icon: Icons.south_west_rounded,
                  color: const Color(0xFF21866A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryCard(
                  title: 'المصروفات',
                  amount: formatMoney(spent),
                  icon: Icons.north_east_rounded,
                  color: const Color(0xFFE47755),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CategorySpendingChart(
            transactions: controller.monthTransactions,
          ),
          if (budget > 0) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الميزانية الشهرية'),
                        Text('${formatMoney(spent)} من ${formatMoney(budget)}'),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: budgetProgress,
                      minHeight: 8,
                      color:
                          spent > budget ? Colors.red : const Color(0xFF21866A),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('آخر العمليات',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              TextButton(onPressed: onSeeAll, child: const Text('عرض الكل')),
            ],
          ),
          if (controller.monthTransactions.isEmpty)
            const _EmptyTransactions()
          else
            ...controller.monthTransactions.take(5).map(
                  (item) => TransactionTile(
                    transaction: item,
                    onTap: () => onEdit(item),
                  ),
                ),
        ],
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({required this.controller});

  final QershController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'الشهر السابق',
          onPressed: () => controller.moveMonth(-1),
          icon: const Icon(Icons.chevron_right),
        ),
        Text(formatMonth(controller.selectedMonth),
            style: const TextStyle(fontWeight: FontWeight.w600)),
        IconButton(
          tooltip: 'الشهر التالي',
          onPressed: () => controller.moveMonth(1),
          icon: const Icon(Icons.chevron_left),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF176B55), Color(0xFF104C3D)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('صافي الشهر', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(amount,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('الدخل ناقص المصروفات المسجلة',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.title,
      required this.amount,
      required this.icon,
      required this.color});

  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(amount,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 40, color: Colors.black38),
            SizedBox(height: 8),
            Text('مفيش عمليات في الشهر ده'),
          ],
        ),
      );
}
