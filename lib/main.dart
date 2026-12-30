import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/app_config.dart';
import 'core/auth_controller.dart';
import 'core/token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = await AppConfig.load();
  final api = ApiClient(baseUrl: () => config.serverUrl, tokens: const SecureTokenStore());
  final auth = AuthController(api);

  runApp(IlgorUzApp(config: config, api: api, auth: auth));
  await auth.restore();
}
