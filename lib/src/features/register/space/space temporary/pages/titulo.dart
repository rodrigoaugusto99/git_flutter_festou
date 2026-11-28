import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/descricao.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/textfield.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/helpers/keys.dart';

class Titulo extends ConsumerStatefulWidget {
  const Titulo({super.key});

  @override
  ConsumerState<Titulo> createState() => _TituloState();
}

class _TituloState extends ConsumerState<Titulo> {
  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    final state = vm.getState();
    tituloEC.text = state.titulo;
  }

  final tituloEC = TextEditingController();
  final int maxLength = 100;
  @override
  Widget build(BuildContext context) {
    final spaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);
    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastro de espaço'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RegisterTitle('Agora vamos dar um nome ao seu espaço:'),
            const SizedBox(height: 10),
            const RegisterSubtitle(
              'Títulos curtos funcionam melhor. Mas não se preocupe, você pode fazer alterações depois.',
            ),
            const SizedBox(height: 28),
            myRow(
              validator: spaceRegister.validateBairro(),
              label: 'Nome do espaço',
              controller: tituloEC,
            ),
          ],
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k6ScreenButton,
          label: 'Avançar',
          onTap: () {
            final result = spaceRegister.validateTitulo(
              tituloEC.text,
            );
            if (result) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const Descricao(),
                ),
              );
            } else {
              Messages.showInfo('Defina um nome para o espaço!', context);
            }
          },
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}
