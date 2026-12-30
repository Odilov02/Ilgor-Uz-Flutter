import 'package:flutter/foundation.dart';

import '../models/user.dart';
import 'api_client.dart';
import 'api_exception.dart';

enum AuthStatus {
  restoring,
  signedOut,
  signedIn,

  /// Saqlangan seans bor, lekin serverga ulanib bo'lmadi — qayta urinish taklif qilinadi.
  unreachable,
}

/// Kirish holati: kim kirgan, seansni tiklash, kirish va chiqish.
class AuthController extends ChangeNotifier {
  AuthController(this._api) {
    _api.onSessionLost = _forget;
  }

  final ApiClient _api;

  AuthStatus status = AuthStatus.restoring;
  CurrentUser? user;

  /// [AuthStatus.unreachable] holatida ko'rsatiladigan xabar.
  String restoreError = '';

  /// Ilova ochilganda: saqlangan seans bo'lsa, tiklaydi.
  Future<void> restore() async {
    if (status != AuthStatus.restoring) {
      status = AuthStatus.restoring;
      notifyListeners();
    }
    try {
      final response = await _api.restoreSession();
      if (response != null) user = CurrentUser.fromJson(response['user'] as Json);
      status = user == null ? AuthStatus.signedOut : AuthStatus.signedIn;
    } on ApiException catch (error) {
      // token saqlanib qolgan: internet qaytgach, foydalanuvchi parolsiz davom etadi
      restoreError = error.message;
      status = AuthStatus.unreachable;
    }
    notifyListeners();
  }

  Future<void> login(String phone, String password) async {
    final response = await _api.post('auth/login', {'phone': phone, 'password': password}) as Json;
    await _api.saveSession(response);
    user = CurrentUser.fromJson(response['user'] as Json);
    status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> logout() async {
    await _api.logout();
    _forget();
  }

  Future<void> updateProfile(String name, String phone) async {
    await _api.put('auth/profile', {'name': name, 'phone': phone});
    user = CurrentUser.fromJson(await _api.get('auth/me') as Json);
    notifyListeners();
  }

  /// Parol almashganda eski tokenlar bekor bo'ladi — server yangilarini qaytaradi.
  Future<void> changePassword(String current, String next) async {
    final response = await _api.put('auth/password', {'currentPassword': current, 'newPassword': next}) as Json;
    await _api.saveSession(response);
  }

  void _forget() {
    user = null;
    status = AuthStatus.signedOut;
    notifyListeners();
  }
}
