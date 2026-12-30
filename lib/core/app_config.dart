import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'i18n/translator.dart';

/// Ilova sozlamalari: server manzili, mavzu va til. Qurilmada saqlanadi.
class AppConfig extends ChangeNotifier {
  AppConfig(this._prefs);

  static const _serverKey = 'server_url';
  static const _darkKey = 'dark_theme';
  static const _phoneKey = 'remembered_phone';
  static const _langKey = 'lang';
  static const _dictionaryAsset = 'assets/i18n.json';

  /// Ishlab turgan server. Mahalliy backend bilan ishlash uchun manzilni ilovada o'zgartiring
  /// (Android emulyatorida kompyuterning `localhost`i — http://10.0.2.2:5080) yoki yig'ishda
  /// `--dart-define=API_URL=...` bering.
  static const defaultServerUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://ilgor-uz-backend.onrender.com',
  );

  final SharedPreferences _prefs;

  static Future<AppConfig> load() async {
    final config = AppConfig(await SharedPreferences.getInstance());
    await config._applyLang(config.lang);
    return config;
  }

  /// Interfeys tili (sukut bo'yicha — o'zbekcha).
  AppLang get lang => AppLang.parse(_prefs.getString(_langKey));

  Future<void> setLang(AppLang value) async {
    await _prefs.setString(_langKey, value.code);
    await _applyLang(value);
    notifyListeners();
  }

  /// Ruscha va inglizcha uchun lug'at faqat kerak bo'lganda o'qiladi.
  Future<void> _applyLang(AppLang value) async {
    final needsDictionary = value == AppLang.ru || value == AppLang.en;
    I18n.use(
      value,
      needsDictionary ? jsonDecode(await rootBundle.loadString(_dictionaryAsset)) as Map<String, dynamic> : null,
    );
  }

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
