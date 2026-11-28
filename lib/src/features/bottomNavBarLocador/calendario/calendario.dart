import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/reservas%20e%20avalia%C3%A7%C3%B5es/minhas%20reservas/cancel_reservation_dialog.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/space%20card/widgets/notificacoes_page.dart';
import 'package:festou/src/features/space%20card/widgets/chat_page.dart';
import 'package:festou/src/features/space%20card/widgets/contrato_assinado_page.dart';
import 'package:festou/src/helpers/helpers.dart';
import 'package:festou/src/models/reservation_model.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:festou/src/services/reserva_service.dart';
import 'package:festou/src/services/space_service.dart';
import 'package:festou/src/services/user_service.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class Calendario extends StatefulWidget {
  const Calendario({super.key});

  @override
  State<Calendario> createState() => _CalendarioState();
}

class _CalendarioState extends State<Calendario> {
  List<ReservationModel>? minhasReservas;
  List<SpaceModel>? mySpaces;
  List<ReservationModel>? minhasReservasProximas;
  UserService userService = UserService();
  SpaceService spaceService = SpaceService();
  UserModel? userModel;

  List<ReservationModel>? selectedSpaceReservations;

  SpaceModel? selectedSpace;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    isLoading = true;
    await fetchReservas();
    await fetchSpaces();
    if (mySpaces != null && mySpaces!.isNotEmpty) {
      selectSpace(mySpaces!.first);
    }

    mountedSetState();
    isLoading = false;
  }

  void fetchReservasDoEspaco(String spaceId) {
    if (minhasReservas == null) {
      return;
    }
    selectedSpaceReservations = minhasReservas!
        .where((r) => r.spaceId == spaceId)
        .toList()
      ..sort((a, b) => a.selectedDate.compareTo(b.selectedDate));
    minhasReservasProximas =
        getNearbyReservations(selectedSpaceReservations!);
    mountedSetState();
  }

  void selectSpace(SpaceModel space) {
    selectedSpace = space;
    fetchReservasDoEspaco(space.spaceId);
  }

  Future<void> fetchSpaces() async {
    mySpaces = await spaceService.getMySpaces();
  }

  void mountedSetState() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> fetchReservas() async {
    userModel = await userService.getCurrentUserModel();
    if (userModel == null) {
      log('user null');
      return;
    }

    minhasReservas =
        await ReservaService().getReservationsByLocadorId(userModel!.uid);

    if (minhasReservas == null) {
      log('minhasReservas null');
      return;
    }
    for (final reserva in minhasReservas!) {
      final user = await getUserById(reserva.clientId);
      reserva.user = user;
    }
  }

  List<ReservationModel> getNearbyReservations(
      List<ReservationModel> reservations) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime tomorrow = today.add(const Duration(days: 1));
    DateTime dayAfterTomorrow = today.add(const Duration(days: 2));

    return reservations.where((reservation) {
      if (reservation.canceledAt != null) return false;
      DateTime selectedDate = reservation.selectedDate.toDate();
      DateTime selectedDateOnly = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      );

      return selectedDateOnly.isAtSameMomentAs(today) ||
          selectedDateOnly.isAtSameMomentAs(tomorrow) ||
          selectedDateOnly.isAtSameMomentAs(dayAfterTomorrow);
    }).toList();
  }

  Future<UserModel?> getUserById(String id) async {
    final user = await UserService().getCurrentUserModelById(id: id);
    return user;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FC),
      body: isLoading
          ? const Center(child: CustomLoadingIndicator())
          : Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Calendário',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: Color(0xFF1C1426),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Reservas dos seus espaços',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF8A8096),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const NotificacoesPage(locador: true),
                              ),
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: Ink(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFF7F1FF),
                                    Color(0xFFEFE4FF),
                                  ],
                                ),
                                border: Border.all(
                                  color: const Color(0xFFE0D0FF),
                                ),
                              ),
                              child: const Icon(
                                Icons.notifications_rounded,
                                color: Color(0xFF6100FF),
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: mySpaces != null && mySpaces!.isEmpty
                      ? _CalendarioEmptyState(
                          onRegister: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const NewSpaceRegister(),
                              ),
                            );
                          },
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 72),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (mySpaces != null && mySpaces!.isNotEmpty) ...[
                                const Text(
                                  'Escolha o espaço',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1C1426),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Toque para filtrar as reservas',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF8A8096),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ...mySpaces!.map((space) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: SpaceWidget(
                                      isSelected: selectedSpace!.spaceId ==
                                          space.spaceId,
                                      space: space,
                                      onTap: () => selectSpace(space),
                                    ),
                                  );
                                }),
                                const SizedBox(height: 10),
                                const Text(
                                  'Calendário de reservas',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1C1426),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Reservas referentes ao espaço selecionado',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF8A8096),
                                  ),
                                ),
                                if (selectedSpaceReservations != null) ...[
                                  const SizedBox(height: 14),
                                  CalendarioExpansioWidget(
                                    minhasReservas:
                                        selectedSpaceReservations!,
                                    title: 'Reservas desse espaço',
                                  ),
                                ],
                                const SizedBox(height: 12),
                                CalendarioExpansioWidget(
                                  minhasReservas:
                                      minhasReservasProximas ?? const [],
                                  title: 'Próximas reservas',
                                  isNear: true,
                                ),
                              ],
                            ],
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _CalendarioEmptyState extends StatelessWidget {
  final VoidCallback onRegister;

  const _CalendarioEmptyState({required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFFF7F1FF), Color(0xFFEFE4FF)],
              ),
              border: Border.all(color: const Color(0xFFE0D0FF)),
            ),
            child: const Icon(
              Icons.home_work_rounded,
              size: 38,
              color: Color(0xFF7C3AED),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Você ainda não cadastrou nenhum espaço',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C1426),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cadastre um espaço agora e comece a receber reservas.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF8A8096),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onRegister,
                  borderRadius: BorderRadius.circular(14),
                  child: const Center(
                    child: Text(
                      'Cadastrar meu espaço',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
    );
  }
}

