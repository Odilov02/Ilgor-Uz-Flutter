import '../../core/ui.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' as m show Text;
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/app_config.dart';
import '../../core/auth_controller.dart';
import '../../core/i18n/translator.dart';
import 'server_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _phone = TextEditingController(text: context.read<AppConfig>().rememberedPhone);
  final _password = TextEditingController();

  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final config = context.read<AppConfig>();
    try {
      await context.read<AuthController>().login(_phone.text, _password.text);
      await config.rememberPhone(_phone.text);
    } on Exception catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorText(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<AppLang>(
            tooltip: tr('Til'),
            icon: const Icon(Icons.language),
            initialValue: context.watch<AppConfig>().lang,
            onSelected: context.read<AppConfig>().setLang,
            itemBuilder: (context) => [
              for (final lang in AppLang.values)
                PopupMenuItem(value: lang, child: m.Text(lang.title)), // til nomi tarjima qilinmaydi
            ],
          ),
          IconButton(
            tooltip: tr('Server manzili'),
            icon: const Icon(Icons.dns_outlined),
            onPressed: () => showServerDialog(context),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.factory_outlined, size: 56, color: theme.colorScheme.primary),
                  const SizedBox(height: 12),
                  Text(
                    'IlgorUz',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Ishlab chiqarish va savdo hisobi',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.username],
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
                    decoration: InputDecoration(
                      labelText: tr('Telefon raqam'),
                      prefixText: '+998 ',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) => (value ?? '').length == 9 ? null : tr("9 ta raqam kiriting"),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    obscureText: !_showPassword,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: tr('Parol'),
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                    validator: (value) => (value ?? '').isEmpty ? tr('Parolni kiriting') : null,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(onPressed: _busy ? null : _submit, child: Text(_busy ? 'Kirilmoqda…' : 'Kirish')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
