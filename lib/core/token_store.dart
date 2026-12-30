import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Yangilash tokeni saqlanadigan joy. Kirish tokeni faqat xotirada turadi.
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// Qurilmaning himoyalangan xotirasi (Android Keystore / iOS Keychain).
class SecureTokenStore implements TokenStore {
  const SecureTokenStore();

  static const _key = 'refresh_token';
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Testlar uchun: token faqat xotirada.
class MemoryTokenStore implements TokenStore {
  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}
