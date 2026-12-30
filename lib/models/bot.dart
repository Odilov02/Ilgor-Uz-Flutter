import '../core/api_client.dart';

/// Telegram botidan nimalar kelib turishi. Har biri alohida yoqiladi.
enum BotOption {
  sales('sales'),
  money('money'),
  changes('changes'),
  leads('leads'),
  account('account'),
  dailyReport('dailyReport');

  const BotOption(this.wire);

  /// API dagi nomi.
  final String wire;

  static BotOption? parse(Object? value) {
    for (final option in values) {
      if (option.wire == value) return option;
    }
    return null; // server yangi band qo'shgan bo'lsa, eski ilova uni ko'rsatmaydi
  }
}

/// Joriy foydalanuvchining bot sozlamalari.
class BotSettings {
  const BotSettings({
    required this.enabled,
    required this.botUsername,
    required this.linked,
    required this.options,
    required this.available,
  });

  factory BotSettings.fromJson(Json json) => BotSettings(
    enabled: json['enabled'] == true,
    botUsername: json['botUsername'] as String?,
    linked: json['linked'] == true,
    options: _options(json['options']),
    available: _options(json['available']).toList(),
  );

  /// Serverda bot yoqilganmi.
  final bool enabled;

  /// Botning Telegramdagi nomi (@siz).
  final String? botUsername;

  /// Foydalanuvchi botga ulanganmi.
  final bool linked;

  /// Yoqilgan bandlar.
  final Set<BotOption> options;

  /// Shu foydalanuvchiga tegishli bandlar (lavozim va ruxsatlarga qarab).
  final List<BotOption> available;

  static Set<BotOption> _options(Object? value) => {
    for (final item in value as List<dynamic>? ?? const []) ?BotOption.parse(item),
  };
}
