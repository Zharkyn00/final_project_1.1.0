import 'dart:math' as math;

import 'package:finwise/core/api/json.dart';

/// The collection item: one thing the student is saving for.
class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.currency,
    this.deadline,
    this.note,
  });

  factory SavingsGoal.fromJson(Map<String, Object?> json) => SavingsGoal(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        targetAmount: readDouble(json, 'targetAmount'),
        savedAmount: readDouble(json, 'savedAmount'),
        currency: readString(json, 'currency').toUpperCase(),
        deadline: readOptionalDate(json, 'deadline'),
        note: readOptionalString(json, 'note'),
      );

  /// Empty for a goal that is not on the server yet.
  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final String currency;
  final DateTime? deadline;
  final String? note;

  bool get isNew => id.isEmpty;
  bool get isCompleted => savedAmount >= targetAmount;
  double get remaining => math.max(0.0, targetAmount - savedAmount);
  double get progress =>
      targetAmount <= 0 ? 0.0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  /// Days left until the deadline, null without one; negative when overdue.
  int? daysLeft(DateTime today) {
    final d = deadline;
    if (d == null) return null;
    final start = DateTime(today.year, today.month, today.day);
    final end = DateTime(d.year, d.month, d.day);
    return end.difference(start).inDays;
  }

  /// How much to put aside per month to reach the goal on time.
  double? monthlyNeeded(DateTime today) {
    final days = daysLeft(today);
    if (days == null || isCompleted) return null;
    final months = math.max(1, (days / 30).ceil());
    return remaining / months;
  }

  Map<String, Object?> toJson() => {
        if (!isNew) 'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'currency': currency,
        'deadline': deadline?.toIso8601String(),
        'note': note,
      };

  SavingsGoal copyWith({String? id, double? savedAmount}) => SavingsGoal(
        id: id ?? this.id,
        title: title,
        targetAmount: targetAmount,
        savedAmount: savedAmount ?? this.savedAmount,
        currency: currency,
        deadline: deadline,
        note: note,
      );

  /// The text for "Copy as text".
  String shareText(String Function(double, String) money) {
    final buffer = StringBuffer()
      ..writeln('🎯 $title')
      ..writeln(
        'Saved ${money(savedAmount, currency)} of '
        '${money(targetAmount, currency)} (${(progress * 100).round()}%)',
      );
    if (deadline case final d?) {
      buffer.writeln('Deadline: ${d.toIso8601String().substring(0, 10)}');
    }
    if (note case final n?) buffer.writeln(n);
    return buffer.toString().trim();
  }
}

const goalCurrencies = ['KZT', 'USD', 'EUR', 'RUB'];

/// Form rules. Pure functions so both orders of input can be tested.
abstract final class GoalValidators {
  static double? _parse(String? v) =>
      double.tryParse((v ?? '').replaceAll(' ', '').replaceAll(',', '.'));

  static String? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Give the goal a name';
    if (text.length > 40) return 'Keep it under 40 characters';
    return null;
  }

  static String? target(String? value) {
    final amount = _parse(value);
    if (amount == null) return 'Enter a number';
    if (amount <= 0) return 'The target must be more than zero';
    return null;
  }

  /// Depends on the target field: saved cannot exceed the target.
  static String? saved(String? value, String? targetValue) {
    final amount = _parse(value);
    if (amount == null) return 'Enter a number (0 if nothing yet)';
    if (amount < 0) return 'Cannot be negative';
    final target = _parse(targetValue);
    if (target != null && amount > target) {
      return 'Cannot be more than the target';
    }
    return null;
  }

  static String? deadline(DateTime? value, DateTime today) {
    if (value == null) return null;
    final day = DateTime(today.year, today.month, today.day);
    if (!value.isAfter(day)) return 'Pick a date in the future';
    return null;
  }

  static String? note(String? value) =>
      (value?.length ?? 0) > 200 ? 'Keep the note under 200 characters' : null;

  static double parse(String value) => _parse(value) ?? 0;
}
