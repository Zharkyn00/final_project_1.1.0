import 'package:finwise/core/util/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatMoney groups thousands and trims decimals on big sums', () {
    expect(formatMoney(1234567.4, 'KZT'), '1 234 567 KZT');
    expect(formatMoney(12.5, 'USD'), '12.50 USD');
    expect(formatMoney(-999, 'EUR'), '-999.00 EUR');
  });

  test('formatAge picks the largest unit', () {
    expect(formatAge(const Duration(seconds: 20)), 'just now');
    expect(formatAge(const Duration(minutes: 5)), '5 min ago');
    expect(formatAge(const Duration(hours: 3)), '3 h ago');
    expect(formatAge(const Duration(days: 2)), '2 d ago');
  });

  test('parseAmount accepts spaces and a decimal comma', () {
    expect(parseAmount('1 500,50'), 1500.5);
    expect(parseAmount('abc'), isNull);
  });
}
