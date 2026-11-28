import 'package:flutter/material.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

enum _FestouSnackKind { success, error, info }

sealed class Messages {
  static void showError(String message, BuildContext context) {
    _show(context, message: message, kind: _FestouSnackKind.error);
  }

  static void showInfo(String message, BuildContext context) {
    _show(context, message: message, kind: _FestouSnackKind.info);
  }

  static void showSuccess(String message, BuildContext context) {
    _show(context, message: message, kind: _FestouSnackKind.success);
  }

  static void showSuccess2(String message, BuildContext context) {
    _show(
      context,
      message: message,
      kind: _FestouSnackKind.success,
      displayDuration: const Duration(milliseconds: 900),
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required _FestouSnackKind kind,
    Duration displayDuration = const Duration(milliseconds: 2800),
  }) {
    showTopSnackBar(
      Overlay.of(context),
      _FestouSnackBar(message: message, kind: kind),
      displayDuration: displayDuration,
      animationDuration: const Duration(milliseconds: 450),
      reverseAnimationDuration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      dismissType: DismissType.onSwipe,
    );
  }
}

class _FestouSnackBar extends StatelessWidget {
  final String message;
  final _FestouSnackKind kind;

  const _FestouSnackBar({
    required this.message,
    required this.kind,
  });

  static const _ink = Color(0xFF1C1426);

  Color get _accent {
    switch (kind) {
      case _FestouSnackKind.success:
        return const Color(0xFF16A34A);
      case _FestouSnackKind.error:
        return const Color(0xFFFF4D6D);
      case _FestouSnackKind.info:
        return const Color(0xFF7C3AED);
    }
  }

  Color get _softBg {
    switch (kind) {
      case _FestouSnackKind.success:
        return const Color(0xFFEAF8EF);
      case _FestouSnackKind.error:
        return const Color(0xFFFFF0F3);
      case _FestouSnackKind.info:
        return const Color(0xFFF7F1FF);
    }
  }

  Color get _border {
    switch (kind) {
      case _FestouSnackKind.success:
        return const Color(0xFFB7E4C7);
      case _FestouSnackKind.error:
        return const Color(0xFFFFD0D9);
      case _FestouSnackKind.info:
        return const Color(0xFFE0D0FF);
    }
  }

  IconData get _icon {
    switch (kind) {
      case _FestouSnackKind.success:
        return Icons.check_circle_rounded;
      case _FestouSnackKind.error:
        return Icons.error_outline_rounded;
      case _FestouSnackKind.info:
        return Icons.info_outline_rounded;
    }
  }

  String get _title {
    switch (kind) {
      case _FestouSnackKind.success:
        return 'Sucesso';
      case _FestouSnackKind.error:
        return 'Atenção';
      case _FestouSnackKind.info:
        return 'Info';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: _accent.withOpacity(0.12),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _softBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Icon(_icon, color: _accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