class SpaceWidget extends StatelessWidget {
  final SpaceModel space;
  final Function()? onTap;
  final bool isSelected;
  const SpaceWidget({
    super.key,
    required this.space,
    required this.onTap,
    required this.isSelected,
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

class CalendarioExpansioWidget extends StatefulWidget {
  final List<ReservationModel> minhasReservas;
  final String title;
  final bool isNear;

  const CalendarioExpansioWidget({
    required this.minhasReservas,
    required this.title,
    this.isNear = false,
    super.key,
  });

  @override
  State<CalendarioExpansioWidget> createState() =>
      _CalendarioExpansioWidgetState();
}

class _CalendarioExpansioWidgetState extends State<CalendarioExpansioWidget> {
  Future<void> cancelReservation(
      ReservationModel reserva, String reason) async {
    try {
      if (!mounted) return;
      setState(() {
        reserva.canceledAt = Timestamp.now();
        reserva.reason = reason;
      });
      Messages.showSuccess('Reserva cancelada com sucesso!', context);
    } catch (e) {
      Messages.showError('Erro ao cancelar reserva: $e', context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6100FF).withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            collapsedBackgroundColor: Colors.white,
            backgroundColor: Colors.white,
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            iconColor: const Color(0xFF7C3AED),
            collapsedIconColor: const Color(0xFF8A8096),
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xFFF3EBFF),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    widget.isNear
                        ? Icons.schedule_rounded
                        : Icons.calendar_month_rounded,
                    size: 20,
                    color: const Color(0xFF7C3AED),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1C1426),
                    ),
                  ),
                ),
              ],
            ),
            children: widget.minhasReservas.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          widget.isNear
                              ? 'Nenhuma reserva nos próximos 3 dias'
                              : 'Sem reservas para esse espaço',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8A8096),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ]
                : widget.minhasReservas
                    .map(
                      (reserva) => Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _LocadorReservaCard(
                          reserva: reserva,
                          onCancel: () async {
                            final reason = await showDialog<String?>(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => CancelReservationDialog(
                                reservation: reserva,
                              ),
                            );
                            if (reason != null) {
                              await cancelReservation(reserva, reason);
                            }
                          },
                        ),
                      ),
                    )
                    .toList(),
          ),
        ),
      ),
    );
  }
}

