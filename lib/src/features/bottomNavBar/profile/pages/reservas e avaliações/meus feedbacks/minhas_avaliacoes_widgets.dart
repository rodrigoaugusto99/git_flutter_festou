import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/services/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/register/avaliacoes/avaliacoes_register_page.dart';
import 'package:festou/src/models/avaliacoes_model.dart';
import 'package:festou/src/models/reservation_model.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/services/avaliacoes_service.dart';
import 'package:festou/src/services/reserva_service.dart';
import 'package:festou/src/services/space_service.dart';

class MinhasAvaliacoesWidget extends StatefulWidget {
  final List<AvaliacoesModel> initialFeedbacks;

  const MinhasAvaliacoesWidget({
    super.key,
    required this.initialFeedbacks,
  });

  @override
  State<MinhasAvaliacoesWidget> createState() => _MinhasAvaliacoesWidgetState();
}

class _MinhasAvaliacoesWidgetState extends State<MinhasAvaliacoesWidget> {
  AvaliacoesModel mapFeedbackDocumentToModel(
      QueryDocumentSnapshot feedbackDocument) {
    List<String> likes = List<String>.from(feedbackDocument['likes'] ?? []);
    List<String> dislikes =
        List<String>.from(feedbackDocument['dislikes'] ?? []);
    return AvaliacoesModel(
      spaceId: feedbackDocument['space_id'] ?? '',
      userId: feedbackDocument['user_id'] ?? '',
      reservationId: feedbackDocument['reservationId'] ?? '',
      deletedAt: feedbackDocument['deletedAt'],
      rating: feedbackDocument['rating'] ?? 0,
      content: feedbackDocument['content'] ?? '',
      userName: feedbackDocument['user_name'] ?? '',
      date: feedbackDocument['date'] ?? '',
      avatar: feedbackDocument['avatar'] ?? '',
      likes: likes,
      dislikes: dislikes,
      id: feedbackDocument['id'] ?? '',
    );
  }

  late List<AvaliacoesModel> feedbacks;

