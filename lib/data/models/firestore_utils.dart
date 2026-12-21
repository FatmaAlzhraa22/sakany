import 'package:cloud_firestore/cloud_firestore.dart';

/// أدوات صغيرة لتحويل قيم Firestore لأنواع Dart بأمان.
/// كل الدوال بتتعامل مع القيمة وهي null أو نوع مختلف بدون ما ترمي exception،
/// عشان البيانات القديمة أو الناقصة ما تكسرش الشاشة.

DateTime? dateFrom(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return null;
}

Timestamp? timestampFrom(Object? value) {
  final date = dateFrom(value);
  return date == null ? null : Timestamp.fromDate(date);
}

String stringFrom(Object? value, {String fallback = ''}) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

double doubleFrom(Object? value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

int intFrom(Object? value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool boolFrom(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  if (value is num) return value != 0;
  return fallback;
}

List<String> stringListFrom(Object? value) {
  if (value is Iterable) {
    return value
        .map((item) => item?.toString().trim() ?? '')
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
  if (value is String && value.trim().isNotEmpty) {
    return [value.trim()];
  }
  return const <String>[];
}

Map<String, String> stringMapFrom(Object? value) {
  if (value is Map) {
    final result = <String, String>{};
    value.forEach((key, item) {
      final k = key?.toString().trim() ?? '';
      final v = item?.toString().trim() ?? '';
      if (k.isNotEmpty && v.isNotEmpty) result[k] = v;
    });
    return result;
  }
  return const <String, String>{};
}
