import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';
import 'api_service.dart';

// Notificações push (Firebase Cloud Messaging). Sem Firebase configurado, a app
// continua a funcionar e as notificações ficam só no ecrã «Notificações».
class Push {
  static bool _iniciado = false;
  static bool ativo = false;

  static Future<void> iniciar(GlobalKey<ScaffoldMessengerState> mensageiro) async {
    if (_iniciado || kIsWeb) return;
    _iniciado = true;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final mensagens = FirebaseMessaging.instance;
      await mensagens.requestPermission();
      FirebaseMessaging.onMessage.listen((mensagem) {
        final n = mensagem.notification;
        if (n == null) return;
        mensageiro.currentState?.showSnackBar(
          SnackBar(content: Text('${n.title ?? 'H-eco'}: ${n.body ?? ''}')),
        );
      });
      mensagens.onTokenRefresh.listen(_enviarToken);
      ativo = true;
      await registar();
    } catch (erro) {
      debugPrint('Notificações push desligadas: $erro');
    }
  }

  // Chamado depois de iniciar sessão, para ligar o telemóvel ao utilizador.
  static Future<void> registar() async {
    if (!ativo || !Api.autenticado) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _enviarToken(token);
    } catch (erro) {
      debugPrint('Sem token de push: $erro');
    }
  }

  static Future<void> _enviarToken(String token) async {
    if (!Api.autenticado) return;
    try {
      await Api.registarDispositivo(token, defaultTargetPlatform.name);
    } on ApiException catch (erro) {
      debugPrint('Não foi possível registar o telemóvel: $erro');
    }
  }
}
