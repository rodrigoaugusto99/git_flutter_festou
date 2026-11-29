// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:festou/src/core/ui/constants.dart';

class WeekDaysPanel extends StatelessWidget {
  final ValueChanged<String> onDayPressed;
  final String text;
  List<String> availableDays;
  WeekDaysPanel({
    required this.onDayPressed,
    required this.text,
    required this.availableDays,
    super.key,
  });

  static const _ink = Color(0xFF1C1426);

  @override
  Widget build(BuildContext context) {
    if (availableDays.isEmpty) {
      availableDays = ['Seg, Ter, Qua, Qui, Sex, Sab, Dom'];
    }

    final days = ListConstants.availableDays;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 8.0;
              // 4 por linha: 4 + 3, com a 2ª linha centralizada
              const columns = 4;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                alignment: WrapAlignment.center,
                children: days.map((day) {
                  final isSelected = availableDays.contains(day);
                  return SizedBox(
                    width: itemWidth,
                    height: 44,
                    child: ButtonDay(
                      onDayPressed: onDayPressed,
                      label: day,
                      isSelected: isSelected,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class ButtonDay extends StatefulWidget {
  final String label;
  final ValueChanged<String> onDayPressed;
  bool isSelected;
  ButtonDay({
    super.key,
    required this.label,
    required this.onDayPressed,
    required this.isSelected,
  });

  @override
  State<ButtonDay> createState() => _ButtonDayState();
}

class _ButtonDayState extends State<ButtonDay> {
  static const _ink = Color(0xFF1C1426);
  static const _accent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    final ButtonDay(:onDayPressed, :label) = widget;
    final textColor = widget.isSelected ? Colors.white : _ink;
    final buttonColor = widget.isSelected ? _accent : Colors.white;
    final borderColor =
        widget.isSelected ? _accent : const Color(0xFFE8DFF8);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            onDayPressed(label);
            widget.isSelected = !widget.isSelected;
          });
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: buttonColor,
            border: Border.all(color: borderColor),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
