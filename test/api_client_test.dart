import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ilgor_uz/core/api_client.dart';
import 'package:ilgor_uz/core/api_exception.dart';
import 'package:ilgor_uz/core/token_store.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});

ApiClient _client(MockClient mock, TokenStore tokens) =>
    ApiClient(baseUrl: () => 'http://server', tokens: tokens, httpClient: mock);

void main() {
  test('eskirgan token yangilanadi va so\'rov qayta yuboriladi', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('refresh-1');
    final calls = <String>[];

    final api = _client(
      MockClient((request) async {
        calls.add('${request.url.path} ${request.headers['Authorization'] ?? '-'}');
        if (request.url.path == '/api/auth/refresh') {
          expect(jsonDecode(request.body), {'refreshToken': 'refresh-1'});
          return _json({'accessToken': 'access-2', 'refreshToken': 'refresh-2'});
        }
        return request.headers['Authorization'] == 'Bearer access-2' ? _json([1, 2]) : _json({}, 401);
      }),
      tokens,
    );

    expect(await api.get('products'), [1, 2]);
    expect(calls, ['/api/products -', '/api/auth/refresh -', '/api/products Bearer access-2']);
    expect(await tokens.read(), 'refresh-2');
  });

  test('bir vaqtdagi so\'rovlar uchun token bir marta yangilanadi', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('refresh-1');
    var refreshes = 0;

    final api = _client(
      MockClient((request) async {
        if (request.url.path == '/api/auth/refresh') {
          refreshes++;
          return _json({'accessToken': 'access-2', 'refreshToken': 'refresh-2'});
        }
        return request.headers.containsKey('Authorization') ? _json('ok') : _json({}, 401);
      }),
      tokens,
    );

    expect(await Future.wait([api.get('a'), api.get('b'), api.get('c')]), ['ok', 'ok', 'ok']);
    expect(refreshes, 1);
  });

  test('yangilash tokeni yaroqsiz bo\'lsa seans tugaydi', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('eski');
    var lost = false;

    final api = _client(MockClient((request) async => _json({'title': 'Yaroqsiz'}, 401)), tokens)
      ..onSessionLost = () => lost = true;

    await expectLater(api.get('products'), throwsA(isA<ApiException>().having((e) => e.isUnauthorized, '401', true)));
    expect(lost, isTrue);
    expect(await tokens.read(), isNull);
  });

  test('token yangilashdagi vaqtinchalik xatolik seansni tugatmaydi', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('refresh-1');
    var lost = false;

    final api = _client(
      MockClient((request) async => request.url.path == '/api/auth/refresh' ? _json({}, 503) : _json({}, 401)),
      tokens,
    )..onSessionLost = () => lost = true;

    await expectLater(api.get('products'), throwsA(isA<ApiException>().having((e) => e.statusCode, 'kod', 503)));
    expect(lost, isFalse);
    expect(await tokens.read(), 'refresh-1'); // internet qaytgach, shu token bilan davom etiladi

    // ilova ochilishida ham xuddi shunday: xatolik tashlanadi, token saqlanadi
    await expectLater(api.restoreSession(), throwsA(isA<ApiException>()));
    expect(await tokens.read(), 'refresh-1');
  });

  test('chiqishda yangilash tokeni serverda bekor qilinadi', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('refresh-1');
    Object? sent;

    final api = _client(
      MockClient((request) async {
        if (request.url.path == '/api/auth/logout') sent = jsonDecode(request.body);
        return http.Response('', 204);
      }),
      tokens,
    );

    await api.logout();
    expect(sent, {'refreshToken': 'refresh-1'});
    expect(await tokens.read(), isNull);
  });

  test('xatolik matni ProblemDetails dan olinadi', () async {
    final api = _client(
      MockClient(
        (request) async => switch (request.url.path) {
          '/api/sales' => _json({'title': "Omborda yetarli emas", 'status': 409}, 409),
          '/api/partners' => _json({
            'title': "Ma'lumotlar noto'g'ri",
            'errors': {
              'Name': ['Nomini kiriting'],
            },
          }, 400),
          _ => http.Response('<html>', 502),
        },
      ),
      MemoryTokenStore(),
    );

    await expectLater(
      api.post('sales', {}),
      throwsA(isA<ApiException>().having((e) => e.message, 'm', 'Omborda yetarli emas')),
    );
    await expectLater(
      api.post('partners', {}),
      throwsA(isA<ApiException>().having((e) => e.message, 'm', 'Nomini kiriting')),
    );
    await expectLater(api.get('boshqa'), throwsA(isA<ApiException>().having((e) => e.statusCode, 's', 502)));
  });

  test('so\'rov manzili: bo\'sh parametrlar tashlab ketiladi', () async {
    late Uri seen;
    final api = _client(
      MockClient((request) async {
        seen = request.url;
        return http.Response('', 204);
      }),
      MemoryTokenStore(),
    );

    expect(await api.get('sales', query: {'type': 'retail', 'partnerId': null, 'search': '', 'pageSize': 100}), isNull);
    expect(seen.toString(), 'http://server/api/sales?type=retail&pageSize=100');
    expect(api.fileUrl('/uploads/a.png'), 'http://server/uploads/a.png');
  });
}
