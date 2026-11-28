import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/tipo_espaco.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NewSpaceRegister extends ConsumerStatefulWidget {
  const NewSpaceRegister({super.key});

  @override
  ConsumerState<NewSpaceRegister> createState() => _NewSpaceRegisterState();
}

class _NewSpaceRegisterState extends ConsumerState<NewSpaceRegister> {
  @override
  void initState() {
    super.initState();
    final vm = ref.read(newSpaceRegisterVmProvider.notifier);
    // ignore: unused_local_variable
    final state = vm.getState();
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final newSpaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FC),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(16),
                      child: Ink(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE8DFF8)),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Color(0xFF1C1426),
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Cadastrar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1C1426),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const Expanded(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'É muito fácil anunciar no Festou!',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: Color(0xFF1C1426),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Em poucos passos seu espaço fica pronto para receber reservas.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF8A8096),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 20),
                    _StepCard(
                      step: '1',
                      title: 'Descreva sua acomodação',
                      description:
                          'Compartilhe informações básicas, como a localização e quantos convidados podem ficar no local.',
                      icon: Icons.home_work_rounded,
                    ),
                    SizedBox(height: 12),
                    _StepCard(
                      step: '2',
                      title: 'Faça com que se destaque',
                      description:
                          'Adicione três fotos ou mais, além de um título e uma boa descrição. Nós ajudaremos você.',
                      icon: Icons.auto_awesome_rounded,
                    ),
                    SizedBox(height: 12),
                    _StepCard(
                      step: '3',
                      title: 'Concluir e publicar',
                      description:
                          'Escolha os serviços, defina um preço inicial e publique seu espaço!',
                      icon: Icons.rocket_launch_rounded,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6100FF).withOpacity(0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: Keys.kFirstScreenButton,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TipoEspaco(),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(14),
                      child: const Center(
                        child: Text(
                          'Começar',
                          style: TextStyle(
                            fontFamily: 'Inter',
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
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String step;
  final String title;
  final String description;
  final IconData icon;

  const _StepCard({
    required this.step,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6100FF).withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF7F1FF), Color(0xFFEFE4FF)],
              ),
              border: Border.all(color: const Color(0xFFE0D0FF)),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: const Color(0xFF7C3AED), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$step. $title',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1426),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF8A8096),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
