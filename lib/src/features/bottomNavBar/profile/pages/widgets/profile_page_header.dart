import 'package:flutter/material.dart';

/// Header padrão das telas abertas a partir do Perfil.
/// Back + título/subtítulo + ícone lilás à direita.
class ProfilePageHeader extends StatelessWidget {
  static const ink = Color(0xFF1C1426);
  static const muted = Color(0xFF8A8096);
  static const accent = Color(0xFF7C3AED);

  final String title;
  final String subtitle;
  final IconData trailingIcon;
  final bool showBack;
  final VoidCallback? onBack;
  final bool useDisplayFont;

  const ProfilePageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.trailingIcon,
    this.showBack = true,
    this.onBack,
    this.useDisplayFont = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          if (showBack)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onBack ?? () => Navigator.of(context).pop(),
                child: Ink(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE8DFF8)),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.07),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: ink,
                    size: 22,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: useDisplayFont ? 'RedHatDisplay' : 'Inter',
                    fontWeight:
                        useDisplayFont ? FontWeight.w900 : FontWeight.w700,
                    fontSize: useDisplayFont ? 22 : 20,
                    letterSpacing: useDisplayFont ? -0.4 : -0.2,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          ProfileHeaderIcon(icon: trailingIcon),
        ],
      ),
    );
  }
}

class ProfileHeaderIcon extends StatelessWidget {
  final IconData icon;

  const ProfileHeaderIcon({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F1FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: ProfilePageHeader.accent,
        size: 20,
      ),
    );
  }
}

/// Ícone lilás usado nos botões do menu do Perfil.
class ProfileMenuIcon extends StatelessWidget {
  final IconData icon;

  const ProfileMenuIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: const Color(0xFF7C3AED),
      size: 20,
    );
  }
}
