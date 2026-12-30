import 'package:flutter/foundation.dart';

/// Serverdagi ma'lumot shu ilovadan o'zgartirilganini bildiradi. Asosiy bo'limlar (bosh sahifa,
/// savdolar, yangi savdo) buni tinglab, o'z ma'lumotini yangilaydi — boshqa ekranda qilingan
/// o'zgarishdan keyin eski raqamlar ko'rinib qolmasligi uchun.
class DataVersion extends ChangeNotifier {
  void bump() => notifyListeners();
}
