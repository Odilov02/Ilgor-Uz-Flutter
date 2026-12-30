// Til: kirillga o'girish, lug'at bo'yicha tarjima va ilovada tilni almashtirish.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilgor_uz/app.dart';
import 'package:ilgor_uz/core/api_client.dart';
import 'package:ilgor_uz/core/app_config.dart';
import 'package:ilgor_uz/core/auth_controller.dart';
import 'package:ilgor_uz/core/i18n/translator.dart';
import 'package:ilgor_uz/core/i18n/translit.dart';
import 'package:ilgor_uz/core/token_store.dart';
import 'package:material_ui/material_ui.dart' show Size, UniqueKey;
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _dictionary() => jsonDecode(File('assets/i18n.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  tearDown(() => I18n.use(AppLang.uz, null));

  test("lotin yozuvi kirillga o'giriladi", () {
    expect(toCyrillic("Savdo va jo'natmalar"), 'Савдо ва жўнатмалар');
    expect(toCyrillic("Yangi e'lon, SHAXSIY PUL, Echki"), 'Янги эълон, ШАХСИЙ ПУЛ, Эчки');
    expect(toCyrillic("Xarajat 12 000 so'm"), 'Харажат 12 000 сўм');
    // xalqaro nomlar, havola va @nom o'zgarmaydi
    expect(toCyrillic('Excel @Ilgor_Uzbot https://t.me/x'), 'Excel @Ilgor_Uzbot https://t.me/x');
  });

  test("lug'at: aniq matn, o'zgaruvchili matn va qo'shma matn", () {
    final ru = Translator(_dictionary(), AppLang.ru);
    final en = Translator(_dictionary(), AppLang.en);

    expect(ru.translate('Saqlash'), 'Сохранить');
    expect(en.translate('Sozlamalar'), 'Settings');
    expect(en.translate('Salom, Rahbar'), 'Hello, Rahbar'); // {0} — ism o'zgarmaydi
    expect(ru.translate("Noma'lum matn 42"), "Noma'lum matn 42"); // lug'atda yo'q — o'zbekcha qoladi
    expect(en.translate('Kassa · Xarajatlar'), 'Cashbox · Expenses'); // bo'laklab
  });

  test("har bir tarjimada o'rinbosarlar saqlangan", () {
    final placeholder = RegExp(r'\{\d+\}');
    List<String> marks(String text) => placeholder.allMatches(text).map((m) => m[0]!).toList()..sort();

    _dictionary().forEach((source, targets) {
      for (final target in targets as List<dynamic>) {
        expect(marks(target as String), marks(source), reason: source);
      }
    });
  });

  testWidgets('til almashtirilsa, ekran yangi tilda chiziladi', (tester) async {
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final config = await AppConfig.load();
    final api = ApiClient(
      baseUrl: () => 'http://server',
      tokens: MemoryTokenStore(),
      httpClient: MockClient((request) async => http.Response('{"title":"Topilmadi"}', 404)),
    );
    final auth = AuthController(api);
    await auth.restore(); // saqlangan seans yo'q — kirish oynasi ochiladi
    await tester.pumpWidget(IlgorUzApp(config: config, api: api, auth: auth));
    await tester.pumpAndSettle();
    expect(find.text('Kirish'), findsWidgets); // sukut bo'yicha — o'zbekcha

    // lug'at fayli testda paket orqali o'qilmaydi, shuning uchun to'g'ridan-to'g'ri beriladi
    SharedPreferences.setMockInitialValues({'lang': 'ru'});
    I18n.use(AppLang.ru, _dictionary());
    await tester.pumpWidget(IlgorUzApp(key: UniqueKey(), config: config, api: api, auth: auth));
    await tester.pumpAndSettle();
    expect(find.text('Kirish'), findsNothing);
    expect(find.text('Войти'), findsWidgets);
    expect(find.text('Пароль'), findsWidgets); // maydon nomi ham tarjima bo'ldi

    I18n.use(AppLang.uzc, null);
    await tester.pumpWidget(IlgorUzApp(key: UniqueKey(), config: config, api: api, auth: auth));
    await tester.pumpAndSettle();
    expect(find.text('Кириш'), findsWidgets);
  });
}