class _LocadorReservaCard extends StatelessWidget {
  final ReservationModel reserva;
  final VoidCallback onCancel;

  const _LocadorReservaCard({
    required this.reserva,
    required this.onCancel,
  });

  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  bool get _isCanceled => reserva.canceledAt != null;
  bool get _isFuture => reserva.selectedFinalDate.toDate().isAfter(DateTime.now());
  bool get _canAct => _isFuture && !_isCanceled;

  String get _statusLabel {
    if (_isCanceled) return 'Cancelada';
    if (_isFuture) return 'Confirmada';
    return 'Encerrada';
  }

  Color get _statusFg {
    if (_isCanceled) return const Color(0xFFFF4D6D);
    if (_isFuture) return _accent;
    return _muted;
  }

  Color get _statusBg {
    if (_isCanceled) return const Color(0xFFFFE8EC);
    if (_isFuture) return const Color(0xFFF3EBFF);
    return const Color(0xFFF0ECF5);
  }

  String _formatDate(Timestamp timestamp) {
    return DateFormat("d 'de' MMM yyyy", 'pt_BR').format(timestamp.toDate());
  }

  String _formatHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  void _showCancellationReason(BuildContext context, String reason) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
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
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _ink,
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
                    color: _muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(14),
                        child: const Center(
                          child: Text(
                            'Fechar',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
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

  Widget _iconAction({
    required IconData icon,
    required VoidCallback? onTap,
    Color? color,
  }) {
    final enabled = onTap != null;
    final fg = color ?? _accent;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: enabled ? Colors.white : const Color(0xFFF3F1F5),
            border: Border.all(
              color: enabled ? const Color(0xFFE0D0FF) : const Color(0xFFE8E4EE),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? fg : const Color(0xFFB5A9C5),
          ),
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _accent),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _muted,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = reserva.user;
    final name = user?.name ?? 'Locatário';
    final displayName =
        name.length > 26 ? '${name.substring(0, 26)}...' : name;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _isCanceled || !_isFuture
            ? const Color(0xFFF8F5FB)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6100FF).withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _statusFg,
                  ),
                ),
              ),
              const Spacer(),
              if (_isCanceled)
                _iconAction(
                  icon: Icons.info_outline_rounded,
                  onTap: () => _showCancellationReason(
                    context,
                    reserva.reason ?? '',
                  ),
                ),
              if (_isCanceled) const SizedBox(width: 8),
              _iconAction(
                icon: Icons.chat_bubble_rounded,
                onTap: _canAct
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatPage(
                              receiverID: reserva.clientId,
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFF3EBFF),
                backgroundImage: user != null && user.avatarUrl.isNotEmpty
                    ? NetworkImage(user.avatarUrl)
                    : null,
                child: user == null || user.avatarUrl.isEmpty
                    ? Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          color: _accent,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Locatário',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: const Color(0xFFE8DFF8)),
          const SizedBox(height: 12),
          _infoRow(
            icon: Icons.event_rounded,
            label: 'Data',
            value: _formatDate(reserva.selectedDate),
          ),
          const SizedBox(height: 8),
          _infoRow(
            icon: Icons.schedule_rounded,
            label: 'Horário',
            value:
                '${_formatHour(reserva.checkInTime)} → ${_formatHour(reserva.checkOutTime)}',
          ),
          if (reserva.selectedDate.toDate().day !=
              reserva.selectedFinalDate.toDate().day) ...[
            const SizedBox(height: 8),
            _infoRow(
              icon: Icons.event_available_rounded,
              label: 'Término',
              value: _formatDate(reserva.selectedFinalDate),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ContratoAssinadoPage(
                            summaryData: null,
                            cupomModel: null,
                            html: reserva.contratoHtml,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Ink(
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'Contrato',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_canAct) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onCancel,
                      borderRadius: BorderRadius.circular(12),
                      child: Ink(
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: const Color(0xFFFFE8EC),
                          border: Border.all(
                            color: const Color(0xFFFFB3C0),
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Cancelar',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFF4D6D),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
