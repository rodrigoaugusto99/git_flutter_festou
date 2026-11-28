import 'package:carousel_slider/carousel_slider.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register.dart';
import 'package:festou/src/features/space%20card/widgets/my_sliver_list_to_card_info.dart';
import 'package:festou/src/features/show%20spaces/my%20space%20mvvm/my_spaces_state.dart';
import 'package:festou/src/features/show%20spaces/my%20space%20mvvm/my_spaces_vm.dart';
import 'package:festou/src/features/space%20card/widgets/notificacoes_page.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:festou/src/services/user_service.dart';

class MySpacesPage extends ConsumerStatefulWidget {
  const MySpacesPage({super.key});

  @override
  ConsumerState<MySpacesPage> createState() => _MySpacesPageState();
}

class _MySpacesPageState extends ConsumerState<MySpacesPage> {
  static const _bg = Color(0xFFFAF7FC);

  UserService userService = UserService();
  UserModel? userModel;
  int currentSlide = 0;

  @override
  void initState() {
    getUserModel();
    super.initState();
  }

  Future<void> getUserModel() async {
    userModel = await userService.getCurrentUserModel();
    if (mounted) setState(() {});
  }

  void _openRegister() {
    ref.read(newSpaceRegisterVmProvider.notifier).reset();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NewSpaceRegister(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mySpaces = ref.watch(mySpacesVmProvider);
    final errorMessager = ref.watch(mySpacesVmProvider.notifier).errorMessage;

    Future.delayed(Duration.zero, () {
      if (errorMessager.toString() != '') {
        Messages.showError(errorMessager, context);
      }
    });

    const images = [
      'lib/assets/images/banner_dica.png',
      'lib/assets/images/banner_destaque.png',
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: _bg,
      body: mySpaces.when(
        data: (MySpacesState data) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              SliverToBoxAdapter(
                child: _LocadorHomeAppBar(userModel: userModel),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    CarouselSlider(
                      items: images.map((imagePath) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.asset(
                              imagePath,
                              fit: BoxFit.contain,
                              width: double.infinity,
                            ),
                          ),
                        );
                      }).toList(),
                      options: CarouselOptions(
                        autoPlay: true,
                        aspectRatio: 16 / 9,
                        viewportFraction: 1,
                        enableInfiniteScroll: true,
                        onPageChanged: (index, reason) {
                          setState(() => currentSlide = index);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(images.length, (index) {
                        final active = currentSlide == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: active ? 18 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: active
                                ? const Color(0xFF7C3AED)
                                : const Color(0xFFD9CFF0),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SliverToBoxAdapter(
                child: _SectionHeader(
                  title: 'Cadastrar',
                  subtitle: 'Anuncie seu espaço e comece a receber reservas',
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: Keys.kLocadorViewRegisterSpace,
                      onTap: _openRegister,
                      borderRadius: BorderRadius.circular(18),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE8DFF8)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6100FF).withOpacity(0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'lib/assets/images/banner_cadastre.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: _SectionHeader(
                  title: 'Meus espaços',
                  subtitle: 'Gerencie os locais que você anunciou',
                ),
              ),
              if (data.spaces.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: MySliverListToCardInfo(
                      isLocadorFlow: true,
                      spaces: data.spaces,
                      x: false,
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: _EmptySpacesCard(onRegister: _openRegister),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 72)),
            ],
          );
        },
        error: (Object error, StackTrace stackTrace) {
          return const Center(child: Icon(Icons.error_outline_rounded));
        },
        loading: () {
          return const Center(child: CustomLoadingIndicator());
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionHeader({
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: Color(0xFF1C1426),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF8A8096),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptySpacesCard extends StatelessWidget {
  final VoidCallback onRegister;

  const _EmptySpacesCard({required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6100FF).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF7F1FF), Color(0xFFEFE4FF)],
              ),
              border: Border.all(color: const Color(0xFFE0D0FF)),
            ),
            child: const Icon(
              Icons.home_work_rounded,
              size: 34,
              color: Color(0xFF7C3AED),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhum espaço cadastrado ainda',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C1426),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cadastre um espaço agora e comece a receber reservas.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF8A8096),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onRegister,
                  borderRadius: BorderRadius.circular(14),
                  child: const Center(
                    child: Text(
                      'Cadastrar espaço',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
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
  }
}

class _LocadorHomeAppBar extends StatelessWidget {
  final UserModel? userModel;

  const _LocadorHomeAppBar({required this.userModel});

  String get _firstName {
    if (userModel == null || userModel!.name.trim().isEmpty) {
      return 'Usuário';
    }
    return userModel!.name.trim().split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            _Avatar(userModel: userModel),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Olá, $_firstName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'RedHatDisplay',
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      color: Color(0xFF1C1426),
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Pronto para anunciar?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8A8096),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _NotificationButton(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificacoesPage(locador: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final UserModel? userModel;

  const _Avatar({required this.userModel});

  @override
  Widget build(BuildContext context) {
    if (userModel == null) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF3EBFF),
          border: Border.all(color: const Color(0xFFE4D4FF), width: 2),
        ),
        child: const Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final hasPhoto = userModel!.avatarUrl.isNotEmpty;
    final initial =
        userModel!.name.isNotEmpty ? userModel!.name[0].toUpperCase() : '?';

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6100FF).withOpacity(0.22),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(2),
        child: CircleAvatar(
          backgroundColor: const Color(0xFFF3EBFF),
          backgroundImage: hasPhoto ? NetworkImage(userModel!.avatarUrl) : null,
          child: hasPhoto
              ? null
              : Text(
                  initial,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6100FF),
                  ),
                ),
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  final VoidCallback onTap;

  const _NotificationButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF7F1FF), Color(0xFFEFE4FF)],
            ),
            border: Border.all(color: const Color(0xFFE0D0FF)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6100FF).withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_rounded,
                color: Color(0xFF6100FF),
                size: 24,
              ),
              Positioned(
                top: 11,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4D6D),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF4D6D).withOpacity(0.45),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
