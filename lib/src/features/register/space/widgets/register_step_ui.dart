import 'package:flutter/material.dart';

/// Design tokens e widgets compartilhados pelas telas de cadastro de espaço.
class RegisterUi {
  RegisterUi._();

  static const Color bg = Color(0xFFFAF7FC);
  static const Color ink = Color(0xFF1C1426);
  static const Color muted = Color(0xFF8A8096);
  static const Color accent = Color(0xFF6100FF);
  static const Color accentSoft = Color(0xFF7C3AED);
  static const Color border = Color(0xFFE8DFF8);
  static const Color borderStrong = Color(0xFFE0D0FF);
  static const String font = 'Inter';

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient disabledGradient = LinearGradient(
    colors: [Color(0xFFD9CDEB), Color(0xFFC9BADF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xFF6100FF).withOpacity(0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static BoxDecoration cardDecoration({double radius = 18}) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
        boxShadow: softShadow,
      );

  static const TextStyle titleStyle = TextStyle(
    fontFamily: font,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    height: 1.25,
    color: accent,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontFamily: font,
    fontWeight: FontWeight.w500,
    fontSize: 13.5,
    height: 1.45,
    color: muted,
  );
}

/// Botão voltar branco 48x48, raio 16, borda lilás.
class RegisterBackButton extends StatelessWidget {
  const RegisterBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 4, bottom: 4),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RegisterUi.border),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: RegisterUi.ink,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// AppBar padrão das telas de cadastro de espaço.
PreferredSizeWidget registerAppBar(String title) {
  return AppBar(
    backgroundColor: RegisterUi.bg,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    leadingWidth: 64,
    toolbarHeight: 64,
    leading: const RegisterBackButton(),
    title: Text(
      title,
      style: const TextStyle(
        fontFamily: RegisterUi.font,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: RegisterUi.ink,
      ),
    ),
  );
}

/// Título de seção (pergunta principal da etapa).
class RegisterTitle extends StatelessWidget {
  final String text;
  const RegisterTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: RegisterUi.titleStyle);
  }
}

/// Texto auxiliar abaixo do título.
class RegisterSubtitle extends StatelessWidget {
  final String text;
  const RegisterSubtitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: RegisterUi.bodyStyle);
  }
}

/// Botão primário com gradiente. Se [onTap] for null, aparece desabilitado.
class RegisterPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool enabled;

  const RegisterPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final active = enabled && onTap != null;
    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: active
              ? RegisterUi.primaryGradient
              : RegisterUi.disabledGradient,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF6100FF).withOpacity(0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: RegisterUi.font,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Botão secundário (outlined) usado para "Voltar".
class RegisterSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const RegisterSecondaryButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: RegisterUi.borderStrong),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: RegisterUi.font,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: RegisterUi.accent,
          ),
        ),
      ),
    );
  }
}

/// Barra inferior padrão: botão primário + (opcional) botão voltar.
class RegisterBottomBar extends StatelessWidget {
  final Widget primary;
  final VoidCallback? onBack;
  final String backLabel;

  const RegisterBottomBar({
    super.key,
    required this.primary,
    this.onBack,
    this.backLabel = 'Voltar',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: RegisterUi.bg,
        border: Border(top: BorderSide(color: RegisterUi.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              primary,
              if (onBack != null) ...[
                const SizedBox(height: 10),
                RegisterSecondaryButton(label: backLabel, onTap: onBack!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
