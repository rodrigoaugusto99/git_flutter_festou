import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/adicione_fotos.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';

import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/features/register/space/widgets/services_panel.dart';
import 'package:festou/src/helpers/keys.dart';

class ServicosComodidades extends ConsumerStatefulWidget {
  const ServicosComodidades({super.key});

  @override
  ConsumerState<ServicosComodidades> createState() =>
      _ServicosAcomodacoesState();
}

class _ServicosAcomodacoesState extends ConsumerState<ServicosComodidades> {
  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    final state = vm.getState();
    selected = state.selectedServices;
  }

  List<String> selected = [];
  @override
  Widget build(BuildContext context) {
    final newSpaceRegister = ref.read(newSpaceRegisterVmProvider.notifier);
    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastrar'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RegisterTitle(
              'Informe aos locatários o que seu espaço tem para oferecer:',
            ),
            const SizedBox(height: 12),
            ServicesPanel(
              text:
                  'Você pode editar os serviços mesmo após publicar, adicionando ou removendo comodidades.\n\nSelecione os serviços do espaço:',
              onServicePressed: (value) {
                log('onServicePressed: $value');
                newSpaceRegister.addOrRemoveService(value);
              },
              selectedServices: selected,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k4ScreenButton,
          label: 'Avançar',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdicioneFotos(),
            ),
          ),
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}
