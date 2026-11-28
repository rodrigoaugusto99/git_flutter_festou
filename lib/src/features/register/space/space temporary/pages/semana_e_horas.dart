import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/revisao.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:festou/src/models/space_model.dart';

class TimeSelector extends StatelessWidget {
  final List<String> times;

  const TimeSelector({super.key, required this.times});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 100,
      ),
      child: Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: RegisterUi.border),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
          ),
          height: 400,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: times.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.pop(context, times[index]);
                },
                child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      times[index],
                      style: const TextStyle(
                        fontFamily: RegisterUi.font,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: RegisterUi.ink,
                      ),
                    )),
              );
            },
          ),
        ),
      ),
    );
  }
}

List<String> generateHourlyTimes() {
  List<String> times = [];
  for (int hour = 0; hour < 24; hour++) {
    String formattedHour = hour.toString().padLeft(2, '0');
    times.add('$formattedHour:00');
  }
  return times;
}

List<String> generateHourly59Times() {
  List<String> times = [];
  for (int hour = 0; hour < 24; hour++) {
    String formattedHour = hour.toString().padLeft(2, '0');
    times.add('$formattedHour:59');
  }
  return times;
}

class TimePickerForDay extends StatefulWidget {
  final String dayOfWeek;
  final Function(String day, String? from, String? to) onSetHours;
  final bool isFilled;
  final bool isFirst;
  final String? from;
  final String? to;

  const TimePickerForDay({
    super.key,
    required this.dayOfWeek,
    required this.onSetHours,
    this.isFilled = false,
    this.isFirst = false,
    this.from,
    this.to,
  });

  @override
  State<TimePickerForDay> createState() => _TimePickerForDayState();
}

class _TimePickerForDayState extends State<TimePickerForDay> {
  String? fromTime;
  String? toTime;

  void _setFromTime(String date) {
    setState(() {
      fromTime = date;
    });
    widget.onSetHours(
      widget.dayOfWeek,
      fromTime ?? '00:00',
      toTime ?? '23:59',
    );
  }

  void _setToTime(String date) {
    setState(() {
      toTime = date;
    });
    widget.onSetHours(
      widget.dayOfWeek,
      fromTime ?? '00:00',
      toTime ?? '23:59',
    );
  }

