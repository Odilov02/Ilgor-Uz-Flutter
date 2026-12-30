import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api_exception.dart';
import '../../core/context_ext.dart';
import '../../data/api.dart';
import '../../models/bot.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';

/// Telegram bot: ulanish holati va botdan nimalar kelib turishini tanlash.
class BotScreen extends StatefulWidget {
  const BotScreen({super.key});

  @override
  State<BotScreen> createState() => _BotScreenState();
}

class _BotScreenState extends State<BotScreen> {
  final _view = GlobalKey<AsyncViewState<BotSettings>>();

  /// Serverdan kelgan holat ustiga qo'yiladigan eng so'nggi javob (saqlagandan keyin qayta yuklamaslik uchun).
  BotSettings? _latest;
  bool _saving = false;

  BotApi get _api => BotApi(context.api);

  Future<BotSettings> _load() async {
    final settings = await _api.settings();
    _latest = settings;
    return settings;
  }

  /// Bandni yoqadi yoki o'chiradi. Server rad etsa, tugma avvalgi holiga qaytadi.
  Future<void> _toggle(BotSettings current, BotOption option, bool on) async {
    if (_saving) return;
    final next = {...current.options};
    on ? next.add(option) : next.remove(option);

    setState(() => _saving = true);
    try {
      final saved = await _api.saveOptions(next);
      if (mounted) setState(() => _latest = saved);
    } catch (error) {
      if (mounted) showMessage(context, errorText(error), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _unlink() async {
    final agreed = await confirm(
      context,
      'Bot uziladi va xabarlar kelmay qoladi. Qayta ulash uchun botga /start yuborasiz.',
      action: 'Uzish',
    );
    if (!agreed || !mounted) return;

    try {
      final saved = await _api.unlink();
      if (!mounted) return;
      setState(() => _latest = saved);
      showMessage(context, 'Bot uzildi');
    } catch (error) {
      if (mounted) showMessage(context, errorText(error), isError: true);
    }
  }

  /// Botni Telegramda ochadi. Ochib bo'lmasa (Telegram yo'q), bot nomi nusxalanadi.
  Future<void> _openBot(String username) async {
    final opened = await launchUrl(
      Uri.parse('https://t.me/$username'),
      mode: LaunchMode.externalApplication,
    ).catchError((Object _) => false);
    if (opened || !mounted) return;

    await Clipboard.setData(ClipboardData(text: '@$username'));
    if (mounted) showMessage(context, "Bot nomi nusxalandi: @$username. Telegramda qidirib toping.");
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Telegram bot')),
    body: AsyncView<BotSettings>(key: _view, load: _load, builder: (context, loaded) => _body(_latest ?? loaded)),
  );

  Widget _body(BotSettings bot) {
    if (!bot.enabled) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListCard(
            children: [
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Bot serverda hali yoqilmagan'),
                subtitle: Text('Yoqish uchun server sozlamalariga bot tokeni kiritiladi.'),
              ),
            ],
          ),
        ],
      );
    }

    final theme = Theme.of(context);
    final isBoss = context.user.isBoss;
    final username = bot.botUsername;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListCard(
          children: [
            ListTile(
              leading: Icon(
                bot.linked ? Icons.check_circle : Icons.link_off,
                color: bot.linked ? Colors.green : theme.colorScheme.outline,
              ),
              title: Text(bot.linked ? 'Ulangan' : 'Ulanmagan'),
              subtitle: username == null ? null : Text('@$username'),
            ),
            if (!bot.linked)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  '1. Botni oching va /start yuboring.\n'
                  '2. Botdagi «Telefon raqamni yuborish» tugmasini bosing.\n'
                  '3. Telegram raqamingiz tizimdagi loginingiz bilan bir xil bo\'lishi kerak.\n'
                  '4. Ulangach, shu sahifani pastga tortib yangilang.',
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (username != null)
                    FilledButton.icon(
                      onPressed: () => _openBot(username),
                      icon: const Icon(Icons.send),
                      label: const Text('Botni ochish'),
                    ),
                  if (bot.linked)
                    OutlinedButton.icon(
                      onPressed: _unlink,
                      icon: const Icon(Icons.link_off),
                      label: const Text('Uzish'),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text('Bot nimalarni yuborsin', style: theme.textTheme.titleSmall),
        ),
        ListCard(
          children: [
            for (final option in bot.available)
              SwitchListTile(
                title: Text(_title(option)),
                subtitle: Text(_description(option, isBoss)),
                value: bot.options.contains(option),
                onChanged: _saving ? null : (on) => _toggle(bot, option, on),
              ),
          ],
        ),
        if (!bot.linked)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(
              'Sozlamalar saqlanadi, lekin xabarlar bot ulangandan keyin kela boshlaydi.',
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  static String _title(BotOption option) => switch (option) {
    BotOption.sales => "Savdo va jo'natmalar",
    BotOption.money => 'Pul harakati',
    BotOption.changes => "Boshqa o'zgarishlar",
    BotOption.leads => 'Saytdan murojaatlar',
    BotOption.account => "O'z hisobim",
    BotOption.dailyReport => 'Kun yakuni (22:00)',
  };

  /// Har bir band boshliq va sotuvchi uchun boshqa ma'noga ega: boshliq sotuvchilarni kuzatadi,
  /// sotuvchi esa o'z amallarining tasdig'ini oladi.
  static String _description(BotOption option, bool isBoss) => switch (option) {
    BotOption.sales =>
      isBoss
          ? "Sotuvchi savdo qilganda yoki jo'natma kiritganda xabar keladi"
          : "Savdo yoki jo'natma saqlanganda tasdiq keladi",
    BotOption.money =>
      isBoss
          ? "Sotuvchi kiritgan to'lovlar, xarajatlar va berilgan pullar"
          : "O'zingiz kiritgan to'lov va xarajatlar tasdig'i",
    BotOption.changes =>
      isBoss
          ? "Sotuvchilar yozuvni tahrirlaganda yoki o'chirganda"
          : "O'zingiz qilgan tahrirlash va o'chirishlar tasdig'i",
    BotOption.leads => 'Saytda kimdir ariza qoldirganda',
    BotOption.account => 'Sizga ish yozilganda, mukofot, jarima yoki pul berilganda',
    BotOption.dailyReport =>
      isBoss ? 'Savdo, xarajat, foyda, kunlik ishlar, kassa va qarzlar' : 'Shu kungi savdolaringiz va hisobingiz',
  };
}
