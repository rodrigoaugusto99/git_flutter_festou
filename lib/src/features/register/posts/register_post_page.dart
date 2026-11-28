import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/register/posts/register_post_vm.dart';
import 'package:festou/src/models/space_model.dart';

class RegisterPostPage extends StatefulWidget {
  final SpaceModel spaceModel;
  const RegisterPostPage({
    super.key,
    required this.spaceModel,
  });

  @override
  State<RegisterPostPage> createState() => _RegisterPostPageState();
}

class _RegisterPostPageState extends State<RegisterPostPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  late RegisterPostVm vm;

  @override
  void initState() {
    vm = RegisterPostVm(spaceModel: widget.spaceModel);
    vm.addListener(onViewModelChanged);
    super.initState();
  }

  @override
  void dispose() {
    vm.removeListener(onViewModelChanged);
    super.dispose();
  }

  void onViewModelChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Center(child: CustomLoadingIndicator()),
      ),
    );
  }

  Future<void> _publish() async {
    FocusScope.of(context).unfocus();

    if (vm.imagesToRegister.isEmpty || vm.photoShowing == null) {
      Messages.showError('Adicione pelo menos uma foto', context);
      return;
    }

    if (!(vm.formKey.currentState?.validate() ?? false)) {
      return;
    }

    try {
      _showLoadingDialog(context);
      await vm.register();
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).pop();
      Messages.showSuccess('Publicação realizada', context);
    } on Exception catch (e) {
      log(e.toString());
      if (!mounted) return;
      Navigator.of(context).pop();
      Messages.showError('Erro ao publicar. Tente novamente.', context);
    }
  }

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE8DFF8)),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.07),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: _ink, size: 20),
        ),
      ),
    );
  }

  Widget _sectionLabel(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _muted,
            ),
          ),
        ],
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _ink,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8DFF8)),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            maxLines: maxLines,
            maxLength: maxLength,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _ink,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _muted,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              counterStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: _muted,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _coverPicker() {
    final hasPhoto = vm.photoShowing != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: vm.pickImages,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          height: 240,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            border: Border.all(
              color: hasPhoto
                  ? const Color(0xFFE0D0FF)
                  : const Color(0xFFE8DFF8),
              width: hasPhoto ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: hasPhoto
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        vm.photoShowing!,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(14, 28, 14, 14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0),
                                Colors.black.withOpacity(0.55),
                              ],
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.photo_camera_rounded,
                                      size: 14,
                                      color: _accent,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Trocar fotos',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C3AED)
                                      .withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: const Text(
                                  'Capa',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF7F1FF), Color(0xFFEFE4FF)],
                          ),
                          border: Border.all(color: const Color(0xFFE0D0FF)),
                        ),
                        child: const Icon(
                          Icons.add_photo_alternate_rounded,
                          size: 32,
                          color: _accent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Adicionar fotos',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Toque para selecionar imagens do álbum',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _thumbnails() {
    if (vm.imagesToRegister.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        _sectionLabel(
          'Fotos selecionadas',
          subtitle: 'Toque em uma foto para definir a capa',
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: vm.imagesToRegister.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final file = vm.imagesToRegister[index];
              final isCover = vm.photoShowing == file;
              return _ThumbnailTile(
                file: file,
                isCover: isCover,
                onTap: () => vm.onPhotoTap(index),
                onDelete: () => vm.deletarImagem(index),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _spaceChip() {
    final space = widget.spaceModel;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 48,
              height: 48,
              child: space.imagesUrl.isNotEmpty
                  ? Image.network(space.imagesUrl.first, fit: BoxFit.cover)
                  : Container(
                      color: const Color(0xFFF3EBFF),
                      child: const Icon(
                        Icons.home_work_rounded,
                        color: _accent,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Publicando em',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  space.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  _headerButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Postar feed',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: _ink,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Compartilhe novidades do seu espaço',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: vm.formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _spaceChip(),
                      const SizedBox(height: 20),
                      _sectionLabel(
                        'Fotos',
                        subtitle: 'A primeira foto selecionada vira a capa',
                      ),
                      const SizedBox(height: 12),
                      _coverPicker(),
                      _thumbnails(),
                      const SizedBox(height: 22),
                      _sectionLabel('Detalhes da publicação'),
                      const SizedBox(height: 14),
                      _field(
                        controller: vm.tituloEC,
                        label: 'Título',
                        hint: 'Dê um nome para o post',
                        validator: vm.validate(),
                      ),
                      const SizedBox(height: 14),
                      _field(
                        controller: vm.descricaoEC,
                        label: 'Descrição',
                        hint: 'Conte o que está acontecendo...',
                        validator: vm.validate(),
                        maxLines: 5,
                        maxLength: 200,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  top: BorderSide(color: Color(0xFFE8DFF8)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.06),
                    blurRadius: 14,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6100FF).withOpacity(0.28),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _publish,
                        borderRadius: BorderRadius.circular(14),
                        child: const Center(
                          child: Text(
                            'Publicar',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _ThumbnailTile extends StatelessWidget {
  final File file;
  final bool isCover;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ThumbnailTile({
    required this.file,
    required this.isCover,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isCover
                      ? const Color(0xFF7C3AED)
                      : const Color(0xFFE8DFF8),
                  width: isCover ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6100FF)
                        .withOpacity(isCover ? 0.16 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(file, fit: BoxFit.cover),
                    if (isCover)
                      Container(
                        color: const Color(0xFF6100FF).withOpacity(0.28),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onDelete,
              borderRadius: BorderRadius.circular(99),
              child: Ink(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF4D6D),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
