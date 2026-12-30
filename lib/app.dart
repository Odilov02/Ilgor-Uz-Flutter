import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/app_config.dart';
import 'core/auth_controller.dart';
import 'core/theme.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_shell.dart';

class IlgorUzApp extends StatelessWidget {
  const IlgorUzApp({super.key, required this.config, required this.api, required this.auth});

  final AppConfig config;
  final ApiClient api;
  final AuthController auth;

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: config),
          ChangeNotifierProvider.value(value: auth),
          Provider.value(value: api),
        ],
        child: Consumer2<AppConfig, AuthController>(
          builder: (context, config, auth, _) => MaterialApp(
            // kirish holati o'zgarsa, navigatsiya yangidan quriladi: chiqilganda (yoki seans tugaganda)
            // ochiq qolgan ekranlar kirish oynasi ustida qolib ketmaydi
            key: ValueKey(auth.status),
            title: 'IlgorUz',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: config.isDark ? ThemeMode.dark : ThemeMode.light,
            home: switch (auth.status) {
              AuthStatus.restoring => const Scaffold(body: Center(child: CircularProgressIndicator())),
              AuthStatus.signedOut => const LoginScreen(),
              AuthStatus.signedIn => const HomeShell(),
            },
          ),
        ),
      );
}
