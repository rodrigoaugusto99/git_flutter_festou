import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:festou/src/models/card_model.dart';

class HtmlPage extends StatelessWidget {
  final String html;
  final CardModel? card;

  const HtmlPage({
    super.key,
    required this.html,
    required this.card,
  });

  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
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
                    data: html,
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
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).pop(false),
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
                  'Contrato assinado',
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
                  'Revise o documento da sua reserva',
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
              color: const Color(0xFFEFFAF3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFB7E4C7)),
            ),
            child: const Icon(
              Icons.verified_rounded,
              color: Color(0xFF22A06B),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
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
                onTap: () => Navigator.of(context).pop(true),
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
                      'Assinar de novo',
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
                onTap: () => Navigator.of(context).pop(false),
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
