import 'dart:developer';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/show%20spaces/all%20space%20mvvm/all_spaces_vm.dart';
import 'package:festou/src/features/show%20spaces/surrounding%20spaces/surrounding_spaces_state.dart';
import 'package:festou/src/features/show%20spaces/surrounding%20spaces/surrounding_spaces_vm.dart';
import 'package:festou/src/features/space%20card/widgets/new_card_info.dart';
import 'package:festou/src/features/space%20card/widgets/new_space_card.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:festou/src/services/user_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SurroundingSpacesPage extends ConsumerStatefulWidget {
  const SurroundingSpacesPage({super.key});

  @override
  ConsumerState<SurroundingSpacesPage> createState() =>
      _SurroundingSpacesPageState();
}

class _SurroundingSpacesPageState extends ConsumerState<SurroundingSpacesPage> {
  final CollectionReference spacesCollection =
      FirebaseFirestore.instance.collection('spaces');

  bool isShowing = false;

  List<SpaceModel> filteredList = [];

  List<SpaceModel> allSpaces = [];

  @override
  void initState() {
    init();
    super.initState();
  }

  Future init() async {
    allSpaces = await getAllSpaces();

    setState(() {});
  }

  void onChangedSearch(String value) {
    log(value, name: 'value');
    if (value == '') {
      isShowing = false;
      setState(() {
        filteredList = [];
      });
      return;
    }
    String searchValue = value.toLowerCase();

    setState(() {
      filteredList = allSpaces
          .where(
              (project) => project.titulo.toLowerCase().contains(searchValue))
          .toList();
    });
    log(filteredList.toString(), name: 'espacos filtrados');
    // Adicionando a busca ao histórico
  }

  Future<List<SpaceModel>> getAllSpaces() async {
    try {
      //pega todos os documentos dos espaços
      final allSpaceDocuments =
          await spacesCollection.where('deletedAt', isNull: true).get();

//await pois retorna future
//pega os favoritos do usuario
      final userSpacesFavorite = await getUserFavoriteSpaces();

/*percorre todos os espaços levando em conta os favoritos
p decidir o isFavorited*/

//todo: mapSpaceDocumentToModel ajustado
      List<SpaceModel> spaceModels =
          await Future.wait(allSpaceDocuments.docs.map((spaceDocument) {
        final isFavorited =
            userSpacesFavorite?.contains(spaceDocument['space_id']) ?? false;
        return mapSpaceDocumentToModel(spaceDocument, isFavorited);
      }).toList());

      return spaceModels;
    } catch (e) {
      log('Erro ao recuperar todos os espaços: $e');
      return [];
    }
  }

  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');

  final user = FirebaseAuth.instance.currentUser!;
  Future<DocumentSnapshot> getUserDocument() async {
    final userDocument =
        await usersCollection.where('uid', isEqualTo: user.uid).get();

    if (userDocument.docs.isNotEmpty) {
      return userDocument.docs[0]; // Retorna o primeiro documento encontrado.
    }

    // Trate o caso em que nenhum usuário foi encontrado.
    //se esse erro ocorrer la numm metodo que chama getUsrDocument, o (e) do catch vai ter essa msg
    throw Exception("Usuário n encontrado");
  }

  Future<List<String>?> getUserFavoriteSpaces() async {
    final userDocument = await getUserDocument();

    final userData = userDocument.data() as Map<String, dynamic>;

    if (userData.containsKey('spaces_favorite')) {
      return List<String>.from(userData['spaces_favorite'] ?? []);
    }

    return null;
  }

  SurroundingSpacesState previousState = SurroundingSpacesState(
      status: SurroundingSpacesStateStatus.loaded, spaces: []);
  GoogleMapController? mapController;
  CameraPosition? currentCameraPosition;
  var canRefresh = false;

  LatLngBounds rioDeJaneiroBounds = LatLngBounds(
    southwest: const LatLng(-23.336615865621933, -43.460534401237965),
    northeast: const LatLng(-22.472079364142523, -42.89604641497135),
  );

