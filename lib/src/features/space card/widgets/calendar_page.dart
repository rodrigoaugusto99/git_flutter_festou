import 'dart:developer' as dev;
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/space%20card/widgets/resumo_reserva_page.dart';
import 'package:festou/src/features/space%20card/widgets/summary_data.dart';
import 'package:festou/src/models/reservation_model.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/services/reserva_service.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class CalendarPage extends StatefulWidget {
  final SpaceModel space;
  final bool isIndisponibilizar;

  const CalendarPage({
    super.key,
    required this.space,
    this.isIndisponibilizar = false,
  });

  @override
  // ignore: library_private_types_in_public_api
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _border = Color(0xFFE8DFF8);
  static const _soft = Color(0xFFF7F1FF);

  DateTime? _selectedDate;
  int? checkInTime;
  int? checkOutTime;
  bool showWarning = false;
  List<ReservationModel> reservasDoEspaco = [];
  bool _showAnimation = true;

  final _scrollController = ScrollController();
  final _checkInKey = GlobalKey();
  final _checkOutKey = GlobalKey();

  @override
  void initState() {
    fetchReservas();
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _showAnimation = false);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollTo(GlobalKey key, {double alignment = 0.12}) async {
    // Espera o layout do bloco recém-exibido (início/fim).
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    final ctx = key.currentContext;
    if (ctx == null) return;

    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      alignment: alignment,
    );
  }

  void fetchReservas() async {
    reservasDoEspaco = await ReservaService()
        .getReservationsBySpaceIdForCalendar(widget.space.spaceId);
    if (mounted) setState(() {});
  }

  Hours? _getDayHours(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
        return widget.space.days.monday;
      case DateTime.tuesday:
        return widget.space.days.tuesday;
      case DateTime.wednesday:
        return widget.space.days.wednesday;
      case DateTime.thursday:
        return widget.space.days.thursday;
      case DateTime.friday:
        return widget.space.days.friday;
      case DateTime.saturday:
        return widget.space.days.saturday;
      case DateTime.sunday:
        return widget.space.days.sunday;
      default:
        return null;
    }
  }

  bool _isDateSelectable(DateTime day) {
    bool allDaysAreNull = widget.space.days.monday == null &&
        widget.space.days.tuesday == null &&
        widget.space.days.wednesday == null &&
        widget.space.days.thursday == null &&
        widget.space.days.friday == null &&
        widget.space.days.saturday == null &&
        widget.space.days.sunday == null;

    if (allDaysAreNull) return false;

    Hours? dayHours = _getDayHours(day);
    return dayHours != null && !day.difference(DateTime.now()).isNegative;
  }

  void onSelectTime(int selectedTime, {required bool isCheckIn}) {
    setState(() {
      if (isCheckIn) {
        checkInTime = selectedTime;
        checkOutTime = null;
        showWarning = false;
      } else {
        if (checkInTime != null) {
          int adjustedCheckInTime = checkInTime!;
          if (selectedTime < adjustedCheckInTime) {
            selectedTime += 24;
          }
          if (widget.isIndisponibilizar) {
            checkOutTime = selectedTime % 24;
            return;
          }
          if (selectedTime >= adjustedCheckInTime + 3) {
            checkOutTime = selectedTime % 24;
            showWarning = false;
          }
        }
      }
    });

    if (isCheckIn) {
      _scrollTo(_checkOutKey, alignment: 0.18);
    }
  }

  String getDateString(DateTime date) {
    return date.toString();
  }

  List<int> _getUnavailableHours(isIndisponibilizar) {
    if (_selectedDate == null) return [];

    final List<int> unavailableHours = [];
    final previousDate = _selectedDate!.subtract(const Duration(days: 1));
    final nextDate = _selectedDate!.add(const Duration(days: 1));

    for (var reservation in reservasDoEspaco) {
      if (reservation.selectedDate.toDate().toString() ==
          getDateString(previousDate)) {
        if (reservation.checkOutTime == 23 &&
            reservation.indisponibilizado == false) {
          unavailableHours.add(0);
        } else if (reservation.checkOutTime < reservation.checkInTime) {
          for (int i = 0; i <= reservation.checkOutTime; i++) {
            unavailableHours.add(i);
          }
        }
      }
    }

    for (var reservation in reservasDoEspaco) {
      if (reservation.selectedDate.toDate().toString() ==
          getDateString(_selectedDate!)) {
        if (reservation.checkOutTime <= reservation.checkInTime) {
          for (int i = reservation.checkInTime; i <= 23; i++) {
            unavailableHours.add(i);
          }
        } else {
          for (int i = reservation.checkInTime;
              i <= reservation.checkOutTime;
              i++) {
            unavailableHours.add(i);
          }
        }

        if (reservation.checkInTime != 0 && !isIndisponibilizar) {
          if (reservation.checkInTime <= 3) {
            for (int hour = 0; hour <= reservation.checkInTime - 1; hour++) {
              unavailableHours.add(hour);
            }
          } else {
            for (int i = 1; i <= 4; i++) {
              int hour = (reservation.checkInTime - i) % 24;
              unavailableHours.add(hour);
            }
          }
        }
      }
    }

    for (var reservation in reservasDoEspaco) {
      if (reservation.selectedDate.toDate().toString() ==
          getDateString(nextDate)) {
        if (reservation.checkInTime <= 4 && !isIndisponibilizar) {
          int value = 4 - (reservation.checkInTime % 24);
          for (int i = 1; i <= value; i++) {
            unavailableHours.add(24 - i);
          }
        }
      }
    }

    return unavailableHours.toSet().toList()..sort();
  }

  Map<String, List<int>> _getUnavailableCheckOutHours(isIndisponibilizar) {
    if (_selectedDate == null) return {'currentDay': [], 'nextDay': []};

    final List<int> unavailableCurrentDayHours = [];
    final List<int> unavailableNextDayHours = [];

    String getDateString(DateTime date) => date.toString();
    final nextDate = _selectedDate!.add(const Duration(days: 1));

    for (var reservation in reservasDoEspaco) {
      if (reservation.selectedDate.toDate().toString() ==
          getDateString(_selectedDate!)) {
        if (reservation.checkOutTime <= reservation.checkInTime) {
          for (int i = reservation.checkInTime; i <= 23; i++) {
            unavailableCurrentDayHours.add(i);
          }
          for (int i = 0; i <= reservation.checkOutTime; i++) {
            unavailableNextDayHours.add(i);
          }
        } else {
          for (int i = reservation.checkInTime;
              i <= reservation.checkOutTime;
              i++) {
            unavailableCurrentDayHours.add(i);
          }
        }

        if (reservation.checkOutTime < 23 &&
            (reservation.indisponibilizado == null ||
                reservation.indisponibilizado == false)) {
          unavailableNextDayHours.add(reservation.checkOutTime + 1 % 24);
        }

        if (reservation.checkInTime != 0 && !isIndisponibilizar) {
          int hour = reservation.checkInTime - 1;
          unavailableCurrentDayHours.add(hour % 24);
        }
      }
    }

    for (var reservation in reservasDoEspaco) {
      if (reservation.selectedDate.toDate().toString() ==
          getDateString(nextDate)) {
        if (reservation.checkInTime == 0 && !isIndisponibilizar) {
          unavailableCurrentDayHours.add(23);
        }
        for (int i = reservation.checkInTime;
            i <= reservation.checkOutTime;
            i++) {
          unavailableNextDayHours.add(i % 24);
        }
      }

      if (reservation.selectedDate.toDate().toString() ==
          getDateString(_selectedDate!)) {
        if (reservation.checkOutTime < reservation.checkInTime) {
          for (int hour = 0; hour <= reservation.checkOutTime; hour++) {
            unavailableNextDayHours.add(hour);
          }
        }
      }
    }

    return {
      'currentDay': unavailableCurrentDayHours.toSet().toList()..sort(),
      'nextDay': unavailableNextDayHours.toSet().toList()..sort(),
    };
  }

  bool get _canProceed =>
      _selectedDate != null && checkInTime != null && checkOutTime != null;

  Future<void> _onPrimaryAction() async {
    if (widget.isIndisponibilizar) {
      if (!_canProceed) {
        Messages.showInfo('Selecione uma data e horários', context);
        return;
      }
      try {
        await ReservaService().indisponibilizar(
          checkInTime: checkInTime!,
          selectedDate: Timestamp.fromDate(_selectedDate!),
          spaceId: widget.space.spaceId,
          checkOutTime: checkOutTime!,
        );
        if (!mounted) return;
        Navigator.pop(context);
        Messages.showInfo('Você indisponibilizou este horário', context);
      } on Exception catch (e) {
        dev.log(e.toString());
      }
      return;
    }

    if (!_canProceed) {
      Messages.showInfo('Selecione uma data e horários', context);
      return;
    }

    int adjustedCheckOutTime = checkOutTime! + 24;
    if ((adjustedCheckOutTime - checkInTime!) < 3) {
      setState(() => showWarning = true);
      return;
    }

    SummaryData summaryData = SummaryData(
      dataAtual: null,
      selectedDate: _selectedDate!,
      selectedFinalDate: null,
      spaceModel: widget.space,
      checkInTime: checkInTime!,
      checkOutTime: checkOutTime!,
      totalHours: null,
      valorTotalDasHoras: null,
      valorDaTaxaConcierge: null,
      valorTotalAPagar: null,
      valorDaMultaPorHoraExtrapolada: null,
      nomeDoCliente: null,
      cpfDoCliente: null,
      nomeDoLocador: null,
      cpfDoLocador: null,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResumoReservaPage(
          summaryData: summaryData,
          cupomModel: null,
          html: null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + bottom + 80),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSpaceChip(),
                        const SizedBox(height: 14),
                        _buildSectionCard(
                          title: 'Selecione uma data',
                          subtitle: 'Dias disponíveis do espaço',
                          child: _buildCalendarPicker(),
                        ),
                        const SizedBox(height: 14),
                        _buildSectionCard(
                          title: widget.isIndisponibilizar
                              ? 'Horário para indisponibilizar'
                              : 'Selecione o horário',
                          subtitle: _selectedDate == null
                              ? 'Escolha uma data para ver os horários'
                              : DateFormat("EEEE, d 'de' MMMM", 'pt_BR')
                                  .format(_selectedDate!),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!widget.isIndisponibilizar) ...[
                                _buildMinHoursBanner(),
                                const SizedBox(height: 14),
                              ],
                              if (_selectedDate == null)
                                _buildPickDateHint()
                              else
                                _buildTimeSelection(),
                            ],
                          ),
                        ),
                        if (checkInTime != null && checkOutTime != null) ...[
                          const SizedBox(height: 14),
                          _buildReminderText(),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomBar(bottom),
          ),
          if (_showAnimation)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Lottie.asset(
                    'lib/assets/animations/confetti_explosion.json',
                    width: 500,
                    height: 500,
                    repeat: false,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(14),
              child: Ink(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _ink,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isIndisponibilizar
                      ? 'Indisponibilizar'
                      : 'Escolher data',
                  style: const TextStyle(
                    fontFamily: 'RedHatDisplay',
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    letterSpacing: -0.4,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.isIndisponibilizar
                      ? 'Bloqueie um horário neste espaço'
                      : 'Defina data e horário da reserva',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpaceChip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _soft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0D0FF)),
            ),
            child: const Icon(
              Icons.home_work_rounded,
              color: _accent,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.space.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.space.bairro}, ${widget.space.cidade}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: _ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 12,
              color: _muted,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildPickDateHint() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0D0FF)),
      ),
      child: const Column(
        children: [
          Icon(Icons.calendar_month_rounded, color: _accent, size: 28),
          SizedBox(height: 8),
          Text(
            'Selecione uma data acima\npara ver os horários disponíveis',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 13,
              height: 1.4,
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinHoursBanner() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: showWarning ? const Color(0xFFFFF1F1) : _soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: showWarning
              ? const Color(0xFFFFC9C9)
              : const Color(0xFFE0D0FF),
        ),
      ),
      child: Row(
        children: [
          Icon(
            showWarning ? Icons.warning_amber_rounded : Icons.schedule_rounded,
            size: 18,
            color: showWarning ? const Color(0xFFE5484D) : _accent,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tempo mínimo de locação: 4h',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: showWarning ? const Color(0xFFE5484D) : _ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(double bottom) {
    final label =
        widget.isIndisponibilizar ? 'Indisponibilizar' : 'Prosseguir';

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: _border)),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _onPrimaryAction,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                colors: _canProceed
                    ? const [Color(0xFF9747FF), Color(0xFF6100FF)]
                    : const [Color(0xFFC9B4F5), Color(0xFFA98BE8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: _accent.withOpacity(_canProceed ? 0.25 : 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (!widget.isIndisponibilizar) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeChipLabel(String text, {required bool danger}) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: danger ? const Color(0xFFE5484D) : _muted,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildTimeSelectionRowCheckIn({
    required int startHour,
    required int endHour,
    required List<int> unavailableHours,
  }) {
    return SizedBox(
      height: 58,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: endHour > startHour
            ? endHour - startHour + 1
            : (24 - startHour + endHour + 1),
        itemBuilder: (context, index) {
          final int hour = (startHour + index) % 24;
          final bool isUnavailable = unavailableHours.contains(hour);

          return Padding(
            padding: EdgeInsets.only(right: index == 0 ? 8 : 8, left: 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height: 14,
                  child: isUnavailable
                      ? _buildTimeChipLabel('Indisponível', danger: true)
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: isUnavailable
                      ? null
                      : () => onSelectTime(hour, isCheckIn: true),
                  child: CalendarWidget(
                    hour: '${hour.toString().padLeft(2, '0')}:00',
                    isSelected: hour == checkInTime,
                    isAvailable: !isUnavailable,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSelectionRowCheckOut({
    required int startHour,
    required int endHour,
    required List<int> unavailableHoursCurrentDay,
    required List<int> unavailableHoursNextDay,
    required bool show24h,
    required String checkoutStringEndHour,
  }) {
    bool reachedLimit = false;

    final itemCount = endHour > startHour
        ? endHour - startHour + 1
        : show24h
            ? (24 - startHour + endHour + 1)
            : endHour - startHour + 1;

    return SizedBox(
      height: 72,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(itemCount, (index) {
            final int hour = (startHour + index) % 24;
            final bool isNextDay = hour < checkInTime!;
            final bool isUnavailable = reachedLimit ||
                (isNextDay
                    ? unavailableHoursNextDay.contains(hour)
                    : unavailableHoursCurrentDay.contains(hour));

            if (isUnavailable) {
              reachedLimit = true;
            }

            bool showNextDayLabel = isNextDay && hour >= 0;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 78,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 14,
                      child: (!isUnavailable && showNextDayLabel)
                          ? _buildTimeChipLabel('Dia seguinte', danger: false)
                          : (isUnavailable
                              ? _buildTimeChipLabel('Indisponível',
                                  danger: true)
                              : const SizedBox.shrink()),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: isUnavailable
                          ? null
                          : () => onSelectTime(hour, isCheckIn: false),
                      child: CalendarWidget(
                        hour: '${hour.toString().padLeft(2, '0')}:59',
                        isSelected: hour == checkOutTime,
                        isAvailable: !isUnavailable,
                      ),
                    ),
                    SizedBox(
                      height: 14,
                      child: (isUnavailable && showNextDayLabel)
                          ? _buildTimeChipLabel('Dia seguinte', danger: false)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTimeSelection() {
    if (_selectedDate == null) return const SizedBox();

    final dayHours = _getDayHours(_selectedDate!);
    if (dayHours == null) return const SizedBox();

    final startHour = int.parse(dayHours.from.split(':')[0]);
    final endHour = int.parse(dayHours.to.split(':')[0]);

    final nextDayHours =
        _getDayHours(_selectedDate!.add(const Duration(days: 1)));

    final unavailableHours = _getUnavailableHours(widget.isIndisponibilizar);
    final unavailableHoursCheckout =
        _getUnavailableCheckOutHours(widget.isIndisponibilizar);

    bool show24h = true;
    int checkinEndHour = endHour;
    int checkoutEndHour = endHour;

    if (checkInTime != null) {
      if (nextDayHours != null && (checkInTime! >= endHour)) {
        checkoutEndHour = int.parse(nextDayHours.to.split(':')[0]) - 1;
      } else {
        checkoutEndHour = (checkInTime! + 23) % 24;
      }

      if (endHour != 23) {
        checkoutEndHour = endHour;
        show24h = false;
      }
    }

    String checkoutStringEndHour = '';

    if (endHour != 23) {
      checkinEndHour = endHour;
      if (checkinEndHour < 0) {
        checkinEndHour = checkinEndHour + 24;
      }
    } else {
      if (nextDayHours == null || nextDayHours.from != '00:00') {
        checkinEndHour = endHour - 3;
        if (checkinEndHour < 0) {
          checkinEndHour = checkinEndHour + 24;
        }
        checkoutEndHour = endHour;
        show24h = false;
      } else {
        checkoutEndHour = checkoutEndHour;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KeyedSubtree(
          key: _checkInKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Início em',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              _buildTimeSelectionRowCheckIn(
                startHour: startHour,
                endHour: checkinEndHour,
                unavailableHours: unavailableHours,
              ),
            ],
          ),
        ),
        if (checkInTime != null) ...[
          const SizedBox(height: 16),
          KeyedSubtree(
            key: _checkOutKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fim em',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                _buildTimeSelectionRowCheckOut(
                  checkoutStringEndHour: checkoutStringEndHour,
                  show24h: show24h,
                  startHour: widget.isIndisponibilizar
                      ? checkInTime! % 24
                      : (checkInTime! + 3) % 24,
                  endHour: checkoutEndHour,
                  unavailableHoursCurrentDay:
                      unavailableHoursCheckout['currentDay']!,
                  unavailableHoursNextDay:
                      unavailableHoursCheckout['nextDay']!,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCalendarPicker() {
    return Container(
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0D0FF)),
      ),
      child: CalendarDatePicker2(
        config: CalendarDatePicker2Config(
          disableModePicker: true,
          daySplashColor: Colors.transparent,
          selectedDayHighlightColor: _accent,
          selectedDayTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
          ),
          todayTextStyle: const TextStyle(
            color: _accent,
            fontWeight: FontWeight.w800,
            fontFamily: 'Inter',
          ),
          weekdayLabels: ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sab'],
          weekdayLabelTextStyle: const TextStyle(
            color: _muted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
            fontFamily: 'Inter',
          ),
          firstDayOfWeek: 1,
          controlsHeight: 48,
          controlsTextStyle: const TextStyle(
            color: _ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFamily: 'Inter',
          ),
          dayTextStyle: const TextStyle(
            color: _ink,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
          disabledDayTextStyle: TextStyle(
            color: _muted.withOpacity(0.45),
            fontFamily: 'Inter',
          ),
          centerAlignModePicker: true,
          useAbbrLabelForMonthModePicker: true,
          firstDate: DateTime(
            DateTime.now().year - 2,
            DateTime.now().month - 1,
            DateTime.now().day - 5,
          ),
          lastDate: DateTime(
            DateTime.now().year + 3,
            DateTime.now().month + 2,
            DateTime.now().day + 10,
          ),
          selectableDayPredicate: _isDateSelectable,
        ),
        value: [_selectedDate],
        onValueChanged: (dates) {
          setState(() {
            _selectedDate = dates.first;
            checkInTime = null;
            checkOutTime = null;
            showWarning = false;
          });
          _scrollTo(_checkInKey, alignment: 0.08);
        },
      ),
    );
  }

  Widget _buildReminderText() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: _accent),
          SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Lembre-se: ',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  color: _ink,
                  fontSize: 12,
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text:
                        'O horário de fim é o momento da entrega do espaço. '
                        'Em caso de atraso serão cobradas horas adicionais e multa. '
                        'Os valores poderão ser consultados no contrato, na página seguinte.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      color: _muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarWidget extends StatelessWidget {
  final String hour;
  final bool isSelected;
  final bool isAvailable;

  const CalendarWidget({
    super.key,
    required this.hour,
    required this.isSelected,
    this.isAvailable = true,
  });

  static const _accent = Color(0xFF7C3AED);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);

  @override
  Widget build(BuildContext context) {
    final bg = !isAvailable
        ? const Color(0xFFF3F0F6)
        : isSelected
            ? null
            : Colors.white;
    final border = !isAvailable
        ? const Color(0xFFE8E4EE)
        : isSelected
            ? Colors.transparent
            : const Color(0xFFE0D0FF);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      alignment: Alignment.center,
      height: 36,
      width: 76,
      decoration: BoxDecoration(
        color: bg,
        gradient: isSelected && isAvailable
            ? const LinearGradient(
                colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
              )
            : null,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
        boxShadow: isSelected && isAvailable
            ? [
                BoxShadow(
                  color: _accent.withOpacity(0.22),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Text(
        hour,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: !isAvailable
              ? _muted.withOpacity(0.55)
              : isSelected
                  ? Colors.white
                  : _ink,
        ),
      ),
    );
  }
}
