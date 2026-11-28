import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/localizacao.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/features/register/space/widgets/type_panel.dart';
import 'package:festou/src/helpers/keys.dart';

class TipoEspaco extends ConsumerStatefulWidget {
  const TipoEspaco({super.key});

  @override
  ConsumerState<TipoEspaco> createState() => _TipoEspacoState();
}

class _TipoEspacoState extends ConsumerState<TipoEspaco> {
  bool _canProceed = false;

  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    final state = vm.getState();
    selectedTypes = state.selectedTypes;

    _canProceed = selectedTypes.isNotEmpty;
  }

  List<String> selectedTypes = [];
  @override
  Widget build(BuildContext context) {
    final newSpaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);

    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastro de espaço'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RegisterTitle(
              'Quais das seguintes opções descreve melhor seu espaço?',
            ),
            TypePanel(
              text: 'Selecione a(s) categoria(s) no qual seu espaço se enquadra',
              onTypePressed: (value) {
                log('onTypePressed: $value');
                newSpaceRegister.addOrRemoveType(value);

                if (!mounted) return;
                setState(() {
                  _canProceed =
                      newSpaceRegister.getState().selectedTypes.isNotEmpty;
                });
              },
              selectedTypes: selectedTypes,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k5creenButton,
          label: 'Avançar',
          enabled: _canProceed,
          onTap: _canProceed
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Localizacao(),
                    ),
                  );
                }
              : null,
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}

class GridItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const GridItem({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: RegisterUi.cardDecoration(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 40.0,
            color: RegisterUi.accent,
          ),
          const SizedBox(height: 8.0),
          Text(
            text,
            style: const TextStyle(
              fontFamily: RegisterUi.font,
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
              color: RegisterUi.ink,
            ),
          ),
        ],
      ),
    );
  }
}
