import 'package:flutter/material.dart';

import '../domain/qersh_transaction.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key, this.initialTransaction});

  final QershTransaction? initialTransaction;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late DateTime _date;
  late String _category;

  List<String> get _categories =>
      _type == TransactionType.income ? incomeCategories : expenseCategories;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTransaction;
    _type = initial?.type ?? TransactionType.expense;
    _date = initial?.date ?? DateTime.now();
    _category = initial?.category ?? _categories.first;
    _amountController = TextEditingController(
      text:
          initial == null ? '' : (initial.amountMinor / 100).toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: initial?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _date = selected);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final parsedAmount = _parseAmount(_amountController.text)!;
    final initial = widget.initialTransaction;
    final transaction = QershTransaction(
      id: initial?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      amountMinor: (parsedAmount * 100).round(),
      type: _type,
      category: _category,
      date: _date,
      note: _noteController.text.trim(),
    );
    Navigator.pop(context, transaction);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTransaction != null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar:
            AppBar(title: Text(isEditing ? 'تعديل العملية' : 'إضافة عملية')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('نوع العملية',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _TypeButton(
                      label: 'مصروف',
                      selected: _type == TransactionType.expense,
                      onTap: () => _changeType(TransactionType.expense),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeButton(
                      label: 'دخل',
                      selected: _type == TransactionType.income,
                      onTap: () => _changeType(TransactionType.income),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _amountController,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: 'ج.م',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final amount = _parseAmount(value ?? '');
                  if (amount == null || amount <= 0)
                    return 'اكتب مبلغًا أكبر من صفر';
                  if (amount > 1000000000) return 'المبلغ أكبر من الحد المسموح';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'التصنيف',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((item) =>
                        DropdownMenuItem(value: item, child: Text(item)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label:
                    Text('التاريخ: ${_date.day}/${_date.month}/${_date.year}'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'ملاحظة (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                child: Text(isEditing ? 'حفظ التعديل' : 'حفظ العملية'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _changeType(TransactionType type) {
    setState(() {
      _type = type;
      if (!_categories.contains(_category)) _category = _categories.first;
    });
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: selected ? const Color(0xFFE5F1ED) : Colors.white,
        side: BorderSide(
            color: selected ? const Color(0xFF176B55) : Colors.black12),
      ),
      child: Text(label),
    );
  }
}

double? _parseAmount(String input) {
  var normalized = input.trim().replaceAll('٬', '').replaceAll('٫', '.');
  if (normalized.contains('.') && normalized.contains(',')) {
    normalized = normalized.replaceAll(',', '');
  } else if (normalized.contains(',')) {
    final lastComma = normalized.lastIndexOf(',');
    final digitsAfterComma = normalized.length - lastComma - 1;
    normalized = digitsAfterComma == 3
        ? normalized.replaceAll(',', '')
        : normalized.replaceAll(',', '.');
  }
  const arabicDigits = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9'
  };
  arabicDigits
      .forEach((key, value) => normalized = normalized.replaceAll(key, value));
  return double.tryParse(normalized);
}
