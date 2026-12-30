// Har bir ekranni namuna ma'lumotlar (test/fixtures — backendning haqiqiy javoblari) bilan ochib ko'radi.
// Kichik telefon o'lchamida chiziladi, shuning uchun sig'may qolgan (overflow) joylar ham xato beradi.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilgor_uz/app.dart';
import 'package:ilgor_uz/core/api_client.dart';
import 'package:ilgor_uz/core/app_config.dart';
import 'package:ilgor_uz/core/auth_controller.dart';
import 'package:ilgor_uz/core/token_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _id = RegExp(r'[0-9a-f-]{36}');

/// Yuborilgan o'zgartirish so'rovlari: "POST /api/sales/retail".
final _writes = <String>[];

/// Savdolar ro'yxati so'ralgan filtrlar (`type` parametri; filtrsiz — null).
final _salesFilters = <String?>[];

/// Soxta serverdagi bot holati.
var _botLinked = true;
var _botOptions = <Object?>['sales', 'dailyReport'];

/// true bo'lsa, savdo yaratish so'rovi rad etiladi.
var _rejectSales = false;

Future<http.Response> _server(http.Request request, {required bool boss}) async {
  http.Response json(String body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});
  String fixture(String name) => File('test/fixtures/$name.json').readAsStringSync();

  final path = request.url.path.replaceFirst('/api/', '');
  if (path == 'auth/login') {
    return json(
      jsonEncode({
        'accessToken': 'a',
        'refreshToken': 'r',
        'user': {
          'id': 'u1',
          'name': boss ? 'Rahbar' : 'Sardor Aliyev',
          'phone': boss ? '900000001' : '900000002',
          'role': boss ? 'boss' : 'seller',
          'employeeId': boss ? null : 'e1',
          'permissions': boss ? [] : ['pos', 'sales', 'partners'],
        },
      }),
    );
  }
  if (request.method == 'POST' && path.startsWith('sales/') && _rejectSales) {
    return json('{"title":"Mangal: omborda 1 ta bor, 2 ta sotib bo\'lmaydi"}', 409);
  }
  if (path.startsWith('bot')) {
    if (request.method != 'GET') _writes.add('${request.method} /api/$path');
    if (request.method == 'PUT') _botOptions = [...(jsonDecode(request.body) as Map)['options'] as List];
    if (request.method == 'DELETE') _botLinked = false;
    return json(
      jsonEncode({
        'enabled': true,
        'botUsername': 'test_bot',
        'linked': _botLinked,
        'options': _botOptions,
        'available': boss
            ? ['sales', 'money', 'changes', 'leads', 'dailyReport']
            : ['sales', 'money', 'changes', 'dailyReport'],
      }),
    );
  }
  if (path == 'sales') _salesFilters.add(request.url.queryParameters['type']);
  if (request.method != 'GET') {
    _writes.add('${request.method} /api/$path');
    return path.startsWith('sales/') ? json(fixture('sale')) : json('{}');
  }

  final name = switch (path.replaceAll(_id, '{id}')) {
    'dashboard' => 'dashboard',
    'products' => 'products',
    'sales' => 'sales',
    'sales/{id}' => 'sale',
    'partners' => 'partners',
    'partners/{id}' => 'partner',
    'partners/{id}/statement' => 'partner-statement',
    'cashbox/balances' => 'balances',
    'cashbox/ledger' => 'ledger',
    'expenses' => 'expenses',
    'expense-categories' => 'expense-categories',
    'work' => 'work',
    'employees' => 'employees',
    'employees/{id}' || 'employees/me' => 'employee',
    'employees/{id}/statement' || 'employees/me/statement' => 'employee-statement',
    'leads' => 'leads',
    _ => null,
  };
  if (name != null) return json(fixture(name));
  if (path == 'dashboard/my') {
    return json(
      '{"salesToday":1,"amountToday":120000,"salesThisMonth":5,"amountThisMonth":900000,'
      '"employeeBalance":-50000,"recentSales":[]}',
    );
  }
  return json('{"title":"Topilmadi: $path"}', 404);
}

