import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/reservas%20e%20avalia%C3%A7%C3%B5es/meus%20feedbacks/minhas_avaliacoes_widgets.dart';
import 'package:festou/src/models/avaliacoes_model.dart';
import 'package:festou/src/services/avaliacoes_service.dart';

class MinhasAvaliacoesPage extends StatelessWidget {
  final String userId;
  const MinhasAvaliacoesPage({super.key, required this.userId});

  static const _ink = Color(0xFF1C1426);
  static const _accent = Color(0xFF7C3AED);

  Future<List<AvaliacoesModel>> _getFeedbacks() async {
    final feedbacks = await AvaliacoesService()
        .getMyFeedbacks(FirebaseAuth.instance.currentUser!.uid);

    return feedbacks.where((feedback) => feedback.deletedAt == null).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AvaliacoesModel>>(
      future: _getFeedbacks(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return MinhasAvaliacoesWidget(initialFeedbacks: snapshot.data!);
        }

        return Container(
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                collapsedBackgroundColor: Colors.white,
                collapsedIconColor: const Color(0xFFB5A9C5),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F1FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    'lib/assets/images/icon_avaliacao.png',
                    width: 22,
                    height: 22,
                  ),
                ),
                title: const Text(
                  'Minhas avaliações',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: _ink,
                  ),
                ),
                children: const [],
              ),
            ),
          ),
        );
      },
    );
  }
}
