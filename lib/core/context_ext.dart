import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import 'api_client.dart';
import 'auth_controller.dart';

extension AppContext on BuildContext {
  ApiClient get api => read<ApiClient>();

  /// Tizimga kirgan foydalanuvchi (faqat kirgandan keyingi ekranlarda ishlatiladi).
  CurrentUser get user => read<AuthController>().user!;

  /// Yangi ekran ochadi; ekran `true` bilan yopilsa (ma'lumot o'zgargan), `true` qaytaradi.
  Future<bool> push(Widget screen) async =>
      await Navigator.of(this).push<bool>(
        PageRouteBuilder(
          pageBuilder: (_, _, _) => screen,
          transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
        ),
      ) ??
      false;
}
