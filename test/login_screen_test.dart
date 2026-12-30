import 'dart:convert';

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

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

/// Sotuvchi nomidan javob beradigan soxta server.
Future<http.Response> _fakeServer(http.Request request) async {
  final path = request.url.path;
  if (path == '/api/auth/login') {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    if (body['password'] != '2222') return _json({'title': "Telefon raqam yoki parol noto'g'ri"}, 401);
    return _json({
      'accessToken': 'a',
      'refreshToken': 'r',
      'user': {
        'id': 'u1',
        'name': 'Sardor Aliyev',
        'phone': '900000002',
        'role': 'seller',
        'employeeId': null,
        'permissions': ['pos', 'sales'],
      },
    });
  }
  if (path == '/api/dashboard/my') {
    return _json({
      'salesToday': 2,
      'amountToday': 350000,
      'salesThisMonth': 14,
      'amountThisMonth': 4200000,
      'employeeBalance': null,
      'recentSales': [],
    });
  }
  if (path == '/api/products') return _json([]);
  if (path == '/api/sales') return _json({'items': [], 'total': 0, 'page': 1, 'pageSize': 100});
  return _json({'title': 'Topilmadi'}, 404);
}

void main() {
  testWidgets('kirish: xato parol, so\'ng muvaffaqiyatli kirish va ruxsatga mos menyu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final config = await AppConfig.load();
    final api = ApiClient(
      baseUrl: () => 'http://server',
      tokens: MemoryTokenStore(),
      httpClient: MockClient(_fakeServer),
    );
    final auth = AuthController(api);

    await tester.pumpWidget(IlgorUzApp(config: config, api: api, auth: auth));
    await auth.restore();
    await tester.pumpAndSettle();
    expect(find.text('Kirish'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '900000002');
    await tester.enterText(find.byType(TextFormField).last, 'xato');
    await tester.tap(find.text('Kirish'));
    await tester.pumpAndSettle();
    expect(find.text("Telefon raqam yoki parol noto'g'ri"), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, '2222');
    await tester.tap(find.text('Kirish'));
    await tester.pumpAndSettle();

    // sotuvchi bosh sahifasi
    expect(find.text('Salom, Sardor'), findsOneWidget);
    expect(find.text("350 000 so'm"), findsOneWidget);
    // pastki menyu: pos va sales ruxsati bor
    expect(find.widgetWithText(NavigationDestination, 'Savdo'), findsOneWidget);
    expect(find.widgetWithText(NavigationDestination, 'Savdolar'), findsOneWidget);
    expect(config.rememberedPhone, '900000002');

    // Menyu: ruxsat yo'q bo'limlar ko'rinmaydi
    await tester.tap(find.widgetWithText(NavigationDestination, 'Menyu'));
    await tester.pumpAndSettle();
    expect(find.text('Mahsulotlar'), findsOneWidget);
    expect(find.text('Kassa'), findsNothing);
    expect(find.text('Hodimlar'), findsNothing);
  });
}
