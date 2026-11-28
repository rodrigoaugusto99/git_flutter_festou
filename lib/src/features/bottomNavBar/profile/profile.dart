import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/features/bottomNavBar/bottom_navbar_locatario_page.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/central/central_de_ajuda.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/logout_dialog.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/my_row.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_action_dialog.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/register_signature.dart';
import 'package:festou/src/features/bottomNavBarLocador/bottom_navbar_locador_page.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/space%20card/widgets/privacy_policy_page.dart';
import 'package:festou/src/features/space%20card/widgets/service_terms_page.dart';
import 'package:festou/src/features/widgets/my_rows_config.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/services/user_service.dart';

class Profile extends ConsumerStatefulWidget {
  const Profile({super.key});

  @override
  ConsumerState<Profile> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<Profile> {
  UserModel? userModel;

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  void fetchUser() async {
    userModel = await UserService().getCurrentUserModel();
    setState(() {});
  }

  Future<bool> hasActiveContract(String clientId) async {
    final now = DateTime.now();
    final querySnapshot = await FirebaseFirestore.instance
        .collection('reservations')
        .where('client_id', isEqualTo: clientId)
        .get();

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final selectedFinalDate = data['selectedFinalDate'].toDate();
      // final selectedFinalDate = data['selectedFinalDate'];
      final checkOutTime = data['checkOutTime'];

      if (selectedFinalDate.isAfter(now) && data['canceledAt'] == null) {
        return true;
      }
    }
    return false;
  }

