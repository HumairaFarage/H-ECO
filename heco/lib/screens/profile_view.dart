import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../services/api_service.dart';
import 'auth_screen.dart';
import 'indicadores_screen.dart';
import 'notificacoes_screen.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String _capitalizarCadaPalavra(String texto) {
    if (texto.isEmpty) return '';
    return texto
        .split(' ')
        .map((palavra) {
          if (palavra.isEmpty) return '';
          return palavra[0].toUpperCase() + palavra.substring(1).toLowerCase();
        })
        .join(' ');
  }

  Future<void> _irParaEntrada(BuildContext context) async {
    await Api.terminarSessao();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (rota) => false,
    );
  }

  void _mostrarDados(BuildContext context) {
    final utilizador = Api.utilizador!;
    final tipoContaFormatado = _capitalizarCadaPalavra(utilizador.tipo);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Dados pessoais'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nome: ${utilizador.nome}'),
            const SizedBox(height: 8),
            Text('Email: ${utilizador.email}'),
            const SizedBox(height: 8),
            Text('Tipo de conta: $tipoContaFormatado'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _mostrarPrivacidade(BuildContext context) {
    final cidadao = Api.utilizador?.tipo == 'cidadão';
    showDialog<void>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Privacidade'),
        content: const SingleChildScrollView(
          child: Text(
            'O H-eco guarda o seu nome, email, os reportes que faz (estado, '
            'fotografia, hora e a posição no momento do reporte) e o '
            'identificador do telemóvel para notificações.\n\n'
            'A posição serve só para confirmar que está junto ao contentor. '
            'As fotografias só são vistas pela equipa de recolha.\n\n'
            'Pode eliminar a conta a qualquer momento: os seus dados pessoais '
            'são apagados e os reportes ficam anónimos.',
          ),
        ),
        actions: [
          if (cidadao)
            TextButton(
              onPressed: () {
                Navigator.of(dialogo).pop();
                _confirmarEliminacao(context);
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFD6554F),
              ),
              child: const Text('Eliminar a minha conta'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminacao(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Eliminar conta?'),
        content: const Text(
          'Esta ação não pode ser desfeita. Os seus dados pessoais são apagados '
          'e deixa de conseguir entrar com este email.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD6554F),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await Api.eliminarConta();
      if (!context.mounted) return;
      mensageiro.showSnackBar(
        const SnackBar(content: Text('A sua conta foi eliminada.')),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (rota) => false,
      );
    } on ApiException catch (e) {
      mensageiro.showSnackBar(SnackBar(content: Text(e.mensagem)));
    }
  }

  Widget _item(IconData icone, String texto, VoidCallback aoTocar) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: Icon(icone, color: AppColors.label),
        title: Text(texto, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.textSecondary,
        ),
        onTap: aoTocar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final utilizador = Api.utilizador;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil'), centerTitle: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.softGreen,
              child: Text(
                utilizador?.iniciais ?? '?',
                style: const TextStyle(
                  fontSize: 24,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              utilizador?.nome ?? 'Sem sessão iniciada',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.title,
              ),
            ),
            if (utilizador != null)
              Text(
                utilizador.email,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  if (utilizador != null) ...[
                    _item(
                      Icons.person_outline,
                      'Dados pessoais',
                      () => _mostrarDados(context),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                  ],
                  _item(
                    Icons.notifications_none,
                    'Notificações',
                    () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NotificacoesScreen(),
                      ),
                    ),
                  ),
                  if (utilizador != null && utilizador.fazRecolha) ...[
                    const Divider(height: 1, color: AppColors.border),
                    _item(
                      Icons.insights_outlined,
                      'Indicadores',
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const IndicadoresScreen(),
                        ),
                      ),
                    ),
                  ],
                  const Divider(height: 1, color: AppColors.border),
                  _item(
                    Icons.shield_outlined,
                    'Privacidade',
                    () => _mostrarPrivacidade(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _irParaEntrada(context),
                icon: Icon(utilizador != null ? Icons.logout : Icons.login),
                label: Text(utilizador != null ? 'Terminar sessão' : 'Entrar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'h-eco · versão 1.1.0',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
