import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'token_store.dart';

typedef Json = Map<String, dynamic>;

/// Backend bilan ishlaydigan yagona HTTP mijoz.
///
/// Har bir so'rovga kirish tokenini qo'shadi; token eskirgan bo'lsa (401), yangilash tokeni
/// bilan bir marta yangilab, so'rovni qayta yuboradi. Xatoliklar [ApiException] ga aylantiriladi.
class ApiClient {
  ApiClient({required this._baseUrl, required this._tokens, http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  // Tekin hostingdagi server bir muddat so'rov kelmasa «uxlaydi» va birinchi so'rovga bir daqiqagacha
  // javob bermaydi — shuning uchun kutish vaqti uzun.
  static const _timeout = Duration(seconds: 90);
  static const _noRefresh = ['auth/login', 'auth/refresh', 'auth/logout'];

  final String Function() _baseUrl;
  final TokenStore _tokens;
  final http.Client _http;

  String? _accessToken;
  Future<bool>? _refreshing;

  /// Seans tiklab bo'lmaydigan darajada tugaganda chaqiriladi (foydalanuvchini kirish oynasiga qaytarish uchun).
  void Function()? onSessionLost;

  Future<bool> get hasSavedSession async => (await _tokens.read()) != null;

  /// `auth/login` yoki `auth/refresh` javobidagi tokenlarni saqlaydi.
  Future<void> saveSession(Json authResponse) async {
    _accessToken = authResponse['accessToken'] as String;
    await _tokens.write(authResponse['refreshToken'] as String);
  }

  Future<void> clearSession() async {
    _accessToken = null;
    await _tokens.clear();
  }

  /// Serverda yangilash tokenini bekor qiladi va qurilmadagi seansni o'chiradi.
  /// Server javob bermasa ham qurilmadan chiqiladi.
  Future<void> logout() async {
    final refreshToken = await _tokens.read();
    try {
      if (refreshToken != null) await _send('POST', 'auth/logout', body: {'refreshToken': refreshToken});
    } on ApiException {
      // tarmoq yo'q yoki token allaqachon yaroqsiz — baribir chiqamiz
    }
    await clearSession();
  }

  Future<dynamic> get(String path, {Map<String, Object?>? query}) => _send('GET', path, query: query);
  Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body: body);
  Future<dynamic> put(String path, [Object? body]) => _send('PUT', path, body: body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  /// Saqlangan yangilash tokeni bilan seansni tiklaydi. Muvaffaqiyatli bo'lsa `auth/refresh` javobini qaytaradi;
  /// saqlangan seans yo'q yoki token yaroqsiz bo'lsa — `null`. Vaqtinchalik xatolikda (tarmoq, server band)
  /// [ApiException] tashlaydi va token saqlanib qoladi.
  Future<Json?> restoreSession() async {
    final refreshToken = await _tokens.read();
    if (refreshToken == null) return null;
    try {
      final response = await _send('POST', 'auth/refresh', body: {'refreshToken': refreshToken}) as Json;
      await saveSession(response);
      return response;
    } on ApiException catch (e) {
      if (!_isRejectedToken(e)) rethrow;
      await clearSession();
      return null;
    }
  }

  /// Server yangilash tokenini rad etdi (yaroqsiz, eskirgan yoki foydalanuvchi o'chirilgan).
  /// Tarmoq xatosi, 429 va 5xx bunga kirmaydi — ular vaqtinchalik, token hali yaroqli bo'lishi mumkin.
  static bool _isRejectedToken(ApiException e) => const {400, 401, 403}.contains(e.statusCode);

  /// Rasm va boshqa fayllarning to'liq manzili (`/uploads/...` → `http://server/uploads/...`).
  String fileUrl(String url) => url.isEmpty || url.startsWith('http') ? url : '${_baseUrl()}$url';

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    bool retried = false,
  }) async {
    final http.Response response;
    try {
      final request = http.Request(method, _uri(path, query))..headers['Accept'] = 'application/json';
      if (_accessToken != null) request.headers['Authorization'] = 'Bearer $_accessToken';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      response = await http.Response.fromStream(await _http.send(request).timeout(_timeout));
    } on TimeoutException {
      throw const ApiException("Server javob bermayapti. Internet aloqasini tekshiring");
    } on SocketException {
      throw const ApiException("Serverga ulanib bo'lmadi. Internet aloqasi va server manzilini tekshiring");
    } on http.ClientException {
      throw const ApiException("Serverga ulanib bo'lmadi. Internet aloqasi va server manzilini tekshiring");
    }

    if (response.statusCode == 401 && !retried && !_noRefresh.any(path.startsWith)) {
      if (await _refresh()) return _send(method, path, query: query, body: body, retried: true);
      onSessionLost?.call();
      throw const ApiException('Seans muddati tugadi. Qaytadan kiring', statusCode: 401);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw ApiException(_errorMessage(response), statusCode: response.statusCode);
  }

  /// Bir vaqtda kelgan bir nechta 401 uchun token faqat bir marta yangilanadi.
  Future<bool> _refresh() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  /// `false` — seans tugagan (token yo'q yoki rad etilgan). Vaqtinchalik xatolik tashqariga uzatiladi:
  /// internet uzilgani uchun foydalanuvchi tizimdan chiqarib yuborilmaydi.
  Future<bool> _doRefresh() async {
    final refreshToken = await _tokens.read();
    if (refreshToken == null) return false;
    try {
      await saveSession(await _send('POST', 'auth/refresh', body: {'refreshToken': refreshToken}) as Json);
      return true;
    } on ApiException catch (e) {
      if (!_isRejectedToken(e)) rethrow;
      await clearSession();
      return false;
    }
  }

  Uri _uri(String path, Map<String, Object?>? query) {
    final params = <String, String>{
      for (final entry in (query ?? const <String, Object?>{}).entries)
        if (entry.value != null && entry.value.toString().isNotEmpty) entry.key: entry.value.toString(),
    };
    final uri = Uri.parse('${_baseUrl()}/api/$path');
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  /// Server xatoliklarni ProblemDetails ko'rinishida qaytaradi: `title` — foydalanuvchi uchun matn,
  /// `errors` — maydonlar bo'yicha tekshiruv xabarlari.
  static String _errorMessage(http.Response response) {
    try {
      final problem = jsonDecode(utf8.decode(response.bodyBytes));
      if (problem is Map) {
        final errors = problem['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
        }
        final title = problem['title'];
        if (title is String && title.isNotEmpty) return title;
      }
    } on FormatException {
      // javob JSON emas — umumiy xabar ko'rsatiladi
    }
    return switch (response.statusCode) {
      403 => "Bu amal uchun ruxsat yo'q",
      404 => "Ma'lumot topilmadi",
      429 => "So'rovlar juda ko'p. Birozdan so'ng urinib ko'ring",
      _ => 'Serverda xatolik yuz berdi (${response.statusCode})',
    };
  }
}