  void navigateBasedOnContract(BuildContext context) async {
    if (userModel == null) return;

    if (userModel!.locador) {
      final hasSpaces = await hasRegisteredSpaces(userModel!.uid);

      if (hasSpaces) {
        await ProfileActionDialog.showInfo(
          context: context,
          title: 'Espaços cadastrados',
          message:
              'Você possui espaços cadastrados, por isso não é possível alterar o tipo de conta para locatário.',
          lottieAsset: 'lib/assets/animations/warning.json',
        );
      } else {
        final confirmed = await ProfileActionDialog.showConfirm(
          context: context,
          title: 'Deixar de ser locador',
          message:
              'Você não poderá mais disponibilizar espaços a partir da mudança, podendo apenas alugar. Deseja continuar?',
        );
        if (confirmed == true && context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const BottomNavBarLocatarioPage(),
            ),
          );
        }
      }
    } else {
      final hasContract = await hasActiveContract(userModel!.uid);

      if (hasContract) {
        await ProfileActionDialog.showInfo(
          context: context,
          title: 'Contrato de locação ativo',
          message:
              'Você possui um contrato de locação ativo e não pode mudar para locador.',
        );
      } else {
        final confirmed = await ProfileActionDialog.showConfirm(
          context: context,
          title: 'Tornar-se locador',
          message:
              'Você não poderá mais alugar espaços a partir da mudança, podendo apenas disponibilizar. Deseja continuar?',
          confirmKey: Keys.kDialogConfirm,
        );
        if (confirmed != true || !context.mounted) return;

        final response = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const RegisterSignature(),
          ),
        );
        if (response == true && context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const BottomNavBarLocadorPage(),
            ),
          );
        }
      }
    }
  }

  Future<bool> hasRegisteredSpaces(String userId) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('spaces')
        .where('user_id', isEqualTo: userId)
        .where('deletedAt', isNull: true)
        .get();

    return querySnapshot.docs.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFFAF7FC);
    const ink = Color(0xFF1C1426);
    const muted = Color(0xFF8A8096);
    const accent = Color(0xFF7C3AED);

    final userService = UserService();
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: FutureBuilder<UserModel?>(
            future: userService.getCurrentUserModel(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CustomLoadingIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Erro ao carregar os dados.'));
              }
              if (!snapshot.hasData || snapshot.data == null) {
                return const Center(child: Text('Usuário não encontrado.'));
              }

              final userModel = snapshot.data!;

              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .where('uid', isEqualTo: userModel.uid)
                    .limit(1)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CustomLoadingIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(
                        child: Text('Erro ao carregar os dados.'));
                  }
                  if (snapshot.hasData && !snapshot.data!.docs[0].exists) {
                    return const Center(
                        child: Text('Usuário não encontrado.'));
                  }

                  final data =
                      snapshot.data!.docs[0].data() as Map<String, dynamic>;
                  final updatedUserModel = UserModel.fromMap(data);
                  final hasPhoto = updatedUserModel.avatarUrl.isNotEmpty;
                  final initial = updatedUserModel.name.isNotEmpty
                      ? updatedUserModel.name[0].toUpperCase()
                      : '?';

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Perfil',
                          style: TextStyle(
                            fontFamily: 'RedHatDisplay',
                            fontWeight: FontWeight.w900,
                            fontSize: 26,
                            letterSpacing: -0.5,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Gerencie sua conta e preferências',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Card do usuário
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: const Color(0xFFE8DFF8)),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withOpacity(0.06),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: hasPhoto
                                    ? () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => Scaffold(
                                              backgroundColor: Colors.black,
                                              appBar: AppBar(
                                                backgroundColor: Colors.black,
                                                foregroundColor: Colors.white,
                                                title: const Text('Minha foto'),
                                              ),
                                              body: Center(
                                                child: InteractiveViewer(
                                                  child: Image.network(
                                                    updatedUserModel.avatarUrl,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                    : null,
                                child: Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF9747FF),
                                        Color(0xFF6100FF),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF6100FF)
                                            .withOpacity(0.22),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(3),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
                                    padding: const EdgeInsets.all(3),
                                    child: CircleAvatar(
                                      backgroundColor:
                                          const Color(0xFFF3EBFF),
                                      backgroundImage: hasPhoto
                                          ? NetworkImage(
                                              updatedUserModel.avatarUrl)
                                          : null,
                                      child: hasPhoto
                                          ? null
                                          : Text(
                                              initial,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 34,
                                                fontWeight: FontWeight.w700,
                                                color: accent,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                updatedUserModel.name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'RedHatDisplay',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                  letterSpacing: -0.3,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                updatedUserModel.email,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                  color: muted,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7F1FF),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: const Color(0xFFE0D0FF),
                                  ),
                                ),
                                child: Text(
                                  updatedUserModel.locador
                                      ? 'Conta locador'
                                      : 'Conta locatário',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),
                        myText(text: 'Configurações'),
                        const SizedBox(height: 12),
                        MyRowsConfig(userModel: updatedUserModel),
                        const SizedBox(height: 22),
                        myText(text: 'Locação'),
                        const SizedBox(height: 12),
                        MyRow(
                          customKey: Keys.kProfileViewLocador,
                          text: userModel.locador
                              ? 'Quero deixar de ser um locador'
                              : 'Quero disponibilizar um espaço',
                          icon1: Image.asset(
                            'lib/assets/images/icon_disponibilizar.png',
                          ),
                          onTap: () => navigateBasedOnContract(context),
                        ),
                        const SizedBox(height: 22),
                        myText(text: 'Atendimento'),
                        const SizedBox(height: 12),
                        MyRow(
                          text: 'Central de ajuda',
                          icon1: Image.asset(
                            'lib/assets/images/icon_atendimento.png',
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CentralDeAjuda(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        myText(text: 'Jurídico'),
                        const SizedBox(height: 12),
                        MyRow(
                          text: 'Termos de serviço',
                          icon1: Image.asset(
                            'lib/assets/images/icon_termos.png',
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ServiceTermsPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        MyRow(
                          text: 'Política de privacidade',
                          icon1: Image.asset(
                            'lib/assets/images/icon_privacidade.png',
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const PrivacyPolicyPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 22),
                        myText(text: 'Outros'),
                        const SizedBox(height: 12),
                        MyRow(
                          text: 'Sair do Festou',
                          icon1: Image.asset(
                            'lib/assets/images/icon_sair.png',
                          ),
                          onTap: () {
                            LogoutDialog.showExitConfirmationDialog(
                                context, ref);
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

Widget myText({required String text}) {
  return Text(
    text,
    style: const TextStyle(
      fontFamily: 'RedHatDisplay',
      fontSize: 16,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      color: Color(0xFF1C1426),
    ),
  );
}
