import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/qersh_controller.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key, required this.controller});

  final QershController controller;

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late String _shownMonthKey;

  @override
  void initState() {
    super.initState();
    _shownMonthKey = monthKey(widget.controller.selectedMonth);
    _amountController = TextEditingController(text: _initialAmount());
  }

  @override
  void didUpdateWidget(covariant BudgetScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newMonthKey = monthKey(widget.controller.selectedMonth);
    if (newMonthKey != _shownMonthKey) {
      _shownMonthKey = newMonthKey;
      _amountController.text = _initialAmount();
    }
  }

  String _initialAmount() {
    final amount = widget.controller.monthBudget;
    return amount == 0 ? '' : (amount / 100).toStringAsFixed(0);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) return;
    final normalized = _amountController.text
        .trim()
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');
    final amount = int.parse(normalized);
    await widget.controller.saveBudget(amount * 100);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتحفظت ميزانية الشهر')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budget = widget.controller.monthBudget;
    final spent = widget.controller.monthExpenses;
    final remaining = budget - spent;
    final progress =
        budget == 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0).toDouble();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.all(18),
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ميزانية الشهر',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text('حدد حدًا إجماليًا للمصروفات خلال الشهر.'),
                  const SizedBox(height: 18),
                  Form(
                    key: _formKey,
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'الميزانية',
                        suffixText: 'ج.م',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final amount = int.tryParse((value ?? '').trim());
                        if (amount == null ||
                            amount <= 0 ||
                            amount > 1000000000) {
                          return 'اكتب ميزانية بين 1 و 1,000,000,000 جنيه';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _saveBudget,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('حفظ الميزانية'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('استهلاك الميزانية',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    color: budget > 0 && spent > budget
                        ? Colors.red
                        : const Color(0xFF21866A),
                  ),
                  const SizedBox(height: 12),
                  Text('المصروف: ${formatMoney(spent)}'),
                  Text(budget == 0
                      ? 'حدد ميزانيتك عشان نتابع الصرف.'
                      : remaining >= 0
                          ? 'المتبقي: ${formatMoney(remaining)}'
                          : 'تجاوزت الميزانية بـ ${formatMoney(-remaining)}'),
                  if (budget > 0) Text('الحد: ${formatMoney(budget)}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
