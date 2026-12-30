import 'package:intl/intl.dart';

final _number = NumberFormat('#,##0.###', 'en_US');
final _wire = DateFormat('yyyy-MM-dd');
final _display = DateFormat('dd.MM.yyyy');
final _time = DateFormat('HH:mm');

/// 1250000 → "1 250 000"
String formatNumber(num value) => _number.format(value).replaceAll(',', ' ');

/// 1250000 → "1 250 000 so'm"
String formatMoney(num value) => "${formatNumber(value.round())} so'm";

/// Miqdor: 3 → "3", 2.5 → "2.5"
String formatQuantity(num value) => formatNumber(value);

/// Server formati: 2026-12-30
String toWireDate(DateTime date) => _wire.format(date);

/// Ko'rsatish formati: 30.12.2026
String formatDate(DateTime date) => _display.format(date);

String formatDateTime(DateTime date) => '${_display.format(date)} ${_time.format(date)}';

/// 901234567 → "+998 90 123 45 67"
String formatPhone(String phone) {
  if (phone.length != 9) return phone;
  return '+998 ${phone.substring(0, 2)} ${phone.substring(2, 5)} ${phone.substring(5, 7)} ${phone.substring(7)}';
}

String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

/// Foydalanuvchi kiritgan sonni o'qiydi: "1 250 000", "2,5" → son. Noto'g'ri bo'lsa `null`.
///
/// Bir nechta ajratgichli yozuv ("1.500.000", "1,500,000") minglik guruhlari deb olinadi. Bitta ajratgich
/// ("1.500", "2,5") esa kasr belgisi bo'lib qoladi — miqdorlarda "1.500 kg" kabi yozuv uchraydi.
double? parseNumber(String text) {
  final value = text.replaceAll(RegExp(r'\s'), '');
  if (_grouped.hasMatch(value)) return double.tryParse(value.replaceAll(RegExp('[.,]'), ''));
  return double.tryParse(value.replaceAll(',', '.'));
}

final _grouped = RegExp(r'^\d{1,3}([.,]\d{3}){2,}$');

DateTime get today {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}
