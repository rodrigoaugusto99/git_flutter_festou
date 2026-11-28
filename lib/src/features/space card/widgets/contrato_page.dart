import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:festou/src/models/card_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:festou/src/features/space%20card/widgets/contrato_assinado_page.dart';
import 'package:festou/src/features/space%20card/widgets/signature_dialog.dart';
import 'package:festou/src/features/space%20card/widgets/summary_data.dart';
import 'package:festou/src/models/cupom_model.dart';

class ContratoPage extends StatefulWidget {
  final SummaryData summaryData;
  final CupomModel? cupomModel;
  String? html;
  CardModel? card;
  bool isPix;
  ContratoPage({
    super.key,
    required this.summaryData,
    required this.cupomModel,
    required this.html,
    this.card,
    this.isPix = false,
  });

  @override
  State<ContratoPage> createState() => _ContratoPageState();
}

class _ContratoPageState extends State<ContratoPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  Future replaceMarkers({required ui.Image image}) async {
    String modifiedHtml = widget.html!;

    final base64Image = await imageToBase64(image);
    log(base64Image);
    modifiedHtml = modifiedHtml.replaceAll(
      '[Assinatura do cliente]',
      '<img src="$base64Image" alt="Descrição da imagem"/>',
    );

    widget.html = modifiedHtml;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ContratoAssinadoPage(
          summaryData: widget.summaryData,
          cupomModel: widget.cupomModel,
          html: widget.html,
          card: widget.card,
          isPix: widget.isPix,
        ),
      ),
    );
  }

  Future<String> imageToBase64(ui.Image image) async {
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData!.buffer.asUint8List();
    final String base64String = base64Encode(uint8List);

    return 'data:image/png;base64,$base64String';
  }

  Future<void> _signContract() async {
    final response = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SignatureDialog(),
      ),
    );

    if (response != null && response is ui.Image) {
      await replaceMarkers(image: response);
      log('Signature captured', name: 'response');
    } else {
      log('No signature captured', name: 'response');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE8DFF8)),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Html(
                    data: widget.html,
                    style: {
                      'body': Style(
                        fontFamily: 'Inter',
                        fontSize: FontSize(13.0),
                        color: _ink,
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                      ),
                      'p': Style(
                        fontFamily: 'Inter',
                        fontSize: FontSize(13.0),
                        color: _ink,
                        lineHeight: const LineHeight(1.45),
                        margin: Margins.only(bottom: 10),
                      ),
                      'h1': Style(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: FontSize(18.0),
                        color: _ink,
                        margin: Margins.only(bottom: 10, top: 4),
                      ),
                      'h2': Style(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: FontSize(15.0),
                        color: _accent,
                        margin: Margins.only(bottom: 8, top: 12),
                      ),
                      'h3': Style(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        fontSize: FontSize(14.0),
                        color: _ink,
                        margin: Margins.only(bottom: 6, top: 10),
                      ),
                      'li': Style(
                        fontFamily: 'Inter',
                        fontSize: FontSize(13.0),
                        color: _ink,
                        margin: Margins.only(bottom: 4),
                      ),
                    },
                  ),
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).pop(),
              child: Ink(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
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
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _ink,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Contrato',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Leia e assine para continuar',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F1FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.draw_outlined,
              color: _accent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE8DFF8)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _signContract,
                borderRadius: BorderRadius.circular(14),
                child: Ink(
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Assinar contrato',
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
            const SizedBox(height: 10),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(14),
                child: Ink(
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE0D0FF)),
                  ),
                  child: const Center(
                    child: Text(
                      'Voltar',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _accent,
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
