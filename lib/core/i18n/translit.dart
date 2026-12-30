/// O'zbek lotin yozuvini kirill yozuviga o'giradi. Lug'at kerak emas — qoida bo'yicha ishlaydi.
library;

final _apostrophes = RegExp('[ʻ‘’`ʼ]');
const _vowels = 'aeiouAEIOUўЎ';

const _pairs = {"o'": 'ў', "g'": 'ғ', 'sh': 'ш', 'ch': 'ч', 'yo': 'ё', 'yu': 'ю', 'ya': 'я', 'ye': 'е'};
const _letters = {
  'a': 'а', 'b': 'б', 'd': 'д', 'e': 'е', 'f': 'ф', 'g': 'г', 'h': 'ҳ', 'i': 'и', 'j': 'ж', 'k': 'к', 'l': 'л',
  'm': 'м', 'n': 'н', 'o': 'о', 'p': 'п', 'q': 'қ', 'r': 'р', 's': 'с', 't': 'т', 'u': 'у', 'v': 'в', 'x': 'х',
  'y': 'й', 'z': 'з', //
};

/// Kirillga o'girilmaydigan so'zlar (xalqaro nomlar).
const _keep = {'excel', 'pdf', 'qr', 'json', 'sku', 'id', 'sms', 'pos', 'usd', 'a4', 'ok'};

final _foreign = RegExp(r'w|c(?!h)', caseSensitive: false);
final _skipToken = RegExp(r'[@/\\]|://|\.[a-z]{2,}\b|^\{\d+\}$', caseSensitive: false);
final _latin = RegExp("[A-Za-z']+");
final _hasLetter = RegExp('[A-Za-z]');
final _token = RegExp(r'\S+');

bool _isUpper(String ch) => ch != ch.toLowerCase();

String _word(String source) {
  // «c» (ch dan tashqari) va «w» o'zbek alifbosida yo'q — bu chet so'z, o'zgarishsiz qoladi
  if (_keep.contains(source.toLowerCase()) || _foreign.hasMatch(source)) return source;

  final wholeUpper = source.length > 1 && source == source.toUpperCase();
  String cased(String cyr, String sample) => !_isUpper(sample[0])
      ? cyr
      : wholeUpper
      ? cyr.toUpperCase()
      : cyr[0].toUpperCase() + cyr.substring(1);

  final out = StringBuffer();
  for (var i = 0; i < source.length;) {
    if (i + 2 <= source.length) {
      final pair = source.substring(i, i + 2);
      final mapped = _pairs[pair.toLowerCase()];
      if (mapped != null) {
        out.write(cased(mapped, pair));
        i += 2;
        continue;
      }
    }

    final ch = source[i], low = ch.toLowerCase();
    if (low == 'e') {
      // so'z boshida va unlidan keyin «э», qolgan joyda «е»
      final first = i == 0 || _vowels.contains(source[i - 1]);
      out.write(cased(first ? 'э' : 'е', ch));
    } else if (ch == "'") {
      out.write('ъ');
    } else {
      final mapped = _letters[low];
      out.write(mapped == null ? ch : cased(mapped, ch));
    }
    i++;
  }
  return out.toString();
}

/// Matnni kirillga o'giradi. Havola, pochta, @nom va {0} kabi o'rinbosarlar o'zgarmaydi.
String toCyrillic(String text) => text.replaceAll(_apostrophes, "'").replaceAllMapped(_token, (match) {
  final token = match[0]!;
  if (_skipToken.hasMatch(token)) return token;
  return token.replaceAllMapped(_latin, (part) => _hasLetter.hasMatch(part[0]!) ? _word(part[0]!) : part[0]!);
});
