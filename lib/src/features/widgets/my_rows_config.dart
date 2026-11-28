import 'package:flutter/material.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/avaliacoes_meus_espacos_page.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/informa%C3%A7%C3%B5es%20pessoais/informacoes_pessoais.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/login%20e%20seguran%C3%A7a/login_seguranca.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/my_row.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_page_header.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/reservas%20e%20avalia%C3%A7%C3%B5es/reservas_avaliacoes_page.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/pagamentos/pagamentos.dart';
import 'package:festou/src/features/bottomNavBarLocador/mensagens/mensagens.dart';
import 'package:festou/src/features/space%20card/widgets/notificacoes_page.dart';
import 'package:festou/src/models/user_model.dart';

class MyRowsConfig extends StatefulWidget {
  final UserModel userModel;
  const MyRowsConfig({super.key, required this.userModel});

  @override
  State<MyRowsConfig> createState() => _MyRowsConfigState();
}

class _MyRowsConfigState extends State<MyRowsConfig> {
  final Mensagens mensagens = const Mensagens();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MyRow(
          text: 'Informações pessoais',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const InformacoesPessoais(),
            ),
          ),
          icon1: const ProfileMenuIcon(Icons.person_rounded),
        ),
        const SizedBox(height: 12),
        MyRow(
          text: 'Login e segurança',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginSeguranca(),
            ),
          ),
          icon1: const ProfileMenuIcon(Icons.lock_rounded),
        ),
        if (!widget.userModel.locador) ...[
          const SizedBox(height: 12),
          MyRow(
            text: 'Métodos de pagamento',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const Pagamentos(),
              ),
            ),
            icon1: const ProfileMenuIcon(Icons.credit_card_rounded),
          ),
        ],
        const SizedBox(height: 12),
        MyRow(
          text: widget.userModel.locador
              ? 'Avaliações recebidas'
              : 'Minhas reservas e avaliações',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => widget.userModel.locador
                  ? const AvaliacoesMeusEspacosPage()
                  : ReservasAvaliacoesPage(userId: widget.userModel.uid),
            ),
          ),
          icon1: ProfileMenuIcon(
            widget.userModel.locador
                ? Icons.star_rounded
                : Icons.event_available_rounded,
          ),
        ),
        const SizedBox(height: 12),
        MyRow(
          text: 'Minhas notificações',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  NotificacoesPage(locador: widget.userModel.locador),
            ),
          ),
          icon1: const ProfileMenuIcon(Icons.notifications_rounded),
        ),
        if (!widget.userModel.locador) ...[
          const SizedBox(height: 12),
          StreamBuilder<int>(
            stream: mensagens.getTotalUnreadMessagesCount(),
            builder: (context, snapshot) {
              int unreadCount = snapshot.data ?? 0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  MyRow(
                    text: 'Mensagens',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Mensagens(),
                      ),
                    ),
                    icon1: const ProfileMenuIcon(Icons.chat_bubble_rounded),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: -10,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Color(0xFF7C3AED),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 17,
                          minHeight: 17,
                        ),
                        child: Center(
                          child: Text(
                            unreadCount > 99 ? '99+' : '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}
