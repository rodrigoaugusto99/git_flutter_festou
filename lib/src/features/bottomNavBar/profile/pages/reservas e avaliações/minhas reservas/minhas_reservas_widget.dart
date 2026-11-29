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
              child: const Icon(
                Icons.event_available_rounded,
                size: 22,
                color: _accent,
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
                              Icons.event_busy_rounded,
                              color: _accent,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Nenhuma reserva encontrada',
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
                            'Quando você reservar um espaço, ele aparece aqui.',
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
                      itemCount: reservationSpaces.length,
                      itemBuilder: (BuildContext context, int index) {
                        final spaceWithReservation = reservationSpaces[index];
                        return Padding(
                          padding: EdgeInsets.fromLTRB(
                            14,
                            index == 0 ? 8 : 0,
                            14,
                            14,
                          ),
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
  static const _danger = Color(0xFFFF4D6D);

  int currentIndex = 0;
  bool get _isCanceled => widget.reservationModel.canceledAt != null;

  Widget _actionButton({
    required IconData icon,
    required Color iconColor,
    required VoidCallback? onTap,
    bool danger = false,
  }) {
    final enabled = onTap != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: !enabled
                ? const Color(0xFFF3F1F5)
                : danger
                    ? _danger
                    : Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: !enabled
                  ? const Color(0xFFE8E4EE)
                  : danger
                      ? _danger
                      : const Color(0xFFE0D0FF),
            ),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 16,
            color: enabled ? iconColor : const Color(0xFFB5A9C5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.spaceShowing.imagesUrl;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6100FF).withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(17),
            ),
            child: Stack(
              children: [
                if (images.isEmpty)
                  AspectRatio(
                    aspectRatio: 2.15,
                    child: Container(
                      color: const Color(0xFFF3EBFF),
                      child: const Center(
                        child: Icon(
                          Icons.image_outlined,
                          color: _accent,
                          size: 28,
                        ),
                      ),
                    ),
                  )
                else
                  CarouselSlider(
                    items: images.map((imageUrl) {
                      Widget image = Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF3EBFF),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: _accent,
                          ),
                        ),
                      );
                      if (_isCanceled) {
                        image = ColorFiltered(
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
                      }
                      return image;
                    }).toList(),
                    options: CarouselOptions(
                      aspectRatio: 2.15,
                      viewportFraction: 1,
                      enableInfiniteScroll: images.length > 1,
                      autoPlay: images.length > 1 && !_isCanceled,
                      onPageChanged: (index, reason) {
                        setState(() => currentIndex = index);
                      },
                    ),
                  ),
                if (_isCanceled)
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Cancelada',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (images.length > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 10,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(images.length, (index) {
                        final active = currentIndex == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: active ? 16 : 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: active
                                ? Colors.white
                                : Colors.white.withOpacity(0.45),
                          ),
                        );
                      }),
                    ),
                  ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Row(
                    children: [
                      if (!_isCanceled) ...[
                        _actionButton(
                          icon: Icons.close_rounded,
                          iconColor: Colors.white,
                          danger: true,
                          onTap: widget.showCancelReservationDialog,
                        ),
                        const SizedBox(width: 6),
                        _actionButton(
                          icon: Icons.description_outlined,
                          iconColor: _accent,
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
                          onTap: () => showCancellationReasonDialog(
                            context,
                            widget.reservationModel.reason ?? '',
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: _actionButton(
                    icon: Icons.chat_bubble_rounded,
                    iconColor: _accent,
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: _muted,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        capitalizeTitle(
                          '${widget.spaceShowing.bairro}, ${widget.spaceShowing.cidade}',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F1FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE0D0FF)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: _accent,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          formatDateTime(
                            widget.reservationModel.selectedDate.toDate(),
                            widget.reservationModel.checkInTime,
                            widget.reservationModel.checkOutTime,
                          ),
                          textAlign: TextAlign.center,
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
