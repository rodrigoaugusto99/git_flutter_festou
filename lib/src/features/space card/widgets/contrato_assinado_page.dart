import 'package:festou/src/models/card_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:festou/src/features/space%20card/widgets/resumo_reserva_page.dart';
import 'package:festou/src/features/space%20card/widgets/summary_data.dart';
import 'package:festou/src/models/cupom_model.dart';

class ContratoAssinadoPage extends StatefulWidget {
  final SummaryData? summaryData;
  final CupomModel? cupomModel;
  String? html;
  bool onlyRead;
  CardModel? card;
  bool isPix;
  ContratoAssinadoPage({
    super.key,
    this.summaryData,
    this.cupomModel,
    this.onlyRead = false,
    this.isPix = false,
    this.card,
    required this.html,
  });

  @override
  State<ContratoAssinadoPage> createState() => _ContratoAssinadoPageState();
}

class _ContratoAssinadoPageState extends State<ContratoAssinadoPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  void _onPrimary() {
    if (widget.summaryData == null) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.pop(context);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResumoReservaPage(
          assinado: true,
          summaryData: widget.summaryData!,
          cupomModel: widget.cupomModel,
          html: widget.html,
          card: widget.card,
          isPix: widget.isPix,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isContinue = widget.summaryData != null;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(
              subtitle: isContinue
                  ? 'Revise o contrato assinado'
                  : 'Documento da sua reserva',
            ),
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
            _buildBottomBar(
              label: isContinue ? 'Continuar reserva' : 'Voltar',
              onTap: _onPrimary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader({required String subtitle}) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contrato',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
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
              Icons.description_outlined,
              color: _accent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar({
    required String label,
    required VoidCallback onTap,
  }) {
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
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
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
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
    );
  }
}
