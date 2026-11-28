import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/new_space_register_vm.dart';
import 'package:festou/src/features/register/space/space%20temporary/pages/titulo.dart';
import 'package:festou/src/features/register/space/widgets/register_step_ui.dart';
import 'package:festou/src/features/space%20card/widgets/utils.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:video_player/video_player.dart';

class AdicioneFotos extends ConsumerStatefulWidget {
  const AdicioneFotos({super.key});

  @override
  ConsumerState<AdicioneFotos> createState() => _AdicioneFotosState();
}

class _AdicioneFotosState extends ConsumerState<AdicioneFotos> {
  Timer? _timer;
  bool _canProceed = false;

  @override
  void initState() {
    super.initState();
    final spaceRegister = ref.read(newSpaceRegisterVmProvider.notifier);
    _canProceed = spaceRegister.imageFiles.length >= 3;

    // Cria um Timer que atualiza o estado a cada 5 segundos
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    // Cancele o timer ao descartar o widget para evitar problemas
    _timer?.cancel();
    super.dispose();
  }

  int photosLength = 0;
  int? selectedPhotoIndex;
  int? selectedVideoIndex;

  @override
  Widget build(BuildContext context) {
    final spaceRegister = ref.watch(newSpaceRegisterVmProvider.notifier);

    Widget customVideoGrid({
      required List<File> videoFiles,
      required VoidCallback onAddPressed,
      required List<VideoPlayerController> controllers,
      required Function(int index) onDelete,
    }) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // 3 itens por linha
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
        ),
        itemCount:
            videoFiles.length + 1, // Adiciona espaço para o botão de adicionar
        itemBuilder: (context, index) {
          if (index < videoFiles.length) {
            // Exibe a imagem se for um item da lista
            return GestureDetector(
              onTap: () {
                selectedVideoIndex = index;
                if (!mounted) return;
                setState(() {});
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: selectedVideoIndex == index
                            ? Colors.black.withOpacity(0.5) // Fundo preto opaco
                            : Colors.transparent,
                      ),
                      child: AbsorbPointer(
                          child: buildVideoPlayerFromFile(
                              index, context, controllers)),
                    ),
                    if (selectedVideoIndex == index)
                      Container(
                        decoration:
                            BoxDecoration(color: Colors.black.withOpacity(0.5)),
                      ),
                    if (selectedVideoIndex == index)
                      Positioned(
                        child: GestureDetector(
                          onTap: () {
                            if (!mounted) return;
                            setState(() {
                              onDelete(index);
                            });
                          },
                          child: Image.asset(
                            'lib/assets/images/icon_lixeira.png',
                            width: 40,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          } else {
            // Exibe o botão de adicionar no último slot
            return GestureDetector(
              onTap: onAddPressed,
              child: Image.asset(
                'lib/assets/images/imagem_mais.png',
                scale: 1.5,
              ),
            );
          }
        },
        padding: EdgeInsets.zero,
      );
    }

    Widget customGrid({
      required List<File> imageFiles,
      required VoidCallback onAddPressed,
      required Function(int index) onDelete,
    }) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // 3 itens por linha
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
        ),
        itemCount:
            imageFiles.length + 1, // Adiciona espaço para o botão de adicionar
        itemBuilder: (context, index) {
          if (index < imageFiles.length) {
            // Exibe a imagem se for um item da lista
            return GestureDetector(
              onTap: () {
                selectedPhotoIndex = index;
                if (!mounted) return;
                setState(() {});
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: selectedPhotoIndex == index
                            ? Colors.black.withOpacity(0.5) // Fundo preto opaco
                            : Colors.transparent,
                      ),
                      child: Image.file(
                        imageFiles[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    if (selectedPhotoIndex == index)
                      Container(
                        decoration: BoxDecoration(
                            color: Colors.black
                                .withOpacity(0.5) // Fundo preto opaco

                            ),
                      ),
                    if (selectedPhotoIndex == index)
                      Positioned(
                        child: GestureDetector(
                          onTap: () {
                            if (!mounted) return;
                            setState(() {
                              onDelete(index);
                            });
                          },
                          child: Image.asset(
                            'lib/assets/images/icon_lixeira.png',
                            width: 40,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          } else {
            // Exibe o botão de adicionar no último slot
            return GestureDetector(
              onTap: onAddPressed,
              child: Image.asset(
                'lib/assets/images/imagem_mais.png',
                scale: 1.5,
              ),
            );
          }
        },
        padding: EdgeInsets.zero,
      );
    }

    Widget sectionLabel(String title, String count) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: RegisterUi.font,
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: RegisterUi.ink,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFF3ECFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              count,
              style: const TextStyle(
                fontFamily: RegisterUi.font,
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: RegisterUi.accent,
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: RegisterUi.bg,
      appBar: registerAppBar('Cadastro de espaço'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RegisterTitle('Adicione algumas fotos e vídeos do seu espaço:'),
            const SizedBox(height: 10),
            const RegisterSubtitle(
              'Você precisa de pelo menos três fotos para começar. Você pode adicionar outras imagens ou vídeos ou fazer alterações mais tarde.',
            ),
            const SizedBox(height: 28),
            sectionLabel('Fotos', '${spaceRegister.imageFiles.length} fotos'),
            const SizedBox(height: 14),
            customGrid(
              onDelete: (index) {
                spaceRegister.imageFiles.removeAt(index);
                if (!mounted) return;
                setState(() {
                  _canProceed = spaceRegister.imageFiles.length >= 3;
                });
              },
              imageFiles: spaceRegister.imageFiles,
              onAddPressed: () async {
                photosLength = await spaceRegister.pickImage();
                if (!mounted) return;
                setState(() {
                  _canProceed = spaceRegister.imageFiles.length >= 3;
                });
              },
            ),
            const SizedBox(height: 32),
            sectionLabel('Vídeos', '${spaceRegister.videos.length} vídeos'),
            const SizedBox(height: 14),
            customVideoGrid(
              onDelete: (index) {
                spaceRegister.videos.removeAt(index);
                spaceRegister.localControllers.removeAt(index);
                if (!mounted) return;
                setState(() {});
              },
              videoFiles: spaceRegister.videos,
              onAddPressed: () async {
                await spaceRegister.pickVideo();
                if (!mounted) return;
                setState(() {});
              },
              controllers: spaceRegister.localControllers,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: RegisterBottomBar(
        primary: RegisterPrimaryButton(
          key: Keys.k5creenButton,
          label: 'Avançar',
          enabled: _canProceed,
          onTap: _canProceed
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Titulo(),
                    ),
                  );
                }
              : null,
        ),
        onBack: () => Navigator.pop(context),
      ),
    );
  }
}
