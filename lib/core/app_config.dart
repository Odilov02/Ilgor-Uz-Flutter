import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ilova sozlamalari: server manzili va mavzu. Qurilmada saqlanadi.
class AppConfig extends ChangeNotifier {
  AppConfig(this._prefs);

  static const _serverKey = 'server_url';
  static const _darkKey = 'dark_theme';
  static const _phoneKey = 'remembered_phone';

  /// Ishlab turgan server. Mahalliy backend bilan ishlash uchun manzilni ilovada o'zgartiring
  /// (Android emulyatorida kompyuterning `localhost`i — http://10.0.2.2:5080) yoki yig'ishda
  /// `--dart-define=API_URL=...` bering.
  static const defaultServerUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://ilgor-uz-backend.onrender.com',
  );

  final SharedPreferences _prefs;

  static Future<AppConfig> load() async => AppConfig(await SharedPreferences.getInstance());

  String get serverUrl => _prefs.getString(_serverKey) ?? defaultServerUrl;
  bool get isDark => _prefs.getBool(_darkKey) ?? false;
  String get rememberedPhone => _prefs.getString(_phoneKey) ?? '';

  Future<void> setServerUrl(String value) async {
    await _prefs.setString(_serverKey, normalizeUrl(value));
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    await _prefs.setBool(_darkKey, value);
    notifyListeners();
  }

  Future<void> rememberPhone(String phone) => _prefs.setString(_phoneKey, phone);

  /// "192.168.1.5:5080/" → "http://192.168.1.5:5080"
  static String normalizeUrl(String value) {
    var url = value.trim();
    if (url.isEmpty) return defaultServerUrl;
    if (!url.startsWith('http://') && !url.startsWith('https://')) url = 'http://$url';
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }
}
