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
        inputErrorText = 'Erro ao cancelar reserva';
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
      if (e.code == 'invalid-credential') {
        log('Erro ao cancelar reserva: ${e.code}, ${e.message}');
        throw AuthError(message: 'Senha inválida!');
      }
      log('Erro ao cancelar reserva: ${e.code}, ${e.message}');
      throw AuthError(message: 'Erro ao cancelar reserva');
    } on AuthError catch (e) {
      throw AuthError(message: e.message);
    } catch (e) {
      log('Erro desconhecido ao cancelar reserva: $e');
      throw AuthError(message: e.toString());
    }
  }

  Future<void> _confirm() async {
    final input = inputController.text;
    final reason = reasonController.text;

    bool hasError = false;
    if (input.isEmpty) {
      inputErrorText = isGoogleProvider
          ? 'Por favor, insira seu e-mail.'
          : 'Por favor, insira sua senha.';
      hasError = true;
    } else {
      inputErrorText = null;
    }

    if (reason.isEmpty) {
      reasonErrorText = 'Por favor, insira o motivo do cancelamento.';
      hasError = true;
    } else {
      reasonErrorText = null;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await validateInput();
      Navigator.of(context).pop(reason);
      await ReservaService()
          .cancelReservation(widget.reservation.id!, reason);

      widget.onReservationCancelled?.call();
      Messages.showSuccess('Reserva cancelada com sucesso!', context);
    } on AuthError catch (e) {
      inputErrorText = e.message;
      setState(() => isSubmitting = false);
    } catch (_) {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE8DFF8)),
                  ),
                  child: TextFormField(
                    controller: inputController,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: _ink,
                    ),
                    decoration: InputDecoration(
                      labelText: 'E-mail',
                      labelStyle: const TextStyle(
                        fontFamily: 'Inter',
                        color: _muted,
                        fontSize: 13,
                      ),
                      errorText: inputErrorText,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                  ),
                )
              else
                PasswordField(
                  controller: inputController,
                  label: 'Senha',
                  errorText: inputErrorText,
                ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE8DFF8)),
                ),
                child: TextFormField(
                  controller: reasonController,
                  maxLength: 200,
                  maxLines: 3,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: _ink,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Motivo do cancelamento',
                    alignLabelWithHint: true,
                    labelStyle: const TextStyle(
                      fontFamily: 'Inter',
                      color: _muted,
                      fontSize: 13,
                    ),
                    errorText: reasonErrorText,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                ),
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
