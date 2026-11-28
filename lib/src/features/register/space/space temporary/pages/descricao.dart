import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/preco.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/textfield.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/helpers/keys.dart';

class Descricao extends ConsumerStatefulWidget {
  const Descricao({super.key});

  @override
  ConsumerState<Descricao> createState() => _DescricaoState();
}

class _DescricaoState extends ConsumerState<Descricao> {
  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    final state = vm.getState();
    descricaoEC.text = state.descricao;
  }

  final descricaoEC = TextEditingController();
  final int maxLength = 2000;
  @override
  Widget build(BuildContext context) {
    final spaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);
    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastrar'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RegisterTitle('Crie sua descrição:'),
            const SizedBox(height: 10),
            const RegisterSubtitle(
              'Explique o que seu espaço tem de especial e encante os clientes',
            ),
            const SizedBox(height: 28),
            myRow(
              validator: spaceRegister.validateBairro(),
              label: 'Descrição do espaço',
              controller: descricaoEC,
              maxLines: 10,
              alwaysOnTop: true,
              onChanged: (text) {
                setState(() {
                  if (text.length > maxLength) {
                    // Limita o texto ao número máximo de caracteres
                    descricaoEC.text = text.substring(0, maxLength);
                  }
                });
              },
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Caracteres restantes: ${maxLength - descricaoEC.text.length}',
                style: const TextStyle(
                  fontFamily: RegisterUi.font,
                  color: RegisterUi.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k7ScreenButton,
          label: 'Avançar',
          onTap: () {
            final result = spaceRegister.validateDescricao(
              descricaoEC.text,
            );
            if (result) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const Preco(),
                ),
              );
            } else {
              Messages.showInfo('Descreva seu espaço!', context);
            }
          },
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}
