import '../../core/ui.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' as m show Text;
import 'package:provider/provider.dart';

import '../../core/app_config.dart';
import '../../core/auth_controller.dart';
import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../core/i18n/translator.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import '../auth/server_dialog.dart';
import '../bot/bot_screen.dart';

/// Profil va ilova sozlamalari.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    if (!await confirm(context, 'Tizimdan chiqasizmi?', action: 'Chiqish') || !context.mounted) return;
    await context.read<AuthController>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final config = context.watch<AppConfig>();
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListCard(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(user.name),
                subtitle: Text('${user.roleLabel} · ${formatPhone(user.phone)}'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => context.push(const _ProfileFormScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text("Parolni o'zgartirish"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(const _PasswordFormScreen()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListCard(
            children: [
              ListTile(
                leading: const Icon(Icons.send_outlined),
                title: const Text('Telegram bot'),
                subtitle: const Text('Xabarlar va hisobotlar telefoningizga kelib turadi'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(const BotScreen()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListCard(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text("Qorong'i mavzu"),
                value: config.isDark,
                onChanged: config.setDark,
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('Til'),
                trailing: DropdownButton<AppLang>(
                  value: config.lang,
                  underline: const SizedBox.shrink(),
                  onChanged: (lang) => lang == null ? null : config.setLang(lang),
                  items: [
                    for (final lang in AppLang.values)
                      DropdownMenuItem(value: lang, child: m.Text(lang.title)), // til nomi tarjima qilinmaydi
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: const Text('Server manzili'),
                subtitle: Text(config.serverUrl),
                onTap: () => showServerDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Chiqish'),
          ),
        ],
      ),
    );
  }
}

class _ProfileFormScreen extends StatefulWidget {
  const _ProfileFormScreen();

  @override
  State<_ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<_ProfileFormScreen> {
  late final _name = TextEditingController(text: context.user.name);
  late final _phone = TextEditingController(text: context.user.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: 'Profil',
    onSave: () => runAction(
      context,
      () => context.read<AuthController>().updateProfile(_name.text.trim(), _phone.text),
      success: 'Profil saqlandi',
    ),
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: tr('Ism')),
        validator: (value) => (value ?? '').trim().isEmpty ? tr('Ismni kiriting') : null,
      ),
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
        decoration: InputDecoration(labelText: tr('Telefon'), prefixText: '+998 '),
        validator: (value) => (value ?? '').length == 9 ? null : tr('9 ta raqam kiriting'),
      ),
    ],
  );
}

class _PasswordFormScreen extends StatefulWidget {
  const _PasswordFormScreen();

  @override
  State<_PasswordFormScreen> createState() => _PasswordFormScreenState();
}

class _PasswordFormScreenState extends State<_PasswordFormScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: "Parolni o'zgartirish",
    onSave: () => runAction(
      context,
      () => context.read<AuthController>().changePassword(_current.text, _next.text),
      success: 'Parol yangilandi',
    ),
    children: [
      TextFormField(
        controller: _current,
        obscureText: true,
        decoration: InputDecoration(labelText: tr('Joriy parol')),
        validator: (value) => (value ?? '').isEmpty ? tr('Kiriting') : null,
      ),
      TextFormField(
        controller: _next,
        obscureText: true,
        decoration: InputDecoration(labelText: tr('Yangi parol')),
        validator: (value) => (value ?? '').length < 4 ? tr("Kamida 4 ta belgi bo'lsin") : null,
      ),
      TextFormField(
        controller: _repeat,
        obscureText: true,
        decoration: InputDecoration(labelText: tr('Yangi parol (takror)')),
        validator: (value) => value == _next.text ? null : tr('Parollar bir xil emas'),
      ),
    ],
  );
}
