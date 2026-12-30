import '../core/json.dart';
import 'enums.dart';

/// Tizimga kirgan foydalanuvchi.
class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.isBoss,
    required this.employeeId,
    required this.permissions,
  });

  factory CurrentUser.fromJson(Map<String, dynamic> json) => CurrentUser(
        id: json['id'] as String,
        name: asString(json['name']),
        phone: asString(json['phone']),
        isBoss: json['role'] == 'boss',
        employeeId: json['employeeId'] as String?,
        permissions: Permission.parseAll(json['permissions']),
      );

  final String id;
  final String name;
  final String phone;
  final bool isBoss;

  /// Bog'langan hodim kartochkasi («Mening hisobim» uchun).
  final String? employeeId;
  final Set<Permission> permissions;

  String get roleLabel => isBoss ? 'Boshliq' : 'Sotuvchi';

  /// Boshliqqa savdo kiritishdan boshqa hamma bo'lim ochiq: savdoni sotuvchi kiritadi, boshliq nazorat qiladi.
  bool can(Permission permission) =>
      isBoss ? permission != Permission.pos : permissions.contains(permission);

  bool canAny(Iterable<Permission> any) => any.any(can);

  /// Hamkorga jo'natma kiritish — faqat «Hamkorlar» ruxsati bor sotuvchi.
  bool get canShip => !isBoss && permissions.contains(Permission.partners);

  /// «Mening hisobim» — hodim kartochkasi bog'langan sotuvchi uchun.
  bool get hasOwnAccount => !isBoss && employeeId != null;

  bool get canDelete => isBoss || permissions.contains(Permission.deleteRecords);
}
