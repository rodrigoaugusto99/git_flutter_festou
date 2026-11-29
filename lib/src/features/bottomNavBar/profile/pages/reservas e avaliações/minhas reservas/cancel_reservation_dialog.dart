import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/core/exceptions/auth_exception.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/login%20e%20seguran%C3%A7a/widget/passwordField.dart';
import 'package:festou/src/models/reservation_model.dart';
import 'package:festou/src/services/reserva_service.dart';
import 'package:lottie/lottie.dart';

class CancelReservationDialog extends StatefulWidget {
  final ReservationModel reservation;
  final VoidCallback? onReservationCancelled;
  const CancelReservationDialog({
    super.key,
    required this.reservation,
    this.onReservationCancelled,
  });

  @override
  State<CancelReservationDialog> createState() =>
      _CancelReservationDialogState();
}

class _CancelReservationDialogState extends State<CancelReservationDialog> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  final TextEditingController inputController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();
  String? inputErrorText;
  String? reasonErrorText;
  bool isGoogleProvider = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    checkAuthProvider();
    inputController.addListener(() {
      if (inputErrorText != null) {
        setState(() => inputErrorText = null);
      }
    });
  }

  @override
  void dispose() {
    inputController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  Future<void> checkAuthProvider() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final providerData = user.providerData;
      setState(() {
        isGoogleProvider =
            providerData.any((provider) => provider.providerId == 'google.com');
      });
    }
  }

  Future<void> validateInput() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null || user.email == null) {
        throw AuthError(message: 'Erro ao cancelar reserva');
      }

      if (isGoogleProvider) {
        if (inputController.text != user.email) {
          throw AuthError(message: 'E-mail inválido!');
        }
      } else {
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: inputController.text,
        );
        await user.reauthenticateWithCredential(credential);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' ||
          e.code == 'wrong-password' ||
          e.code == 'INVALID_LOGIN_CREDENTIALS') {
        log('Erro ao cancelar reserva: ${e.code}, ${e.message}');
        throw AuthError(message: 'Senha inválida!');
      }
      log('Erro ao cancelar reserva: ${e.code}, ${e.message}');
      throw AuthError(message: 'Erro ao cancelar reserva');
    } on AuthError {
      rethrow;
    } catch (e) {
      log('Erro desconhecido ao cancelar reserva: $e');
      throw AuthError(message: 'Erro ao cancelar reserva');
    }
  }

  Future<void> _confirm() async {
    final input = inputController.text.trim();
    final reason = reasonController.text.trim();

    bool hasError = false;
    String? nextInputError;
    String? nextReasonError;

    if (input.isEmpty) {
      nextInputError = isGoogleProvider
          ? 'Por favor, insira seu e-mail.'
          : 'Por favor, insira sua senha.';
      hasError = true;
    }

    if (reason.isEmpty) {
      nextReasonError = 'Por favor, insira o motivo do cancelamento.';
      hasError = true;
    }

    setState(() {
      inputErrorText = nextInputError;
      reasonErrorText = nextReasonError;
    });

    if (hasError) {
      Messages.showError(
        nextInputError ?? nextReasonError!,
        context,
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await validateInput();
      if (!mounted) return;
      Navigator.of(context).pop(reason);
      await ReservaService()
          .cancelReservation(widget.reservation.id!, reason);

      widget.onReservationCancelled?.call();
      Messages.showSuccess('Reserva cancelada com sucesso!', context);
    } on AuthError catch (e) {
      if (!mounted) return;
      setState(() {
        inputErrorText = e.message;
        isSubmitting = false;
      });
      Messages.showError(e.message, context);
    } catch (_) {
      if (!mounted) return;
      setState(() => isSubmitting = false);
      Messages.showError('Erro ao cancelar reserva', context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reasonLength = reasonController.text.length;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Lottie.asset(
                    'lib/assets/animations/warning.json',
                    width: 56,
                    height: 56,
                    repeat: true,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Cancelar reserva',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                isGoogleProvider
                    ? 'Confirme seu e-mail e informe o motivo para cancelar a reserva.'
                    : 'Confirme sua senha e o motivo do cancelamento para continuar.',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: _muted,
                ),
              ),
              const SizedBox(height: 16),
              if (isGoogleProvider)
                _DialogField(
                  controller: inputController,
                  label: 'E-mail',
                  errorText: inputErrorText,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (inputErrorText != null) {
                      setState(() => inputErrorText = null);
                    }
                  },
                )
              else
                PasswordField(
                  controller: inputController,
                  label: 'Senha',
                  errorText: inputErrorText,
                ),
              const SizedBox(height: 12),
              _DialogField(
                controller: reasonController,
                label: 'Motivo do cancelamento',
                errorText: reasonErrorText,
                maxLength: 200,
                maxLines: 3,
                counterText: '$reasonLength/200',
                onChanged: (_) {
                  setState(() {
                    if (reasonErrorText != null) reasonErrorText = null;
                  });
                },
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(14),
                        child: Ink(
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.white,
                            border:
                                Border.all(color: const Color(0xFFE0D0FF)),
                          ),
                          child: const Center(
                            child: Text(
                              'Voltar',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: _accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isSubmitting ? null : _confirm,
                        borderRadius: BorderRadius.circular(14),
                        child: Ink(
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: _danger,
                            boxShadow: [
                              BoxShadow(
                                color: _danger.withOpacity(0.25),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Confirmar',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? errorText;
  final int? maxLength;
  final int maxLines;
  final String? counterText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  const _DialogField({
    required this.controller,
    required this.label,
    this.errorText,
    this.maxLength,
    this.maxLines = 1,
    this.counterText,
    this.keyboardType,
    this.onChanged,
  });

  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            border: Border.all(
              color: hasError ? _danger : const Color(0xFFE8DFF8),
            ),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            maxLength: maxLength,
            maxLines: maxLines,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: _ink,
            ),
            cursorColor: _accent,
            decoration: InputDecoration(
              labelText: label,
              alignLabelWithHint: maxLines > 1,
              labelStyle: TextStyle(
                fontFamily: 'Inter',
                color: hasError ? _danger : _muted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              counterText: '',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ),
        if (hasError || counterText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasError)
                  Expanded(
                    child: Text(
                      errorText!,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _danger,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (counterText != null)
                  Text(
                    counterText!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: _muted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
