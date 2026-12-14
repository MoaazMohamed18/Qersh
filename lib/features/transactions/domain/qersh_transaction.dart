enum TransactionType { income, expense }

class QershTransaction {
  const QershTransaction({
    required this.id,
    required this.amountMinor,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  final String id;
  final int amountMinor;
  final TransactionType type;
  final String category;
  final DateTime date;
  final String note;

  Map<String, Object?> toMap() => {
        'id': id,
        'amount_minor': amountMinor,
        'type': type.name,
        'category': category,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory QershTransaction.fromMap(Map<String, Object?> map) {
    return QershTransaction(
      id: map['id']! as String,
      amountMinor: map['amount_minor']! as int,
      type: TransactionType.values.byName(map['type']! as String),
      category: map['category']! as String,
      date: DateTime.parse(map['date']! as String),
      note: map['note'] as String? ?? '',
    );
  }
}

const expenseCategories = [
  'أكل وشرب',
  'مواصلات',
  'فواتير',
  'تسوق',
  'صحة',
  'تعليم',
  'ترفيه',
  'أخرى',
];

const incomeCategories = [
  'مرتب',
  'عمل حر',
  'استثمار',
  'هدية',
  'أخرى',
];