Future<void> _signIn(WidgetTester tester, {required bool boss}) async {
  // kichik telefon: 360 × 720
  tester.view.physicalSize = const Size(1080, 2160);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _writes.clear();
  _salesFilters.clear();
  _rejectSales = false;
  _botLinked = true;
  _botOptions = ['sales', 'dailyReport'];

  SharedPreferences.setMockInitialValues({});
  final config = await AppConfig.load();
  final api = ApiClient(
    baseUrl: () => 'http://server',
    tokens: MemoryTokenStore(),
    httpClient: MockClient((request) => _server(request, boss: boss)),
  );
  final auth = AuthController(api);
  await auth.login(boss ? '900000001' : '900000002', 'parol');

  await tester.pumpWidget(IlgorUzApp(config: config, api: api, auth: auth));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// Menyudan bo'limni ochadi.
Future<void> _openFromMenu(WidgetTester tester, String title) => _tap(tester, find.widgetWithText(ListTile, title));

void main() {
  testWidgets('boshliq: barcha bo\'limlar ochiladi', (tester) async {
    await _signIn(tester, boss: true);

    // bosh sahifa
    expect(find.text('Salom, Rahbar'), findsOneWidget);
    expect(find.text('Kassada jami'), findsOneWidget);
    expect(find.widgetWithText(NavigationDestination, 'Savdo'), findsNothing); // savdoni sotuvchi kiritadi

    // savdolar: filtr almashsa, ro'yxat serverdan qayta so'raladi
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Savdolar'));
    expect(find.textContaining('№'), findsWidgets);
    await _tap(tester, find.text("Jo'natma"));
    expect(_salesFilters, [null, 'partner']);
    await _tap(tester, find.text('Hammasi'));
    expect(_salesFilters, [null, 'partner', null]);
    await _tap(tester, find.textContaining('№'));
    expect(find.text('Mahsulotlar'), findsOneWidget);
    expect(find.byTooltip("O'chirish"), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tap(tester, find.widgetWithText(NavigationDestination, 'Menyu'));
    expect(find.text('Mening hisobim'), findsNothing);

    await _openFromMenu(tester, 'Mahsulotlar');
    expect(find.textContaining('chakana'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // hamkorlar → hamkor sahifasi → to'lov oynasi
    await _openFromMenu(tester, 'Hamkorlar');
    expect(find.text('Jami qarzdorlik'), findsOneWidget);
    await _tap(tester, find.descendant(of: find.byType(Card), matching: find.byType(ListTile)));
    expect(find.text('Hisob varaqasi'), findsOneWidget);
    expect(find.text("Jo'natma"), findsNothing); // boshliq jo'natma kiritmaydi
    await _tap(tester, find.text("To'lov"));
    await tester.enterText(find.widgetWithText(TextFormField, 'Summa'), '150 000');
    await _tap(tester, find.text('Saqlash'));
    expect(_writes, ['POST /api/partner-payments']);
    expect(find.text('Hisob varaqasi'), findsOneWidget); // oyna yopildi
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(FloatingActionButton));
    expect(find.text('Yangi hamkor'), findsOneWidget);
    await _tap(tester, find.text('Saqlash'));
    expect(find.text('Nomini kiriting'), findsOneWidget); // bo'sh forma yuborilmaydi
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openFromMenu(tester, 'Kassa');
    expect(find.text('Jami pul'), findsOneWidget);
    expect(find.text('Pul harakati'), findsOneWidget);
    await _tap(tester, find.text("O'tkazma"));
    expect(find.text('Qayerdan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openFromMenu(tester, 'Xarajatlar');
    await _tap(tester, find.byType(FloatingActionButton));
    expect(find.text('Yangi xarajat'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openFromMenu(tester, 'Ishlab chiqarish');
    await _tap(tester, find.text('Ish yozish'));
    expect(find.text('Hodim'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openFromMenu(tester, 'Hodimlar');
    expect(find.text("To'lanishi kerak"), findsOneWidget);
    await _tap(tester, find.descendant(of: find.byType(Card), matching: find.byType(ListTile)));
    await _tap(tester, find.text('Pul berish'));
    expect(find.text('Summa'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openFromMenu(tester, 'Murojaatlar');
    expect(find.text('Izoh'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // profil va chiqish (menyu pastga aylantirilgan — profil kartasi tepada)
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(ListTile, 'Rahbar'));
    await _tap(tester, find.text("Parolni o'zgartirish"));
    expect(find.text('Joriy parol'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Telegram bot: holat, bandlarni yoqish-o'chirish, uzish
    _writes.clear();
    await _tap(tester, find.text('Telegram bot'));
    expect(find.text('Ulangan'), findsOneWidget);
    expect(find.text('@test_bot'), findsOneWidget);
    expect(find.text("O'z hisobim"), findsNothing); // boshliqqa tegishli emas
    expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Pul harakati')).value, isFalse);
    await _tap(tester, find.widgetWithText(SwitchListTile, 'Pul harakati'));
    expect(_writes, ['PUT /api/bot/options']);
    expect(_botOptions, containsAll(['sales', 'dailyReport', 'money']));
    expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Pul harakati')).value, isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, 800)); // ro'yxat boshiga qaytish
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Uzish'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Uzish'));
    expect(find.text('Ulanmagan'), findsOneWidget);
    expect(find.textContaining('/start yuboring'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Chiqish'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Chiqish'));
    expect(find.text('Kirish'), findsOneWidget);
  });

  testWidgets('sotuvchi: savatcha orqali chakana savdo', (tester) async {
    await _signIn(tester, boss: false);
    expect(find.text('Mening qarzim'), findsOneWidget);

    await _tap(tester, find.widgetWithText(NavigationDestination, 'Savdo'));
    final product = find.descendant(of: find.byType(ListView), matching: find.byType(ListTile));
    await _tap(tester, product);
    await _tap(tester, product); // ikkinchi marta — miqdor 2
    await _tap(tester, find.byIcon(Icons.shopping_cart_checkout));

    expect(find.text('Savatcha'), findsOneWidget);
    expect(find.textContaining('× 2 ='), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Chegirma (ixtiyoriy)'), '1000');

    // server rad etsa, xabar oynaning o'zida ko'rinadi va savatcha saqlanib qoladi
    _rejectSales = true;
    await _tap(tester, find.text('Sotish'));
    expect(find.textContaining("sotib bo'lmaydi"), findsOneWidget);
    expect(find.text('Savatcha'), findsOneWidget);
    expect(find.textContaining('× 2 ='), findsOneWidget);

    _rejectSales = false;
    await _tap(tester, find.text('Sotish'));
    expect(_writes, ['POST /api/sales/retail']);
    expect(find.text('Savdo saqlandi'), findsOneWidget);
    await _tap(tester, find.text('Yopish'));
    expect(find.text('Savatcha'), findsNothing);
    expect(find.byIcon(Icons.shopping_cart_checkout), findsNothing); // savatcha bo'shadi

    // jo'natma tugmasi sotuvchida bor
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Menyu'));
    expect(find.text('Mening hisobim'), findsOneWidget);
    await _openFromMenu(tester, 'Hamkorlar');
    await _tap(tester, find.descendant(of: find.byType(Card), matching: find.byType(ListTile)));
    await _tap(tester, find.text("Jo'natma"));
    expect(find.textContaining("Jo'natma: "), findsOneWidget);
  });
}
