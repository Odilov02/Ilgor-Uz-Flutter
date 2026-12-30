import 'package:flutter_test/flutter_test.dart';
import 'package:ilgor_uz/core/app_config.dart';
import 'package:ilgor_uz/core/format.dart';

void main() {
  test('pul va miqdor formati', () {
    expect(formatMoney(1250000), "1 250 000 so'm");
    expect(formatMoney(0), "0 so'm");
    expect(formatQuantity(2.5), '2.5');
    expect(formatQuantity(3), '3');
  });

  test('kiritilgan sonni o\'qish', () {
    expect(parseNumber('1 250 000'), 1250000);
    expect(parseNumber('2,5'), 2.5);
    expect(parseNumber('abc'), isNull);
    expect(parseNumber('1.500.000'), 1500000);
    expect(parseNumber('1,500,000'), 1500000);
    expect(parseNumber('1.500'), 1.5);
  });

  test('telefon va sana', () {
    expect(formatPhone('901234567'), '+998 90 123 45 67');
    expect(toWireDate(DateTime(2026, 1, 5)), '2026-01-05');
    expect(formatDate(DateTime(2026, 1, 5)), '05.01.2026');
  });

  test('server manzilini tartibga keltirish', () {
    expect(AppConfig.normalizeUrl('192.168.1.5:5080/'), 'http://192.168.1.5:5080');
    expect(AppConfig.normalizeUrl(' https://api.ilgor.uz '), 'https://api.ilgor.uz');
    expect(AppConfig.normalizeUrl(''), AppConfig.defaultServerUrl);
  });
}
