// Formatting without the intl package.

String _group(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(' ');
  }
  return buffer.toString();
}

/// 1234567.5 KZT -> "1 234 568 KZT"; 12.5 USD -> "12.50 USD".
String formatMoney(double amount, String currency) {
  final negative = amount < 0;
  final abs = amount.abs();
  final fixed = abs.toStringAsFixed(abs >= 1000 ? 0 : 2);
  final parts = fixed.split('.');
  final decimals = parts.length > 1 ? '.${parts[1]}' : '';
  return '${negative ? '-' : ''}${_group(parts[0])}$decimals $currency';
}

/// Exchange rates need more digits when they are small.
String formatRate(double value) {
  if (value >= 100) return value.toStringAsFixed(2);
  if (value >= 1) return value.toStringAsFixed(3);
  return value.toStringAsFixed(5);
}

String _two(int n) => n.toString().padLeft(2, '0');

String formatDate(DateTime date) =>
    '${date.year}-${_two(date.month)}-${_two(date.day)}';

String formatDateTime(DateTime date) {
  final local = date.toLocal();
  return '${formatDate(local)} ${_two(local.hour)}:${_two(local.minute)}';
}

/// "just now", "5 min ago", "3 h ago", "2 d ago".
String formatAge(Duration age) {
  if (age.inMinutes < 1) return 'just now';
  if (age.inMinutes < 60) return '${age.inMinutes} min ago';
  if (age.inHours < 24) return '${age.inHours} h ago';
  return '${age.inDays} d ago';
}

/// Accepts "1 500,50" as well as "1500.50".
double? parseAmount(String input) =>
    double.tryParse(input.replaceAll(' ', '').replaceAll(',', '.'));
