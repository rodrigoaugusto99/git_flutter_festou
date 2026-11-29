import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:festou/src/helpers/keys.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:image_painter/image_painter.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_action_dialog.dart';

class SignatureDialog extends StatefulWidget {
  const SignatureDialog({super.key});

  @override
  State<SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<SignatureDialog> {
  GlobalKey<ImagePainterState> imageKey = GlobalKey<ImagePainterState>();
  ImagePainterController? imagePainterController;
  Uint8List? signedImageBytes;

  @override
  void initState() {
    super.initState();
    imagePainterController = ImagePainterController();
  }

  void onSign() async {
    if (imagePainterController != null) {
      final Uint8List? signedImageBytes =
          await imagePainterController!.exportImage();

      if (signedImageBytes != null) {
        if (imageKey.currentState?.isEdited ?? false) {
          final ByteData data = ByteData.sublistView(signedImageBytes);
          final Uint8List uint8List =
              Uint8List.fromList(data.buffer.asUint8List());

          final ui.Codec codec = await ui.instantiateImageCodec(uint8List);
          final ui.FrameInfo frameInfo = await codec.getNextFrame();
          final ui.Image signedImage = frameInfo.image;
          log(signedImage.toString(), name: 'signeeed');
          if (!mounted) return;
          Navigator.of(context).pop(signedImage);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.42;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileActionDialog.titleText('Assinar'),
            const SizedBox(height: 6),
            const Text(
              'Desenhe sua assinatura no campo abaixo',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF8A8096),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: maxH.clamp(180.0, 280.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE8DFF8)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    key: Keys.kSignaturePaper,
                    fit: StackFit.expand,
                    children: [
                      ImagePainter.asset(
                        'lib/assets/images/background_assinatura.png',
                        key: imageKey,
                        controller: imagePainterController!,
                        selectedColor: Colors.black,
                        showControls: false,
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => imagePainterController!.clear(),
                            borderRadius: BorderRadius.circular(10),
                            child: Ink(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFE8DFF8),
                                ),
                              ),
                              child: const Icon(
                                Icons.undo_rounded,
                                size: 18,
                                color: Color(0xFF7C3AED),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ProfileActionDialog.secondaryButton(
                    label: 'Cancelar',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ProfileActionDialog.primaryButton(
                    key: Keys.kSignatureConfirmButton,
                    label: 'Confirmar',
                    onTap: onSign,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
