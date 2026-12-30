/// JSON qiymatlarini xavfsiz o'qish uchun yordamchilar.
library;

double asDouble(Object? value) => (value as num?)?.toDouble() ?? 0;

int asInt(Object? value) => (value as num?)?.toInt() ?? 0;

String asString(Object? value) => value as String? ?? '';

/// "2026-12-30" yoki ISO vaqt (UTC) → mahalliy vaqt.
DateTime asDate(Object? value) => DateTime.parse(value as String).toLocal();

DateTime? asDateOrNull(Object? value) => value == null ? null : asDate(value);

List<T> asList<T>(Object? value, T Function(Map<String, dynamic> json) fromJson) => [
  for (final item in (value as List? ?? const [])) fromJson(item as Map<String, dynamic>),
];
