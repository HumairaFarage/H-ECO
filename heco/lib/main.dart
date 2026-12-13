import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'services/api_service.dart';
import 'services/fila_offline.dart';
import 'services/push.dart';

final mensageiroGlobal = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sessaoIniciada = await Api.restaurarSessao();
  runApp(Heco(sessaoIniciada: sessaoIniciada));
  Push.iniciar(mensageiroGlobal);
  FilaOffline.enviar();
}

class Heco extends StatelessWidget {
  final bool sessaoIniciada;
  const Heco({super.key, required this.sessaoIniciada});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'H-eco',
      theme: criarTema(),
      scaffoldMessengerKey: mensageiroGlobal,
      home: sessaoIniciada ? const MainNavigationScreen() : const AuthScreen(),
    );
  }
}
