import 'dart:developer';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:festou/src/core/ui/constants.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class ForgotEmailPage extends StatefulWidget {
  const ForgotEmailPage({super.key});

  @override
  State<ForgotEmailPage> createState() => _ForgotEmailPageState();
}

class _ForgotEmailPageState extends State<ForgotEmailPage> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final cpfEC = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String email = '';
  bool isLoading = false;

  @override
  void dispose() {
    cpfEC.dispose();
    super.dispose();
  }

  Future<int> checkIfCpfExists() async {
    CollectionReference users = FirebaseFirestore.instance.collection('users');

    try {
      QuerySnapshot querySnapshot =
          await users.where('cpf', isEqualTo: cpfEC.text).get();

      if (querySnapshot.docs.isNotEmpty) {
        setState(() {
          email = querySnapshot.docs.first.get('email');
        });
        return 0;
      } else {
        return 1;
      }
    } catch (e) {
      log('Erro ao buscar usuário por CPF: $e');
      return 2;
    }
  }

  Future<void> _consultar() async {
    if (cpfEC.text.length < 14) {
      Messages.showError('CPF inválido', context);
      return;
    }

    setState(() {
      isLoading = true;
      email = '';
    });

    try {
      final value = await checkIfCpfExists();
      if (!mounted) return;
      if (value == 1) {
        Messages.showError(
          'Não existe e-mail cadastrado com esse CPF',
          context,
        );
      }
      if (value == 2) {
        Messages.showError('Erro ao buscar CPF', context);
      }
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
        controller: cpfEC,
        keyboardType: TextInputType.number,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        inputFormatters: [
          MaskTextInputFormatter(
            mask: '###.###.###-##',
            filter: {"#": RegExp(r'[0-9]')},
            type: MaskAutoCompletionType.lazy,
          ),
        ],
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _ink,
        ),
        decoration: const InputDecoration(
          hintText: 'CPF',
          hintStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _muted,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          prefixIcon: Icon(Icons.badge_outlined, color: _accent, size: 20),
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
            border:
                outlined ? Border.all(color: const Color(0xFFE0D0FF)) : null,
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
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Esqueci meu e-mail',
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
                                      'Informe o CPF cadastrado para recuperar o e-mail da conta.',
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
                                    const SizedBox(height: 16),
                                    _actionButton(
                                      label: 'Consultar',
                                      loading: isLoading,
                                      onTap: _consultar,
                                    ),
                                    if (email.isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.fromLTRB(
                                            14, 12, 14, 12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: const Color(0xFFE0D0FF),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            const Text(
                                              'Seu e-mail é',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: _muted,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              email,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: _ink,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Material(
                                              color: Colors.transparent,
                                              child: InkWell(
                                                onTap: () async {
                                                  await Clipboard.setData(
                                                    ClipboardData(text: email),
                                                  );
                                                  if (!mounted) return;
                                                  Messages.showSuccess(
                                                    'E-mail copiado',
                                                    context,
                                                  );
                                                },
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Ink(
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    color:
                                                        const Color(0xFFF7F1FF),
                                                    border: Border.all(
                                                      color: const Color(
                                                          0xFFE0D0FF),
                                                    ),
                                                  ),
                                                  child: const Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        Icons.copy_rounded,
                                                        size: 16,
                                                        color: _accent,
                                                      ),
                                                      SizedBox(width: 6),
                                                      Text(
                                                        'Copiar e-mail',
                                                        style: TextStyle(
                                                          fontFamily: 'Inter',
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: _accent,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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
