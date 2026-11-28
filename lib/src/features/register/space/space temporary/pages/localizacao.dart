import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/servicos_comodidades.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/textfield.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:search_cep/search_cep.dart';

class Localizacao extends ConsumerStatefulWidget {
  const Localizacao({super.key});

  @override
  ConsumerState<Localizacao> createState() => _LocalizacaoState();
}

class _LocalizacaoState extends ConsumerState<Localizacao> {
  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    final state = vm.getState();
    logradouroEC.text = state.logradouro;
    bairroEC.text = state.bairro;
    cidadeEC.text = state.cidade;
    cepEC.text = state.cep;
    numeroEC.text = state.numero;
    estadoEC.text = state.estado;
  }

  final formKey = GlobalKey<FormState>();

  final cepEC = TextEditingController();
  final logradouroEC = TextEditingController();
  final numeroEC = TextEditingController();
  final bairroEC = TextEditingController();
  final cidadeEC = TextEditingController();
  final estadoEC = TextEditingController();

  bool isCepAutoCompleted = false;

  @override
  void dispose() {
    super.dispose();

    cepEC.dispose();
    logradouroEC.dispose();
    bairroEC.dispose();
    numeroEC.dispose();
    cidadeEC.dispose();
    estadoEC.dispose();
  }

  String? uf;

  final maskFormatter = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {"#": RegExp(r'[0-9]')},
  );

  void onChangedCep(String cep) async {
    String cleanedCep = maskFormatter.getUnmaskedText();

    if (cleanedCep.isEmpty) {
      setState(() {
        isCepAutoCompleted = false;
      });
    } else if (cleanedCep.length == 8) {
      final viaCepSearchCep = ViaCepSearchCep();
      final infoCepJSON =
          await viaCepSearchCep.searchInfoByCep(cep: cleanedCep);
      infoCepJSON.fold(
        (error) {
          log('Erro ao buscar informações do CEP: $error');
        },
        (infoCepJSON) {
          setState(() {
            logradouroEC.text = infoCepJSON.logradouro ?? '';
            bairroEC.text = infoCepJSON.bairro ?? '';
            cidadeEC.text = infoCepJSON.localidade ?? '';
            uf = infoCepJSON.uf ?? '';
            estadoEC.text = infoCepJSON.uf ?? '';
            isCepAutoCompleted = true;
          });
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);

    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastrar'),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RegisterTitle('Onde fica seu espaço?'),
                const SizedBox(height: 10),
                const RegisterSubtitle(
                  'Seu endereço só é confirmado com o locatário depois que a reserva é confirmada.',
                ),
                const SizedBox(height: 22),
                myRow(
                  validator: spaceRegister.validateCEP(),
                  label: 'CEP',
                  controller: cepEC,
                  onlyNumber: true,
                  inputFormatters: [maskFormatter],
                  onChanged: (value) {
                    onChangedCep(maskFormatter.getUnmaskedText());
                  },
                ),
                const SizedBox(height: 14),
                myRow(
                  validator: spaceRegister.validateLogradouro(),
                  label: 'Logradouro',
                  controller: logradouroEC,
                  onChanged: onChangedCep,
                  //enable: isEditing,
                ),
                const SizedBox(height: 14),
                myRow(
                  validator: spaceRegister.validateNumero(),
                  label: 'Número',
                  controller: numeroEC,
                ),
                const SizedBox(height: 14),
                myRow(
                  validator: spaceRegister.validateBairro(),
                  label: 'Bairro',
                  controller: bairroEC,
                ),
                const SizedBox(height: 14),
                myRow(
                  validator: spaceRegister.validateCidade(),
                  label: 'Cidade',
                  controller: cidadeEC,
                  enabled: !isCepAutoCompleted,
                ),
                const SizedBox(height: 14),
                myRow(
                  validator: spaceRegister.validateEstado(),
                  label: 'Estado',
                  controller: estadoEC,
                  enabled: !isCepAutoCompleted,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k3creenButton,
          label: 'Avançar',
          onTap: () async {
            final stringResponse = await spaceRegister.validateForm(
              context,
              formKey,
              cepEC,
              logradouroEC,
              numeroEC,
              bairroEC,
              cidadeEC,
              estadoEC,
            );
            if (stringResponse != null) {
              Messages.showError(stringResponse, context);
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ServicosComodidades(),
                ),
              );
            }
          },
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}