  @override
  Widget build(BuildContext context) {
    final allSpaces =
        ref.watch(surroundingSpacesVmProvider(rioDeJaneiroBounds));

    final message = ref.watch(allSpacesVmProvider.notifier).errorMessage;

    Future.delayed(Duration.zero, () {
      if (message.toString() != '') {
        Messages.showError(message, context);
      }
    });

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      body: allSpaces.when(
        data: (SurroundingSpacesState data) {
          // Atualiza o estado anterior quando os dados são carregados
          previousState = data;
          return buildMap(data, context);
        },
        error: (Object error, StackTrace stackTrace) {
          return const Stack(children: [
            Center(child: Icon(Icons.error)),
          ]);
        },
        loading: () {
          // Usa o estado anterior durante o carregamento
          return buildMap(previousState, context);
        },
      ),
    );
  }

  bool isShowingSomeSpace = false;
  SpaceModel? spaceShowing;
  void showSnippet(SpaceModel space) {
    isShowingSomeSpace = true;
    spaceShowing = space;
    setState(() {});
  }

  final userService = UserService();
  void navToPage() {
    userService.updateLastSeen(spaceShowing!.spaceId);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewCardInfo(spaceId: spaceShowing!.spaceId),
      ),
    );
  }

  // Extrai o código do mapa para um método separado
  int currentIndex = 0;

  static const _ink = Color(0xFF1C1426);
  static const _accent = Color(0xFF7C3AED);

  Widget buildMap(SurroundingSpacesState data, BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        GoogleMap(
          onTap: (argument) {
            isShowingSomeSpace = false;
            setState(() {});
          },
          onCameraMoveStarted: () {
            if (canRefresh) {
              return;
            } else {
              setState(() {
                canRefresh = true;
              });
            }

            log(canRefresh.toString());
          },
          onMapCreated: (controller) {
            mapController = controller;
          },
          initialCameraPosition: currentCameraPosition ??
              const CameraPosition(
                target: LatLng(-22.9122, -43.2303),
                zoom: 10,
              ),
          onCameraMove: (CameraPosition cameraPosition) async {
            currentCameraPosition = cameraPosition;
          },
          markers: data.spaces.map((space) {
            return Marker(
              onTap: () => showSnippet(space),
              markerId: MarkerId(space.spaceId),
              position: LatLng(space.latitude, space.longitude),
            );
          }).toSet(),
        ),

        // Header flutuante
        Positioned(
          top: topInset + 8,
          left: 16,
          right: 16,
          child: Row(
            children: [
              _MapCircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x14000000)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Buscar no mapa',
                    style: TextStyle(
                      fontFamily: 'RedHatDisplay',
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      letterSpacing: -0.2,
                      color: _ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Botão "Mostrar nessa área"
        Positioned(
          top: topInset + 72,
          left: 0,
          right: 0,
          child: IgnorePointer(
            ignoring: !canRefresh,
            child: AnimatedOpacity(
              opacity: canRefresh ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: AnimatedSlide(
                offset: canRefresh ? Offset.zero : const Offset(0, -0.15),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: Center(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: () async {
                        if (mapController == null) return;
                        final visibleRegion =
                            await mapController!.getVisibleRegion();
                        log('Visible Region: $visibleRegion');
                        setState(() {
                          rioDeJaneiroBounds = visibleRegion;
                          canRefresh = false;
                        });
                      },
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _accent.withOpacity(0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.my_location_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Mostrar nessa área',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  letterSpacing: -0.1,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        if (isShowingSomeSpace && spaceShowing != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 28,
            child: _MapSpaceSnippet(
              space: spaceShowing!,
              currentIndex: currentIndex,
              onPageChanged: (index) {
                setState(() => currentIndex = index);
              },
              onTap: navToPage,
              onClose: () {
                setState(() => isShowingSomeSpace = false);
              },
            ),
          ),
      ],
    );
  }
}

class _MapSpaceSnippet extends StatelessWidget {
  final SpaceModel space;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _MapSpaceSnippet({
    required this.space,
    required this.currentIndex,
    required this.onPageChanged,
    required this.onTap,
    required this.onClose,
  });

  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  Color _ratingColor(double averageRating) {
    if (averageRating >= 4) return const Color(0xFF22A06B);
    if (averageRating >= 2) return const Color(0xFFE67E22);
    return const Color(0xFFE5484D);
  }

  @override
  Widget build(BuildContext context) {
    final rating = double.tryParse(space.averageRating) ?? 0;
    final images = space.imagesUrl;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8DFF8)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6100FF).withOpacity(0.14),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: Stack(
                  children: [
                    if (images.isEmpty)
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Container(
                          color: const Color(0xFFF3EBFF),
                          child: const Center(
                            child: Icon(
                              Icons.image_outlined,
                              color: _accent,
                              size: 32,
                            ),
                          ),
                        ),
                      )
                    else
                      CarouselSlider(
                        items: images
                            .map(
                              (url) => Image.network(
                                url,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (_, __, ___) => Container(
                                  color: const Color(0xFFF3EBFF),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    color: _accent,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        options: CarouselOptions(
                          aspectRatio: 16 / 9,
                          viewportFraction: 1,
                          enableInfiniteScroll: images.length > 1,
                          autoPlay: images.length > 1,
                          onPageChanged: (index, reason) =>
                              onPageChanged(index),
                        ),
                      ),
                    if (images.length > 1)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 8,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(images.length, (index) {
                            final active = currentIndex == index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: active ? 14 : 6,
                              height: 6,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: active
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.45),
                              ),
                            );
                          }),
                        ),
                      ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                          ),
                        ),
                        child: Text(
                          'R\$ ${space.preco}/h',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onClose,
                          borderRadius: BorderRadius.circular(12),
                          child: Ink(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white.withOpacity(0.92),
                              border: Border.all(
                                color: const Color(0xFFE8DFF8),
                              ),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: _ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      capitalizeTitle(space.titulo),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: _muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            capitalizeTitle('${space.bairro}, ${space.cidade}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _ratingColor(rating),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${space.numComments})',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _muted,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3EBFF),
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: const Color(0xFFE0D0FF)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                size: 13,
                                color: _accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${space.numLikes}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 0,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(icon, color: const Color(0xFF1C1426), size: 22),
        ),
      ),
    );
  }
}
