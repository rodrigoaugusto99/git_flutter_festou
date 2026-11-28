import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/semana_e_horas.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/textfield.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/helpers/helpers.dart';
import 'package:festou/src/helpers/keys.dart';

class Preco extends ConsumerStatefulWidget {
  const Preco({super.key});

  @override
  ConsumerState<Preco> createState() => _PrecoState();
}

class _PrecoState extends ConsumerState<Preco> {
  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    final state = vm.getState();
    precoEC.text = 'R\$ ${state.preco.replaceAll('.', ',')}';
  }

  int extrairNumerosComoInteiro(String texto) {
    // Remove todos os caracteres não numéricos da string
    String apenasNumeros = texto.replaceAll(RegExp(r'[^0-9]'), '');

    // Converte a string resultante em um inteiro
    return int.tryParse(apenasNumeros) ?? 0;
  }

  final precoEC = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final spaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);
    //final state = spaceRegister.getState();

    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastro de espaço'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RegisterTitle('Agora, determine seu preço por hora:'),
            const SizedBox(height: 10),
            const RegisterSubtitle(
              'Você poderá alterá-lo quando quiser, porém sendo mantido o valor que estava em vigor no momento dos contratos que já foram firmados.',
            ),
            const SizedBox(height: 28),
            myRow(
              inputFormatters: [
                CurrencyTextInputFormatter.currency(
                  locale: 'pt-BR',
                  symbol: 'R\$',
                )
              ],
              onlyNumber: true,
              // prefix: 'R\$ ',
              validator: spaceRegister.validateBairro(),
              label: 'Preço do espaço',
              controller: precoEC,
            ),
          ],
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k8creenButton,
          label: 'Avançar',
          onTap: () {
            final formattedPrice = transformarParaFormatoDecimal2(precoEC.text);
            final result = spaceRegister.validatePreco(
              formattedPrice,
            );
            if (result) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SemanaEHoras(),
                ),
              );
            } else {
              Messages.showInfo('Defina o preço por hora!', context);
            }
          },
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}
