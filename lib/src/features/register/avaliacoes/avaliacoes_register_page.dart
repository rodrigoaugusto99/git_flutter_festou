import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/avaliacoes/avaliacoes_register_vm.dart';
import 'package:festou/src/models/avaliacoes_model.dart';
import 'package:festou/src/models/reservation_model.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/services/reserva_service.dart';

class AvaliacoesPage extends ConsumerStatefulWidget {
  final SpaceModel space;
  final AvaliacoesModel? feedback;
  final ReservationModel? reservation;
  const AvaliacoesPage(
      {super.key, required this.space, this.feedback, this.reservation});

  @override
  ConsumerState<AvaliacoesPage> createState() => _RatingViewState();
}

class _RatingViewState extends ConsumerState<AvaliacoesPage> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  var starRatingIndex = 0;
  TextEditingController contentController = TextEditingController();

  bool get _canConfirm => starRatingIndex > 0;
  bool get _isEditing => widget.feedback != null;

  @override
  void initState() {
    super.initState();
    _initializeFeedback();
  }

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  void _initializeFeedback() {
    if (widget.feedback != null) {
      setState(() {
        starRatingIndex = widget.feedback!.rating;
        contentController.text = widget.feedback!.content;
      });
    }
  }

  Future<String?> getReservationDocumentId(
      String spaceId, String userId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('reservations')
          .where('space_id', isEqualTo: spaceId)
          .where('canceledAt', isEqualTo: null)
          .where('client_id', isEqualTo: userId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.id;
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("Erro ao buscar reserva: $e");
      return null;
    }
  }

  Future<ReservationModel?> getReservation(
      String spaceId, String userId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('reservations')
          .where('space_id', isEqualTo: spaceId)
          .where('canceledAt', isEqualTo: null)
          .where('client_id', isEqualTo: userId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        ReservationModel reservation = ReservationModel.fromFirestore(
          querySnapshot.docs.first,
        );
        return reservation;
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("Erro ao buscar reserva: $e");
      return null;
    }
  }

  Future<void> _confirm() async {
    if (!_canConfirm) return;

    final feedbackRegisterVm = ref.read(feedbackRegisterVmProvider.notifier);
    AvaliacoesModel updatedFeedback;

    if (widget.feedback == null) {
      await feedbackRegisterVm.register(
        spaceId: widget.space.spaceId,
        reservationId: widget.reservation!.id!,
        rating: starRatingIndex,
        content: contentController.text,
      );

      await ReservaService().updateHasReview(widget.reservation!.id!, true);

      updatedFeedback = AvaliacoesModel(
        id: '',
        spaceId: widget.space.spaceId,
        userId: '',
        reservationId: widget.reservation!.id!,
        rating: starRatingIndex,
        content: contentController.text,
        userName: '',
        date: '',
        avatar: '',
        likes: [],
        dislikes: [],
        deletedAt: null,
      );
    } else {
      await feedbackRegisterVm.updateFeedback(
        feedbackId: widget.feedback!.id,
        spaceId: widget.space.spaceId,
        reservationId: widget.feedback!.reservationId,
        rating: starRatingIndex,
        content: contentController.text,
      );

      updatedFeedback = widget.feedback!.copyWith(
        rating: starRatingIndex,
        content: contentController.text,
      );
    }

    if (!mounted) return;
    Navigator.pop(context, updatedFeedback);
  }

  @override
  Widget build(BuildContext context) {
    final errorMessager =
        ref.watch(feedbackRegisterVmProvider.notifier).errorMessage;

    Future.delayed(Duration.zero, () {
      if (errorMessager.toString() != '') {
        Messages.showError(errorMessager, context);
      }
    });

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Editar comentário' : 'Avaliar espaço',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(12),
                    child: Ink(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFFAF7FC),
                        border: Border.all(color: const Color(0xFFE8DFF8)),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: _ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _isEditing
                    ? 'Atualize sua nota e comentário sobre este espaço.'
                    : 'Como foi sua experiência? Conte pra gente.',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _muted,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Sua nota',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final selected = index < starRatingIndex;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setState(() => starRatingIndex = index + 1);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          selected
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 34,
                          color: selected
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFFD9CFF0),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Comentário',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7FC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8DFF8)),
              ),
              child: TextField(
                controller: contentController,
                maxLines: 5,
                minLines: 4,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _ink,
                  height: 1.4,
                ),
                decoration: const InputDecoration(
                  hintText: 'Escreva sua avaliação aqui...',
                  hintStyle: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _muted,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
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
                          border: Border.all(color: const Color(0xFFE0D0FF)),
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
                      onTap: _canConfirm ? _confirm : null,
                      borderRadius: BorderRadius.circular(14),
                      child: Ink(
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: _canConfirm
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF9747FF),
                                    Color(0xFF6100FF),
                                  ],
                                )
                              : null,
                          color: _canConfirm ? null : const Color(0xFFE8E4EE),
                          boxShadow: _canConfirm
                              ? [
                                  BoxShadow(
                                    color: _accent.withOpacity(0.25),
                                    blurRadius: 12,
                                    offset: const Offset(0, 5),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            _isEditing ? 'Salvar' : 'Confirmar',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: _canConfirm
                                  ? Colors.white
                                  : const Color(0xFFB5A9C5),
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
  }
}