  Widget _timeField({
    required String value,
    required VoidCallback onTap,
  }) {
    final enabled = widget.isFilled;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 12, right: 6),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : const Color(0xFFF3EEF9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled ? RegisterUi.borderStrong : RegisterUi.border,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                enabled ? value : '--:--',
                style: TextStyle(
                  fontFamily: RegisterUi.font,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: enabled ? RegisterUi.ink : RegisterUi.muted,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: enabled ? RegisterUi.accent : RegisterUi.muted,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String fromtime = fromTime ?? widget.from ?? '00:00';

    String totime = toTime ?? widget.to ?? '23:59';
    return Row(
      children: [
        Expanded(
          child: _timeField(
            value: fromtime,
            onTap: () async {
              final x = await showDialog(
                context: context,
                builder: (context) =>
                    TimeSelector(times: generateHourlyTimes()),
              );
              if (x != null) {
                _setFromTime(x);
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _timeField(
            value: totime,
            onTap: () async {
              final x = await showDialog(
                context: context,
                builder: (context) =>
                    TimeSelector(times: generateHourly59Times()),
              );
              if (x != null) {
                _setToTime(x);
              }
            },
          ),
        ),
      ],
    );
  }
}

class SemanaEHoras extends ConsumerStatefulWidget {
  const SemanaEHoras({super.key});

  @override
  ConsumerState<SemanaEHoras> createState() => _SemanaEHorasState();
}

class _SemanaEHorasState extends ConsumerState<SemanaEHoras> {
  bool _canProceed = false;

  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    final state = vm.getState();
    final days = state.days;
    if (days == null) return;
    if (days.friday != null) {
      hoursMap['friday'] = days.friday!;
      selectedDays.add('Sex');
    }
    if (days.monday != null) {
      hoursMap['monday'] = days.monday!;
      selectedDays.add('Seg');
    }
    if (days.tuesday != null) {
      hoursMap['tuesday'] = days.tuesday!;
      selectedDays.add('Ter');
    }
    if (days.wednesday != null) {
      hoursMap['wednesday'] = days.wednesday!;
      selectedDays.add('Qua');
    }
    if (days.thursday != null) {
      hoursMap['thursday'] = days.thursday!;
      selectedDays.add('Qui');
    }
    if (days.sunday != null) {
      hoursMap['sunday'] = days.sunday!;
      selectedDays.add('Dom');
    }

    if (days.saturday != null) {
      hoursMap['saturday'] = days.saturday!;
      selectedDays.add('Sáb');
    }

    _canProceed = selectedDays.isNotEmpty;
  }

  final Map<String, Hours?> hoursMap = {};

  void _onSetHours(String day, String? from, String? to) {
    log('_onSetHours');
    log(day);

    setState(() {
      hoursMap[day] = Hours(from: from ?? '00:00', to: to ?? '23:59');
      // for (final day in hoursMap.entries) {
      //   log('$day: ${day.value}');
      // }

      _canProceed = selectedDays.isNotEmpty;
    });
  }

  Days _createDaysObject() {
    final days = Days(
      monday: hoursMap['monday'],
      tuesday: hoursMap['tuesday'],
      wednesday: hoursMap['wednesday'],
      thursday: hoursMap['thursday'],
      friday: hoursMap['friday'],
      saturday: hoursMap['saturday'],
      sunday: hoursMap['sunday'],
    );

    return days;
  }

  final List<String> selectedDays = [];

  void handleDayTap(String day) {
    String dayy;
    if (day == 'Dom') {
      dayy = 'sunday';
    } else if (day == 'Seg') {
      dayy = 'monday';
    } else if (day == 'Ter') {
      dayy = 'tuesday';
    } else if (day == 'Qua') {
      dayy = 'wednesday';
    } else if (day == 'Qui') {
      dayy = 'thursday';
    } else if (day == 'Sex') {
      dayy = 'friday';
    } else {
      dayy = 'saturday';
    }
    setState(() {
      if (selectedDays.contains(day)) {
        // Se o dia já está selecionado, remove o dia e os horários associados
        selectedDays.remove(day);
        selectedDays.remove(dayy);
        hoursMap.remove(day);
        hoursMap.remove(dayy);
      } else {
        // Se o dia não está selecionado, adiciona o dia com os horários padrão
        selectedDays.add(day);

        _onSetHours(dayy, "00:00", "23:59"); // Define os horários padrão
      }
    });

    _canProceed = selectedDays.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final spaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);
    final List<String> daysOfWeek = [
      'Seg',
      'Ter',
      'Qua',
      'Qui',
      'Sex',
      'Sáb',
      'Dom'
    ];
    const List<String> dayKeys = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];

    const headerStyle = TextStyle(
      fontFamily: RegisterUi.font,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: RegisterUi.muted,
    );

    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastro de espaço'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RegisterTitle(
              'Chegou o momento de cadastrar o calendário de aluguel:',
            ),
            const SizedBox(height: 10),
            const RegisterSubtitle(
              'Você deve escolher os dias da semana e os horários que disponibilizará o espaço para aluguel. Essas opções poderão ser alteradas posteriormente.',
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: RegisterUi.cardDecoration(),
              child: Column(
                children: [
                  const Row(
                    children: [
                      SizedBox(
                        width: RegisterWeekWidget.width,
                        child: Text('Dia da semana', style: headerStyle),
                      ),
                      SizedBox(width: 12),
                      Expanded(child: Text('Início', style: headerStyle)),
                      SizedBox(width: 10),
                      Expanded(child: Text('Fim', style: headerStyle)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...daysOfWeek.asMap().entries.map((entry) {
                    final day = entry.value;
                    final index = entry.key;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == daysOfWeek.length - 1 ? 0 : 12,
                      ),
                      child: Row(
                        children: [
                          RegisterWeekWidget(
                            customKey: Keys.kSelectDayIndex(index),
                            isSelected: selectedDays.contains(day),
                            text: day,
                            onTapCallback: handleDayTap,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TimePickerForDay(
                              isFirst: index == 0,
                              dayOfWeek: dayKeys[index],
                              onSetHours: _onSetHours,
                              from: hoursMap[dayKeys[index]]?.from,
                              to: hoursMap[dayKeys[index]]?.to,
                              isFilled: selectedDays.contains(day),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k9ScreenButton,
          label: 'Avançar',
          enabled: _canProceed,
          onTap: _canProceed
              ? () {
                  final days = _createDaysObject();

                  final result = spaceRegister.validateDiaEHoras(
                    days: days,
                  );

                  if (result) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Revisao(),
                      ),
                    );
                  } else {
                    Messages.showError('Erro ao cadastrar calendário', context);
                  }
                }
              : null,
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}

class RegisterWeekWidget extends StatelessWidget {
  static const double width = 72;

  final String text;
  final bool isSelected;
  final void Function(String) onTapCallback;
  final Key customKey;

  const RegisterWeekWidget({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTapCallback,
    required this.customKey,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: customKey,
      onTap: () => onTapCallback(text),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        height: 40,
        width: width,
        decoration: BoxDecoration(
          color: isSelected ? RegisterUi.accent : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? RegisterUi.accent : RegisterUi.border,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: RegisterUi.font,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : RegisterUi.muted,
          ),
        ),
      ),
    );
  }
}
