import 'dart:developer';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:festou/src/core/ui/constants.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/login/forgot_email_page.dart';
import 'package:validatorless/validatorless.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final emailEC = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    emailEC.dispose();
    super.dispose();
  }

  Future<String?> checkIfEmailExists(String email) async {
    CollectionReference users = FirebaseFirestore.instance.collection('users');

    try {
      QuerySnapshot querySnapshot =
          await users.where('email', isEqualTo: email).get();

      if (querySnapshot.docs.isNotEmpty) {
        return null;
      } else {
        return 'Esse e-mail não está cadastrado';
      }
    } catch (e) {
      log('Erro ao buscar usuário por e-mail: $e');
    }
    return null;
  }

  Future<void> passwordReset() async {
    if (emailEC.text == '') {
      Messages.showError('Insira o e-mail', context);
      return;
    }
    if (formKey.currentState?.validate() == false) {
      Messages.showError('E-mail inválido', context);
      return;
    }

    final response = await checkIfEmailExists(emailEC.text);

    if (response != null) {
      Messages.showError(response, context);
      return;
    }

    setState(() => isLoading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailEC.text);
      emailEC.clear();
      Messages.showSuccess(
        'Um link de verificação foi enviado para o e-mail cadastrado',
        context,
      );
    } catch (e) {
      Messages.showError(e.toString(), context);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget _inputField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: emailEC,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        validator: Validatorless.email('E-mail inválido'),
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _ink,
        ),
        decoration: const InputDecoration(
          hintText: 'E-mail',
          hintStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _muted,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          prefixIcon: Icon(Icons.email_outlined, color: _accent, size: 20),
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required VoidCallback? onTap,
    bool loading = false,
    bool outlined = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: outlined
                ? null
                : const LinearGradient(
                    colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                  ),
            color: outlined ? Colors.white : null,
            border: outlined
                ? Border.all(color: const Color(0xFFE0D0FF))
                : null,
            boxShadow: outlined
                ? null
                : [
                    BoxShadow(
                      color: _accent.withOpacity(0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Center(
            child: loading
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: outlined ? _accent : Colors.white,
                      strokeWidth: 2.2,
                    ),
                  )
                : Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: outlined ? _accent : Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5B2B99),
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              ImageConstants.loginBackground,
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Form(
              key: formKey,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final shortScreen = constraints.maxHeight < 720;
                  final logoWidth = shortScreen
                      ? constraints.maxWidth * 0.52
                      : constraints.maxWidth * 0.60;

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 36,
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: shortScreen ? 8 : 20),
                          Image.asset(
                            ImageConstants.festouLogo,
                            width: logoWidth,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: shortScreen ? 18 : 28),
                          ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.fromLTRB(18, 20, 18, 18),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                color: Colors.black.withOpacity(0.28),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.18),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Recuperar conta',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withOpacity(0.95),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Informe o e-mail cadastrado para receber o link de redefinição.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white.withOpacity(0.8),
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  _inputField(),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const ForgotEmailPage(),
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Esqueci meu e-mail',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _actionButton(
                                    label: 'Enviar',
                                    loading: isLoading,
                                    onTap: passwordReset,
                                  ),
                                  const SizedBox(height: 10),
                                  _actionButton(
                                    label: 'Voltar',
                                    outlined: true,
                                    onTap: () => Navigator.of(context).pop(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
