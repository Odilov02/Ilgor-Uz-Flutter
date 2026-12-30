import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_config.dart';

/// Server manzilini o'zgartirish oynasi.
Future<void> showServerDialog(BuildContext context) async {
  final config = context.read<AppConfig>();
  final controller = TextEditingController(text: config.serverUrl);

  final url = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Server manzili'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(hintText: AppConfig.defaultServerUrl),
          ),
          const SizedBox(height: 10),
          Text(
            "Bo'sh qoldirilsa — asosiy server (${AppConfig.defaultServerUrl}). "
            "Mahalliy server uchun: emulyatorda http://10.0.2.2:5080, telefonda kompyuterning tarmoqdagi manzili.",
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor qilish')),
        TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Saqlash')),
      ],
    ),
  );

  if (url != null) await config.setServerUrl(url);
}
