import 'dart:developer' as developer;

import 'package:finwise/core/api/api_exception.dart';

/// Small readers for decoded JSON. Each one throws [BadResponseException]
/// with the name of the field and logs it, so a broken response is found
/// from the console in one look.

Never _bad(String field, Object? value) {
  developer.log(
    'Bad response: field "$field" has unexpected value ${value.runtimeType}',
    name: 'finwise.api',
  );
  throw BadResponseException(field);
}

Map<String, Object?> asJsonMap(Object? value, [String field = 'body']) {
  if (value is Map<String, Object?>) return value;
  if (value is Map) return value.cast<String, Object?>();
  _bad(field, value);
}

List<Object?> asJsonList(Object? value, [String field = 'body']) {
  if (value is List) return value;
  _bad(field, value);
}

String readString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  if (value is num) return value.toString();
  _bad(key, value);
}

String? readOptionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value.trim().isEmpty ? null : value;
  _bad(key, value);
}

double readDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null) return parsed;
  }
  _bad(key, value);
}

int readInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  _bad(key, value);
}

DateTime? readOptionalDate(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null || value == '') return null;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  if (value is num) {
    return DateTime.fromMillisecondsSinceEpoch(
      value.toInt() * 1000,
      isUtc: true,
    );
  }
  _bad(key, value);
}
