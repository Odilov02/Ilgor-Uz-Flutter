/// Ilovaning barcha ekranlari Material kutubxonasini shu fayl orqali oladi.
/// Farqi bitta: [Text] ko'rsatiladigan matnni joriy tilga o'giradi, shuning uchun
/// ekranlarda matnlar o'zbekcha yoziladi va tilni bilish shart emas.
library;

import 'package:material_ui/material_ui.dart' as m;

import 'i18n/translator.dart';

export 'package:material_ui/material_ui.dart' hide Text;

export 'i18n/translator.dart' show tr;

class Text extends m.StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
  });

  final String data;
  final m.TextStyle? style;
  final m.TextAlign? textAlign;
  final bool? softWrap;
  final m.TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;

  @override
  m.Widget build(m.BuildContext context) => m.Text(
    tr(data),
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    semanticsLabel: semanticsLabel,
  );
}
