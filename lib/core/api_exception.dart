/// Server rad etgan yoki bajarib bo'lmagan so'rov. [message] foydalanuvchiga ko'rsatishga tayyor.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  /// HTTP holat kodi; tarmoq xatosida `null`.
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Istalgan xatolikdan foydalanuvchiga ko'rsatiladigan matn.
String errorText(Object error) =>
    error is ApiException ? error.message : "Kutilmagan xatolik yuz berdi. Qaytadan urinib ko'ring";
