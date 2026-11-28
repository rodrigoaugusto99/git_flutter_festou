import 'package:festou/src/features/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:festou/src/services/user_service.dart';

class NotificacoesPage extends StatefulWidget {
  final bool locador;
  const NotificacoesPage({super.key, this.locador = false});

  @override
  _NotificacoesPageState createState() => _NotificacoesPageState();
}

class _NotificacoesPageState extends State<NotificacoesPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  late List<Map<String, String>> notificacoes;

  @override
  void initState() {
    super.initState();
    notificacoes =
        widget.locador ? _notificacoesLocador() : _notificacoesPadrao();
  }

  List<Map<String, String>> _notificacoesPadrao() {
    return [
      {
        "path": 'lib/assets/images/image_reserva.png',
        "text1": 'Sua reserva está confirmada!',
        "text2":
            'Espaço Feliz LTDA confirmou sua reserva para o dia 10/01/2025 às 17:00h.',
        "time": '1d',
      },
      {
        "path": 'lib/assets/images/image_chat.png',
        "text1": 'Espaço Feliz LTDA enviou uma mensagem!',
        "text2":
            'Olá, compartilhar esse momento especial com você e seus convidados ser...',
        "time": '1d',
      },
      {
        "path": 'lib/assets/images/image_estrela.png',
        "text1": 'Avalie sua experiência!',
        "text2":
            'Conte-nos como foi sua experiência com Rio Top Eventos e envie sua avaliação.',
        "time": '3m',
      },
    ];
  }

  List<Map<String, String>> _notificacoesLocador() {
    return [
      {
        "path": 'lib/assets/images/image_reserva.png',
        "text1": 'Nova reserva recebida!',
        "text2":
            'Você recebeu uma nova reserva para o dia 10/01/2025 às 17:00h.',
        "time": '1d',
      },
      {
        "path": 'lib/assets/images/image_chat.png',
        "text1": 'Nova mensagem do cliente!',
        "text2": 'João enviou uma mensagem sobre a reserva do seu espaço.',
        "time": '1d',
      },
      {
        "path": 'lib/assets/images/image_estrela.png',
        "text1": 'Recebemos uma nova avaliação!',
        "text2": 'O cliente João avaliou o seu espaço, confira agora.',
        "time": '3m',
      },
    ];
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).pop(),
              child: Ink(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE8DFF8)),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withOpacity(0.07),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _ink,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notificações',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Fique por dentro das novidades',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F1FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: _accent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F1FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                color: _accent,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhuma notificação',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Quando houver novidades, elas aparecerão aqui.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _muted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: FutureBuilder<UserModel?>(
                future: UserService().getCurrentUserModel(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Erro ao carregar notificações',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: _muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data == null) {
                    return const CustomLoadingIndicator();
                  } else if (notificacoes.isEmpty) {
                    return _emptyState();
                  } else {
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      itemCount: notificacoes.length,
                      itemBuilder: (context, index) {
                        final notificacao = notificacoes[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: Key('${notificacao['text1']}_$index'),
                            direction: DismissDirection.horizontal,
                            onDismissed: (direction) {
                              setState(() {
                                notificacoes.removeAt(index);
                              });
                            },
                            background: _dismissBackground(
                              alignment: Alignment.centerLeft,
                            ),
                            secondaryBackground: _dismissBackground(
                              alignment: Alignment.centerRight,
                            ),
                            child: NotificacoesWidget(
                              path: notificacao['path']!,
                              text1: notificacao['text1']!,
                              text2: notificacao['text2']!,
                              time: notificacao['time']!,
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dismissBackground({required Alignment alignment}) {
    return Container(
      alignment: alignment,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F3),
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(
        Icons.delete_outline_rounded,
        color: _danger,
      ),
    );
  }
}

class NotificacoesWidget extends StatelessWidget {
  final String path;
  final String text1;
  final String text2;
  final String time;
  const NotificacoesWidget({
    super.key,
    required this.path,
    required this.text1,
    required this.text2,
    required this.time,
  });

  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F1FF),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.all(10),
            child: Image.asset(path),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        text1,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      time,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  text2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
