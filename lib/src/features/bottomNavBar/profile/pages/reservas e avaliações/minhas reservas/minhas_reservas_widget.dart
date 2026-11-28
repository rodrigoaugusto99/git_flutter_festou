import 'package:festou/src/features/space%20card/widgets/chat_page.dart';
import 'package:festou/src/features/space%20card/widgets/contrato_assinado_page.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/reservas%20e%20avalia%C3%A7%C3%B5es/minhas%20reservas/cancel_reservation_dialog.dart';
import 'package:festou/src/features/space%20card/widgets/new_space_card.dart';
import 'package:festou/src/models/reservation_model.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/services/reserva_service.dart';
import 'package:festou/src/services/space_service.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class SpaceWithReservation {
  SpaceWithReservation({
    required this.space,
    required this.reserva,
  });
  final SpaceModel space;
  final ReservationModel reserva;
}

class MinhasReservasWidget extends StatefulWidget {
  const MinhasReservasWidget({
    super.key,
  });

  @override
  State<MinhasReservasWidget> createState() => _MinhasReservasWidgetState();
}

class _MinhasReservasWidgetState extends State<MinhasReservasWidget> {
  @override
  void initState() {
    super.initState();
    getMyReservations();
  }

  List<SpaceWithReservation> reservationSpaces = [];

  Future<void> getMyReservations() async {
    final reservas = await ReservaService().getReservationsByClientId();

    final updatedReservationSpaces = <SpaceWithReservation>[];

    for (final reserva in reservas) {
      final space = await SpaceService().getSpaceById(reserva.spaceId);
      if (space == null) continue;

      updatedReservationSpaces
          .add(SpaceWithReservation(space: space, reserva: reserva));
    }

    setState(() {
      reservationSpaces = updatedReservationSpaces;
      reservationSpaces
          .sort((a, b) => b.reserva.createdAt!.compareTo(a.reserva.createdAt!));
    });
  }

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
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
              child: Image.asset(
                'lib/assets/images/icon_calendario_check.png',
                width: 22,
                height: 22,
              ),
            ),
            title: const Text(
              'Minhas reservas',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: _ink,
              ),
            ),
            children: reservationSpaces.isEmpty
                ? [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Center(
                        child: Text(
                          'Nenhuma reserva encontrada',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _muted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ]
                : [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: reservationSpaces.length,
                      itemBuilder: (BuildContext context, int index) {
                        final spaceWithReservation = reservationSpaces[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                              bottom: 70, top: 10, right: 16, left: 16),
                          child: MinhasReservasTile(
                            spaceShowing: spaceWithReservation.space,
                            reservationModel: spaceWithReservation.reserva,
                            showCancelReservationDialog: () {
                              showDialog(
                                context: context,
                                builder: (context) => CancelReservationDialog(
                                  reservation: spaceWithReservation.reserva,
                                  onReservationCancelled: () async {
                                    await getMyReservations();
                                  },
                                ),
                              );
                            },
                          ),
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

class MinhasReservasTile extends StatefulWidget {
  final SpaceModel spaceShowing;
  final ReservationModel reservationModel;
  final Function()? showCancelReservationDialog;
  const MinhasReservasTile({
    super.key,
    required this.spaceShowing,
    required this.reservationModel,
    required this.showCancelReservationDialog,
  });

  @override
  State<MinhasReservasTile> createState() => _MinhasReservasTileState();
}

String formatDateTime(DateTime date, int startHour, int endHour) {
  final formattedDate = DateFormat('dd/MM/yyyy').format(date);
  var formattedStartTime = '$startHour:00';
  if (startHour.toString().length == 1) {
    formattedStartTime = '0$startHour:00';
  }

  var formattedEndTime = '$endHour:59';
  if (endHour.toString().length == 1) {
    formattedEndTime = '0$endHour:59';
  }

  return '$formattedDate - $formattedStartTime às ${formattedEndTime}h';
}

void showCancellationReasonDialog(BuildContext context, String reason) {
  const ink = Color(0xFF1C1426);
  const muted = Color(0xFF8A8096);

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'lib/assets/animations/info.json',
                width: 90,
                height: 90,
                repeat: false,
              ),
              const SizedBox(height: 8),
              const Text(
                'Motivo do cancelamento',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                reason.isNotEmpty
                    ? reason
                    : 'Nenhum motivo foi fornecido para este cancelamento.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(14),
                    child: Ink(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'Fechar',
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
        ),
      );
    },
  );
}

class _MinhasReservasTileState extends State<MinhasReservasTile> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  int currentIndex = 0;
  bool get _isCanceled => widget.reservationModel.canceledAt != null;

  Widget _actionButton({
    required IconData icon,
    required Color iconColor,
    required Color background,
    required Color borderColor,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: enabled ? background : const Color(0xFFF3F1F5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: enabled ? borderColor : const Color(0xFFE8E4EE),
            ),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? iconColor : Colors.grey,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.10),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                CarouselSlider(
                  items: widget.spaceShowing.imagesUrl.map((imageUrl) {
                    final image = Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    );
                    if (!_isCanceled) return image;
                    return ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ]),
                      child: image,
                    );
                  }).toList(),
                  options: CarouselOptions(
                    autoPlay: true,
                    viewportFraction: 1.0,
                    enableInfiniteScroll: true,
                    onPageChanged: (index, reason) {
                      setState(() => currentIndex = index);
                    },
                  ),
                ),
                if (_isCanceled)
                  Positioned.fill(
                    top: 10,
                    bottom: 50,
                    child: Center(
                      child: Image.asset(
                        'lib/assets/images/imagem_cancelado.png',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: -44,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE8DFF8)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  capitalizeFirstLetter(widget.spaceShowing.titulo),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  capitalizeTitle(
                      '${widget.spaceShowing.bairro}, ${widget.spaceShowing.cidade}'),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 8),
                Container(height: 1, color: const Color(0xFFE8DFF8)),
                const SizedBox(height: 8),
                Text(
                  formatDateTime(
                    widget.reservationModel.selectedDate.toDate(),
                    widget.reservationModel.checkInTime,
                    widget.reservationModel.checkOutTime,
                  ),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Row(
            children: [
              if (!_isCanceled) ...[
                _actionButton(
                  icon: Icons.close_rounded,
                  iconColor: Colors.white,
                  background: const Color(0xFFFF4D6D),
                  borderColor: const Color(0xFFFF4D6D),
                  onTap: widget.showCancelReservationDialog,
                ),
                const SizedBox(width: 8),
                _actionButton(
                  icon: Icons.description_outlined,
                  iconColor: _accent,
                  background: Colors.white,
                  borderColor: const Color(0xFFE0D0FF),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ContratoAssinadoPage(
                          html: widget.reservationModel.contratoHtml,
                        ),
                      ),
                    );
                  },
                ),
              ],
              if (_isCanceled)
                _actionButton(
                  icon: Icons.info_outline_rounded,
                  iconColor: _accent,
                  background: Colors.white,
                  borderColor: const Color(0xFFE0D0FF),
                  onTap: () => showCancellationReasonDialog(
                    context,
                    widget.reservationModel.reason ?? '',
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: _actionButton(
            icon: Icons.chat_bubble_rounded,
            iconColor: _accent,
            background: Colors.white,
            borderColor: const Color(0xFFE0D0FF),
            onTap: _isCanceled
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatPage(
                          receiverID: widget.reservationModel.locadorId,
                        ),
                      ),
                    );
                  },
          ),
        ),
      ],
    );
  }
}
