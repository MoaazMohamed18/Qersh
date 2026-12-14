String formatMoney(int amountMinor) {
  final absolute = amountMinor.abs();
  final whole = absolute ~/ 100;
  final piastres = absolute % 100;
  final grouped = whole.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );
  final sign = amountMinor < 0 ? '−' : '';
  final amount = piastres == 0
      ? grouped
      : '$grouped.${piastres.toString().padLeft(2, '0')}';
  return '$sign$amount ج.م';
}

String formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

String formatMonth(DateTime date) {
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return '${months[date.month - 1]} ${date.year}';
}
