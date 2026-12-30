import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../core/api_exception.dart';
import '../core/data_version.dart';
import '../data/api.dart' show listPageSize;
import '../core/format.dart';
import '../core/theme.dart';

void showMessage(BuildContext context, String text, {bool isError = false}) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), backgroundColor: isError ? scheme.error : null));
}

/// Ma'lumotni o'zgartiradigan amalni bajaradi; server rad etsa, xabarini ko'rsatadi.
/// Muvaffaqiyatli bo'lsa `true` qaytaradi va asosiy bo'limlarga yangilanish kerakligini bildiradi.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  final dataVersion = context.read<DataVersion>();
  try {
    await action();
    dataVersion.bump();
    if (context.mounted && success != null) showMessage(context, success);
    return true;
  } catch (error) {
    if (context.mounted) showMessage(context, errorText(error), isError: true);
    return false;
  }
}

Future<bool> confirm(BuildContext context, String text, {String action = "O'chirish"}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bekor qilish')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Sarlavha va qiymatdan iborat ko'rsatkich kartasi.
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value, this.icon, this.color});

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: color ?? theme.colorScheme.primary),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ikki ustunli ko'rsatkichlar to'ri.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 10.0;
      final width = (constraints.maxWidth - gap) / 2;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final child in children) SizedBox(width: width, child: child)],
      );
    },
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
  );
}

/// Summa: kirim — yashil, chiqim / qarz — qizil.
class MoneyText extends StatelessWidget {
  const MoneyText(this.amount, {super.key, this.positive, this.signed = false});

  final double amount;

  /// `true` — yashil, `false` — qizil, `null` — oddiy rang.
  final bool? positive;

  /// Oldiga + yoki − qo'yish.
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final color = switch (positive) {
      true => positiveColor,
      false => negativeColor(context),
      null => null,
    };
    final sign = !signed
        ? ''
        : (positive ?? amount >= 0)
        ? '+'
        : '−';
    return Text(
      '$sign${formatMoney(signed ? amount.abs() : amount)}',
      style: TextStyle(fontWeight: FontWeight.w600, color: color),
    );
  }
}

/// Ro'yxat oxiridagi eslatma: faqat eng so'nggi [listPageSize] ta yozuv yuklangan bo'lsa ko'rinadi,
/// aks holda foydalanuvchi ro'yxatni to'liq deb o'ylaydi.
class PageLimitNote extends StatelessWidget {
  const PageLimitNote({super.key, required this.shown});

  /// Ekrandagi yozuvlar soni.
  final int shown;

  @override
  Widget build(BuildContext context) => shown < listPageSize
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            "Eng so'nggi $listPageSize ta yozuv ko'rsatilmoqda. Eskilari veb-saytda.",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
}

/// Ro'yxat qatorlari joylashadigan karta.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (index, child) in children.indexed) ...[if (index > 0) const Divider(height: 1), child],
      ],
    ),
  );
}