  @override
  void initState() {
    super.initState();
    feedbacks = List.from(widget.initialFeedbacks);
    setMyFeedbacksListener();
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  StreamSubscription? subscription;
  Future<void> setMyFeedbacksListener() async {
    try {
      subscription = FirebaseFirestore.instance
          .collection('feedbacks')
          .where('user_id', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
          .snapshots()
          .skip(1)
          .listen((snapshot) {
        List<AvaliacoesModel> feedbackModels =
            snapshot.docs.map((feedbackDocument) {
          return mapFeedbackDocumentToModel(feedbackDocument);
        }).toList();

        feedbacks = feedbackModels;
        feedbacks.removeWhere((f) => f.deletedAt != null);
        setState(() {});
      });
    } catch (e) {
      log('Erro ao recuperar os meus feeedbacks do firestore: $e');
    }
  }

  // Future<void> refreshFeedbacks() async {
  //   List<AvaliacoesModel> updatedFeedbacks = await AvaliacoesService()
  //       .getMyFeedbacks(FirebaseAuth.instance.currentUser!.uid);

  //   setState(() {
  //     feedbacks = updatedFeedbacks;
  //   });
  // }

  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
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
            tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            childrenPadding: const EdgeInsets.only(bottom: 8),
            collapsedBackgroundColor: Colors.white,
            backgroundColor: Colors.white,
            collapsedIconColor: const Color(0xFFB5A9C5),
            iconColor: _accent,
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F1FF),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.star_rounded,
                size: 22,
                color: _accent,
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
            children: feedbacks.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F1FF),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.star_outline_rounded,
                              color: _accent,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Nenhuma avaliação encontrada',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Suas avaliações de espaços aparecem aqui.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _muted,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ]
                : [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: feedbacks.length,
                      itemBuilder: (BuildContext context, int index) {
                        final feedback = feedbacks[index];
                        return AvaliacoesItem(
                          feedback: feedback,
                          onDelete: () async {
                            // await refreshFeedbacks();
                          },
                        );
                      },
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

class AvaliacoesItem extends StatefulWidget {
  final bool hideThings;
  final AvaliacoesModel feedback;
  final VoidCallback onDelete;

  const AvaliacoesItem({
    super.key,
    required this.feedback,
    this.hideThings = false,
    required this.onDelete,
  });

  @override
  _AvaliacoesItemState createState() => _AvaliacoesItemState();
}

class _AvaliacoesItemState extends State<AvaliacoesItem> {
  bool isLiked = false;
  bool isDisliked = false;
  bool canShowButtons = false;
  ReservationModel? reservation;
  late AvaliacoesService feedbackService;

  Future<void> _loadReservation() async {
    try {
      final reservations = await ReservaService()
          .getReservationsBySpaceId(widget.feedback.spaceId);

      ReservationModel? latestValidReservation;

      for (var reservation in reservations) {
        if (reservation.canceledAt == null && reservation.hasReview == false) {
          latestValidReservation = reservation;
        }
      }

      if (latestValidReservation != null) {
        reservation = latestValidReservation;
      }
    } catch (e) {
      return;
    }

    canShowButtons = await isMyFeedback();
    setState(() {});
  }

  Future<bool> isMyFeedback() async {
    final user = await UserService().getCurrentUserModel();
    return user!.uid == widget.feedback.userId;
  }

  @override
  void initState() {
    super.initState();
    feedbackService = AvaliacoesService();
    myFeedback = widget.feedback;
    init();
  }

  void init() async {
    await _checkUserReaction();
    await _loadReservation();
    await getSpace();
    setState(() {});
  }

  SpaceModel? space;
  AvaliacoesModel? myFeedback;

  Future<void> getSpace() async {
    space = await SpaceService().getSpaceById(widget.feedback.spaceId);
    setState(() {});
  }

  Future<void> _checkUserReaction() async {
    String reaction =
        await feedbackService.checkUserReaction(widget.feedback.id);
    setState(() {
      isLiked = reaction == "isLiked";
      isDisliked = reaction == "isDisliked";
    });

    myFeedback = await feedbackService.checkFeedbackModel(widget.feedback.id);
    if (myFeedback == null) return;
    setState(() {});
  }

  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  Future<void> showDeleteConfirmationDialog(
      BuildContext context, Function onConfirm) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: _danger,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Excluir avaliação',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tem certeza de que deseja excluir esta avaliação? Esta ação não pode ser desfeita.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(14),
                          child: Ink(
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Colors.white,
                              border:
                                  Border.all(color: const Color(0xFFE0D0FF)),
                            ),
                            child: const Center(
                              child: Text(
                                'Cancelar',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: _accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            onConfirm();
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Ink(
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: _danger,
                              boxShadow: [
                                BoxShadow(
                                  color: _danger.withOpacity(0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                'Excluir',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pillButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color background,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return space == null
        ? const SizedBox()
        : Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE8DFF8)),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.feedback.avatar == '')
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F1FF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: _accent,
                          ),
                        )
                      else
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            widget.feedback.avatar,
                            width: 46,
                            height: 46,
                            fit: BoxFit.cover,
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.feedback.userName,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.feedback.date,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: _getColor(
                            double.parse(
                                widget.feedback.rating.toStringAsFixed(1)),
                          ),
                        ),
                        child: Text(
                          double.parse(widget.feedback.rating.toString())
                              .toStringAsFixed(1),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!widget.hideThings) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF7FC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            space!.titulo,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${space!.bairro}, ${space!.cidade}',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: _muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    widget.feedback.content.toString(),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            await feedbackService
                                .toggleLikeFeedback(widget.feedback.id);
                            _checkUserReaction();
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isLiked
                                  ? Icons.thumb_up_rounded
                                  : Icons.thumb_up_outlined,
                              size: 18,
                              color: isLiked ? _accent : _muted,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '(${myFeedback!.likes.length})',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _muted,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            await feedbackService
                                .toggleDislikeFeedback(widget.feedback.id);
                            _checkUserReaction();
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isDisliked
                                  ? Icons.thumb_down_rounded
                                  : Icons.thumb_down_outlined,
                              size: 18,
                              color: isDisliked ? _danger : _muted,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '(${myFeedback!.dislikes.length})',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _muted,
                        ),
                      ),
                      const Spacer(),
                      if (canShowButtons) ...[
                        _pillButton(
                          label: 'Editar',
                          icon: Icons.edit_rounded,
                          color: _accent,
                          background: const Color(0xFFF7F1FF),
                          borderColor: const Color(0xFFE0D0FF),
                          onTap: () async {
                            final updatedFeedback =
                                await showDialog<AvaliacoesModel>(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) {
                                return AvaliacoesPage(
                                  space: space!,
                                  feedback: widget.feedback,
                                );
                              },
                            );
                            if (updatedFeedback != null) {
                              setState(() {
                                myFeedback = updatedFeedback;
                              });
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        _pillButton(
                          label: 'Excluir',
                          icon: Icons.delete_outline_rounded,
                          color: _danger,
                          background: const Color(0xFFFFF0F3),
                          borderColor: const Color(0xFFFFD0D9),
                          onTap: () async {
                            showDeleteConfirmationDialog(context, () async {
                              await AvaliacoesService()
                                  .deleteFeedbackByCondition(
                                widget.feedback.id,
                                FirebaseAuth.instance.currentUser!.uid,
                              );

                              await ReservaService().updateHasReview(
                                  widget.feedback.reservationId, false);

                              widget.onDelete();
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          );
  }

  Color _getColor(double averageRating) {
    if (averageRating >= 4) {
      return const Color(0xff00A355);
    } else if (averageRating >= 2 && averageRating < 4) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  List<Icon> buildStarIcons(int rating) {
    final List<Icon> stars = List.generate(
      5,
      (index) => Icon(
        Icons.star,
        color: index < rating
            ? rating == 1 || rating == 2
                ? Colors.red
                : rating == 3
                    ? Colors.orange
                    : Colors.green
            : Colors.grey[300],
        size: 14.0,
      ),
    );

    return stars;
  }
}
