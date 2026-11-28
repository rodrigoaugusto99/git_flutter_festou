// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:festou/src/core/ui/constants.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/helpers/keys.dart';

class ServicesPanel extends StatelessWidget {
  final ValueChanged<String> onServicePressed;
  final String text;
  final List<String> selectedServices; // Adicione as seleções atuais aqui

  const ServicesPanel({
    required this.onServicePressed,
    required this.text,
    required this.selectedServices, // Passe as seleções atuais como argumento
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              ListConstants.availableServices.length,
              (index) {
                final service = ListConstants.availableServices[index];
                final isSelected = selectedServices.contains(service);

                return ButtonType(
                  onServicePressed: onServicePressed,
                  label: service,
                  isSelected: isSelected,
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
  final String label;
  final ValueChanged<String> onServicePressed;
  bool isSelected; // Adicione a propriedade isSelected

  ButtonType({
    super.key,
    required this.label,
    required this.onServicePressed,
    required this.isSelected, // Passe isSelected como argumento
  });

  @override
  State<ButtonType> createState() => _ButtonTypeState();
}

class _ButtonTypeState extends State<ButtonType> {
  //1 - variavel de estado

  @override
  Widget build(BuildContext context) {
    final ButtonType(:onServicePressed, :label) = widget;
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
        //se for pra desabilitar, botao inclicavel.(onTap null)
        onTap: () {
          //no onTap do botao que inverte o estado dele
          setState(() {
            onServicePressed(label);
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
