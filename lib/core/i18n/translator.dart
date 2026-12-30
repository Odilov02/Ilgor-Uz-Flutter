import 'translit.dart';

/// Interfeys tili.
enum AppLang {
  uz('uz', "O'zbekcha"),
  uzc('uzc', 'Ўзбекча'),
  ru('ru', 'Русский'),
  en('en', 'English');

  const AppLang(this.code, this.title);

  final String code;

  /// Tilning o'z nomi (tanlash ro'yxatida).
  final String title;

  static AppLang parse(String? code) => values.firstWhere((lang) => lang.code == code, orElse: () => uz);
}

class _Pattern {
  _Pattern(this.regex, this.anchor, this.target, this.weight);

  final RegExp regex;
  final String anchor;
  final String target;
  final int weight;
}

final _apostrophes = RegExp('[ʻ‘’`ʼ]');
final _spaces = RegExp(r'\s+');
final _placeholder = RegExp(r'\{(\d+)\}');
final _twoLetters = RegExp('[A-Za-z]{2}');
final _notLetters = RegExp("[^A-Za-z']");

String _normalize(String text) => text.replaceAll(_apostrophes, "'").replaceAll(_spaces, ' ').trim();

/// Matn tarjimoni. Kalit — o'zbekcha matnning o'zi; lug'atda yo'q matn o'zbekcha qoladi.
/// Lug'at sayt bilan umumiy: o'zbekcha matn → [ruscha, inglizcha].
class Translator {
  Translator(Map<String, dynamic> dictionary, AppLang lang) {
    final column = lang == AppLang.ru ? 0 : 1;
    dictionary.forEach((source, targets) {
      final key = _normalize(source);
      final target = (targets as List<dynamic>)[column] as String;
      if (target.isEmpty || target == key) return;
      if (!_placeholder.hasMatch(key)) {
        _exact[key] = target;
        return;
      }

      // {0}, {1}... — o'zgaruvchi qismlar; qolgan matn aynan mos kelishi kerak
      final literals = key.split(_placeholder);
      final anchor = literals.reduce((a, b) => b.length > a.length ? b : a);
      if (anchor.replaceAll(_notLetters, '').length < 3) return;

      final regex = StringBuffer('^');
      var last = 0;
      for (final match in _placeholder.allMatches(key)) {
        regex
          ..write(RegExp.escape(key.substring(last, match.start)))
          ..write('(?<p${match[1]}>.+?)');
        last = match.end;
      }
      regex
        ..write(RegExp.escape(key.substring(last)))
        ..write(r'$');
      _patterns.add(
        _Pattern(RegExp(regex.toString(), dotAll: true), anchor, target, key.replaceAll(_placeholder, '').length),
      );
    });
    _patterns.sort((a, b) => b.weight.compareTo(a.weight));
  }

  final _exact = <String, String>{};
  final _patterns = <_Pattern>[];
  final _cache = <String, String>{};

  String translate(String text) {
    final key = _normalize(text);
    if (key.isEmpty || !_twoLetters.hasMatch(key)) return text;

    var result = _cache[key];
    if (result == null) {
      result = _lookup(key, 0) ?? key;
      if (_cache.length > 5000) _cache.clear();
      _cache[key] = result;
    }
    return result == key ? text : result;
  }

  String? _lookup(String key, int depth) {
    final exact = _exact[key];
    if (exact != null) return exact;
    if (depth > 2) return null;

    for (final pattern in _patterns) {
      if (!key.contains(pattern.anchor)) continue;
      final match = pattern.regex.firstMatch(key);
      if (match == null) continue;
      return pattern.target.replaceAllMapped(_placeholder, (placeholder) {
        final value = match.namedGroup('p${placeholder[1]}') ?? '';
        return _lookup(value.trim(), depth + 1) ?? value;
      });
    }

    // «Hodim · Ishbay», «Naqd: 5 000» kabi qo'shma matn: bo'laklari alohida tarjima qilinadi
    for (final separator in const [' · ', ' — ', ': ', ', ', ' / ', ' (']) {
      if (!key.contains(separator)) continue;
      var changed = false;
      final parts = key.split(separator).map((part) {
        final translated = _lookup(part.trim(), depth + 1);
        if (translated != null) changed = true;
        return translated ?? part;
      }).toList();
      if (changed) return parts.join(separator);
    }

    // «12 Avgust 2026», «5 dona»: sonlar orasidagi tanish so'zlar
    final words = key.split(' ');
    if (words.length > 1 && words.length <= 6) {
      final out = [for (final word in words) _exact[word] ?? word];
      var changed = false, clean = true;
      for (var i = 0; i < words.length; i++) {
        if (out[i] != words[i]) {
          changed = true;
        } else if (_twoLetters.hasMatch(words[i])) {
          clean = false;
        }
      }
      if (changed && clean) return out.join(' ');
    }
    return null;
  }
}

/// Joriy til va tarjima funksiyasi. Til [AppConfig] orqali almashtiriladi.
class I18n {
  I18n._();

  static AppLang lang = AppLang.uz;
  static Translator? _translator;

  /// Tilni yoqadi. Ruscha va inglizcha uchun lug'at beriladi.
  static void use(AppLang value, Map<String, dynamic>? dictionary) {
    lang = value;
    _translator = (value == AppLang.ru || value == AppLang.en) && dictionary != null
        ? Translator(dictionary, value)
        : null;
  }

  static String translate(String text) => switch (lang) {
    AppLang.uz => text,
    AppLang.uzc => toCyrillic(text),
    _ => _translator?.translate(text) ?? text,
  };
}

/// Matnni joriy tilga o'giradi. Matnlar kodda o'zbekcha yoziladi.
String tr(String text) => I18n.translate(text);
