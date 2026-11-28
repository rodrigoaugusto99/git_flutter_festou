import 'package:animate_do/animate_do.dart';
import 'package:festou/src/features/bottomNavBarLocador/bottom_navbar_locador_page.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/features/show%20spaces/my%20space%20mvvm/my_spaces_vm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/space_register_state.dart';
import 'package:festou/src/helpers/helpers.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:festou/src/models/space_model.dart';

class Revisao extends ConsumerStatefulWidget {
  const Revisao({super.key});

  @override
  ConsumerState<Revisao> createState() => _RevisaoState();
}

class _RevisaoState extends ConsumerState<Revisao> {
  bool isRegistering = false;

  @override
  Widget build(BuildContext context) {
    final newSpaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);

    ref.listen(newSpaceRegisterVmProvider, (_, state) {
      switch (state) {
        case SpaceRegisterState(status: SpaceRegisterStateStatus.initial):
          break;

        case SpaceRegisterState(status: SpaceRegisterStateStatus.success):
          Messages.showSuccess('Espaço cadastrado com sucesso!', context);

        case SpaceRegisterState(
            status: SpaceRegisterStateStatus.error,
            :final errorMessage?
          ):
          Messages.showError(errorMessage, context);
      }
    });

    final spaceRegisterState = ref.watch(newSpaceRegisterVmProvider);
    final dayHoursMap = {
      'Seg': spaceRegisterState.days!.monday,
      'Ter': spaceRegisterState.days!.tuesday,
      'Qua': spaceRegisterState.days!.wednesday,
      'Qui': spaceRegisterState.days!.thursday,
      'Sex': spaceRegisterState.days!.friday,
      'Sáb': spaceRegisterState.days!.saturday,
      'Dom': spaceRegisterState.days!.sunday,
    };

    void showSuccessDialog(BuildContext context) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return ZoomIn(
            duration: const Duration(milliseconds: 500),
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: RegisterUi.border),
              ),
              backgroundColor: Colors.white,
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BounceInDown(
                    duration: const Duration(milliseconds: 600),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF4CAF50),
                      size: 80,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Cadastrado!',
                    style: TextStyle(
                      fontFamily: RegisterUi.font,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: RegisterUi.ink,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              content: const Text(
                'Seu espaço foi cadastrado com sucesso!',
                style: TextStyle(
                  fontFamily: RegisterUi.font,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: RegisterUi.muted,
                ),
                textAlign: TextAlign.center,
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                FadeInUp(
                  duration: const Duration(milliseconds: 300),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: RegisterUi.primaryGradient,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(14),
                          child: const Center(
                            child: Text(
                              'OK',
                              style: TextStyle(
                                fontFamily: RegisterUi.font,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    Widget section(String title, Widget child) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: RegisterUi.font,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: RegisterUi.accent,
              ),
            ),
            const SizedBox(height: 6),
            child,
          ],
        ),
      );
    }

    const valueStyle = TextStyle(
      fontFamily: RegisterUi.font,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: RegisterUi.ink,
      height: 1.4,
    );

    return Stack(
      children: [
        Scaffold(
          backgroundColor: RegisterUi.bg,
          appBar: registerAppBar('Cadastro de espaço'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RegisterTitle('Resumo do cadastro'),
                const SizedBox(height: 8),
                const RegisterSubtitle(
                  'Confira os dados antes de publicar seu espaço.',
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: RegisterUi.cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      section(
                        'Categorias',
                        Text(
                          spaceRegisterState.selectedTypes.join(', '),
                          style: valueStyle,
                        ),
                      ),
                      section(
                        'Endereço',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Bairro: ${spaceRegisterState.bairro}',
                                style: valueStyle),
                            Text('CEP: ${spaceRegisterState.cep}',
                                style: valueStyle),
                            Text('Cidade: ${spaceRegisterState.cidade}',
                                style: valueStyle),
                            Text('Logradouro: ${spaceRegisterState.logradouro}',
                                style: valueStyle),
                            Text('Número: ${spaceRegisterState.numero}',
                                style: valueStyle),
                            Text('Estado: ${spaceRegisterState.estado}',
                                style: valueStyle),
                          ],
                        ),
                      ),
                      section(
                        'Serviços',
                        Text(
                          spaceRegisterState.selectedServices.join(', '),
                          style: valueStyle,
                        ),
                      ),
                      section(
                        'Fotos',
                        Text(
                          '${spaceRegisterState.imageFiles.length} fotos',
                          style: valueStyle,
                        ),
                      ),
                      section(
                        'Vídeos',
                        Text(
                          '${spaceRegisterState.videoFiles.length} vídeos',
                          style: valueStyle,
                        ),
                      ),
                      section(
                        'Nome do espaço',
                        Text(spaceRegisterState.titulo, style: valueStyle),
                      ),
                      section(
                        'Descrição',
                        Text(spaceRegisterState.descricao, style: valueStyle),
                      ),
                      section(
                        'Preço',
                        Text(
                          'R\$ ${trocarPontoPorVirgula(spaceRegisterState.preco)}',
                          style: valueStyle,
                        ),
                      ),
                      section(
                        'Calendário',
                        Column(
                          children: dayHoursMap.entries.map((entry) {
                            final dayName = entry.key;
                            final Hours? hours = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 40,
                                    child: Text(
                                      dayName,
                                      style: valueStyle.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      hours != null
                                          ? '${hours.from}h às ${hours.to}h'
                                          : 'Fechado',
                                      style: valueStyle.copyWith(
                                        color: hours != null
                                            ? RegisterUi.ink
                                            : RegisterUi.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          bottomNavigationBar: RegisterBottomBar(
            primary: RegisterPrimaryButton(
              key: Keys.k10ScreenButton,
              label: 'Concluir',
              onTap: () async {
                try {
                  isRegistering = true;
                  setState(() {});
                  await newSpaceRegister.register();
                  isRegistering = false;
                  setState(() {});

                  ref.invalidate(mySpacesVmProvider);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BottomNavBarLocadorPage(),
                    ),
                  );
                  showSuccessDialog(context);
                } on Exception {
                  return;
                }
              },
            ),
            onBack: () => Navigator.pop(context),
          ),
        ),
        if (isRegistering)
          Container(
            color: Colors.black.withOpacity(0.45),
            child: const Center(child: CustomLoadingIndicator()),
          ),
      ],
    );
  }
}
