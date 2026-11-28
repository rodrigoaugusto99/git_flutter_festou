import 'package:flutter/material.dart';
import 'package:festou/src/core/ui/constants.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/helpers/keys.dart';

class TypePanel extends StatelessWidget {
  final ValueChanged<String> onTypePressed;
  final String text;
  final List<String> selectedTypes;
  const TypePanel({
    required this.onTypePressed,
    required this.text,
    required this.selectedTypes,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 16,
          ),
          Text(
            text,
            style: RegisterUi.bodyStyle,
          ),
          const SizedBox(
            height: 14,
          ),
          Wrap(
            spacing: 2,
            runSpacing: 2,
            alignment: WrapAlignment.start,
            children: List.generate(
              ListConstants.availableTypes.length,
              (index) {
                final type = ListConstants.availableTypes[index];
                final isSelected = selectedTypes.contains(
                    type); // Verifique se o serviço está selecionado

                return ButtonType(
                  onTypePressed: onTypePressed,
                  label: type,
                  isSelected:
                      isSelected, // Passe o valor isSelected para o botão
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class ButtonType extends StatefulWidget {
  final ValueChanged<String> onTypePressed;
  final String label;
  bool isSelected;
  ButtonType({
    super.key,
    required this.label,
    required this.onTypePressed,
    required this.isSelected,
  });

  @override
  State<ButtonType> createState() => _ButtonTypeState();
}

class _ButtonTypeState extends State<ButtonType> {
  @override
  Widget build(BuildContext context) {
    final ButtonType(:onTypePressed, :label) = widget;
    //1 - variaveis esteticas que mudam com o clique
    final textColor = widget.isSelected ? Colors.white : RegisterUi.ink;
    final buttonColor = widget.isSelected ? RegisterUi.accent : Colors.white;
    final borderColor =
        widget.isSelected ? RegisterUi.accent : RegisterUi.border;

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: InkWell(
        key: Keys.kChipWidget,
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            onTypePressed(label);
            widget.isSelected = !widget.isSelected;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            //1- variavel estetica
            color: buttonColor,
            border: Border.all(color: borderColor),
          ),
          child: Text(
            label,
            style: TextStyle(
              //1- variavel estetica
              fontFamily: RegisterUi.font,
              color: textColor,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
