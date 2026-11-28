import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/reservas%20e%20avalia%C3%A7%C3%B5es/meus%20feedbacks/minhas_avaliacoes_widgets.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_page_header.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/helpers/helpers.dart';
import 'package:festou/src/models/avaliacoes_model.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:festou/src/services/avaliacoes_service.dart';
import 'package:festou/src/services/space_service.dart';
import 'package:festou/src/services/user_service.dart';

class AvaliacoesMeusEspacosPage extends StatefulWidget {
  const AvaliacoesMeusEspacosPage({super.key});

  @override
  State<AvaliacoesMeusEspacosPage> createState() =>
      _AvaliacoesMeusEspacosPageState();
}

class _AvaliacoesMeusEspacosPageState extends State<AvaliacoesMeusEspacosPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  List<AvaliacoesModel>? selectedSpaceFeedbacks;
  List<SpaceModel>? mySpaces;
  UserService userService = UserService();
  SpaceService spaceService = SpaceService();
  UserModel? userModel;
  SpaceModel? selectedSpace;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    isLoading = true;
    userModel = await userService.getCurrentUserModel();
    await fetchSpaces();
    if (mySpaces != null && mySpaces!.isNotEmpty) {
      selectSpace(mySpaces!.first);
    }
    await fetchFeedbacksDoEspaco();
    mountedSetState();
    isLoading = false;
  }

  Future<void> fetchFeedbacksDoEspaco() async {
    if (selectedSpace == null) return;
    isLoading = true;
    selectedSpaceFeedbacks =
        await AvaliacoesService().getFeedbacksOrdered(selectedSpace!.spaceId);
    if (selectedSpaceFeedbacks == null) {
      log('selectedSpaceFeedbacks null');
      return;
    }
    isLoading = false;
    mountedSetState();
  }

  void selectSpace(SpaceModel space) {
    selectedSpace = space;
    fetchFeedbacksDoEspaco();
  }

  Future<void> fetchSpaces() async {
    mySpaces = await spaceService.getMySpaces();
  }

  void mountedSetState() {
    if (mounted) setState(() {});
  }

  int get _visibleFeedbackCount {
    if (selectedSpaceFeedbacks == null) return 0;
    return selectedSpaceFeedbacks!
        .where((f) => f.content != '' && f.deletedAt == null)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            const ProfilePageHeader(
              title: 'Avaliações recebidas',
              subtitle: 'Feedbacks dos seus espaços',
              trailingIcon: Icons.star_rounded,
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CustomLoadingIndicator())
                  : mySpaces == null || mySpaces!.isEmpty
                      ? _emptySpaces()
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Escolha o espaço',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Toque para filtrar as avaliações',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: _muted,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ...mySpaces!.map((space) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _SpaceSelectCard(
                                    space: space,
                                    isSelected:
                                        selectedSpace!.spaceId == space.spaceId,
                                    onTap: () => selectSpace(space),
                                  ),
                                );
                              }),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Text(
                                    'Avaliações',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7F1FF),
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(
                                        color: const Color(0xFFE0D0FF),
                                      ),
                                    ),
                                    child: Text(
                                      '$_visibleFeedbackCount',
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (selectedSpaceFeedbacks != null &&
                                  _visibleFeedbackCount > 0)
                                ListView.builder(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: selectedSpaceFeedbacks!.length,
                                  itemBuilder: (context, index) {
                                    final feedback =
                                        selectedSpaceFeedbacks![index];
                                    if (feedback.content == '' ||
                                        feedback.deletedAt != null) {
                                      return const SizedBox.shrink();
                                    }
                                    return AvaliacoesItem(
                                      hideThings: true,
                                      feedback: feedback,
                                      onDelete: () {
                                        selectedSpaceFeedbacks!.removeAt(index);
                                      },
                                    );
                                  },
                                )
                              else
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.fromLTRB(
                                      18, 28, 18, 28),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: const Color(0xFFE8DFF8),
                                    ),
                                  ),
                                  child: const Column(
                                    children: [
                                      Icon(
                                        Icons.star_outline_rounded,
                                        size: 40,
                                        color: _accent,
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Nenhuma avaliação',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: _ink,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Quando os clientes avaliarem este espaço, elas aparecerão aqui.',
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
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptySpaces() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_work_outlined, size: 48, color: _accent),
            SizedBox(height: 14),
            Text(
              'Você ainda não tem espaços',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Cadastre um espaço para começar a receber avaliações.',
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
}

class _SpaceSelectCard extends StatelessWidget {
  final SpaceModel space;
  final bool isSelected;
  final VoidCallback onTap;

  const _SpaceSelectCard({
    required this.space,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF7C3AED)
                  : const Color(0xFFE8DFF8),
              width: isSelected ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6100FF)
                    .withOpacity(isSelected ? 0.12 : 0.05),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(15),
                  ),
                  child: SizedBox(
                    width: 92,
                    child: space.imagesUrl.isNotEmpty
                        ? Image.network(
                            space.imagesUrl[0],
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: const Color(0xFFF3EBFF),
                            child: const Icon(
                              Icons.image_outlined,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          space.titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1C1426),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${space.bairro}, ${space.cidade}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF8A8096),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color:
                                getColor(double.parse(space.averageRating)),
                          ),
                          child: Text(
                            double.parse(space.averageRating)
                                .toStringAsFixed(1),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFFD9CFF0),
                          width: 2,
                        ),
                        color: isSelected
                            ? const Color(0xFF7C3AED)
                            : Colors.transparent,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
