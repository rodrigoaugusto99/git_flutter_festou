import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/constants.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/login/login_state.dart';
import 'package:festou/src/features/login/login_vm.dart';
import 'forgot_password_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final emailEC = TextEditingController();
  final passwordEC = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool isVisible = false;
  bool _isLoggingIn = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailEC.dispose();
    passwordEC.dispose();
    super.dispose();
  }

  bool validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      Messages.showError('Insira um e-mail', context);
      return false;
    }

    final emailRegExp = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegExp.hasMatch(value)) {
      Messages.showError('E-mail inválido', context);
      return false;
    }

    return true;
  }

  bool validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      Messages.showError('Insira sua senha', context);
      return false;
    }
    return true;
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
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
        controller: controller,
        obscureText: obscure,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _ink,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _muted,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          prefixIcon: Icon(icon, color: _accent, size: 20),
          suffixIcon: suffix,
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback? onTap,
    bool loading = false,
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
            child: loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.2,
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: Colors.white,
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
    final loginVM = ref.watch(loginVMProvider.notifier);

    ref.listen(loginVMProvider, (_, state) {
      switch (state) {
        case LoginState(status: LoginStateStatus.initial):
          break;
        case LoginState(status: LoginStateStatus.error, :final errorMessage?):
          Messages.showError(errorMessage, context);
          setState(() {
            isLoading = false;
          });
        case LoginState(status: LoginStateStatus.error):
          Messages.showError('E-mail ou senha inválidos', context);
          _isLoggingIn = false;
          setState(() {
            isLoading = false;
          });
          break;
        case LoginState(status: LoginStateStatus.invalidForm):
          Messages.showInfo('Formulário inválido', context);
          _isLoggingIn = false;
          setState(() {
            isLoading = false;
          });
          break;
        case LoginState(status: LoginStateStatus.userLogin):
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/emailVerification', (route) => false);
          _isLoggingIn = false;
          setState(() {
            isLoading = false;
          });
          break;
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF5B2B99),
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
                                  _inputField(
                                    controller: emailEC,
                                    hint: 'E-mail',
                                    icon: Icons.email_outlined,
                                  ),
                                  const SizedBox(height: 12),
                                  _inputField(
                                    controller: passwordEC,
                                    hint: 'Senha',
                                    icon: Icons.lock_outline_rounded,
                                    obscure: !isVisible,
                                    suffix: IconButton(
                                      onPressed: () => setState(
                                          () => isVisible = !isVisible),
                                      icon: Icon(
                                        isVisible
                                            ? Icons.visibility_rounded
                                            : Icons.visibility_off_rounded,
                                        color: _muted,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const ForgotPasswordPage(),
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: const Color(0xFFD8C4FF),
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Esqueci minha senha',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _primaryButton(
                                    label: 'Entrar',
                                    loading: isLoading,
                                    onTap: () {
                                      final isEmailValid =
                                          validateEmail(emailEC.text);
                                      if (!isEmailValid) return;
                                      final isPasswordValid =
                                          validatePassword(passwordEC.text);
                                      if (!isPasswordValid) return;
                                      setState(() => isLoading = true);
                                      loginVM.validateForm(
                                        context,
                                        formKey,
                                        emailEC,
                                        passwordEC,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Não tem conta?',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color:
                                              Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.of(context)
                                            .pushNamed('/register/user'),
                                        style: TextButton.styleFrom(
                                          foregroundColor: _accent,
                                          padding:
                                              const EdgeInsets.only(left: 4),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text(
                                          'Cadastre-se',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color:
                                              Colors.white.withOpacity(0.45),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10),
                                        child: Text(
                                          'OU',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            color:
                                                Colors.white.withOpacity(0.9),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color:
                                              Colors.white.withOpacity(0.45),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _isLoggingIn
                                          ? null
                                          : () async {
                                              setState(() {
                                                _isLoggingIn = true;
                                              });

                                              try {
                                                await loginVM
                                                    .loginWithGoogle(context);
                                              } catch (e) {
                                                Messages.showError(
                                                  'Erro ao logar com Google: $e',
                                                  context,
                                                );
                                              } finally {
                                                setState(() {
                                                  _isLoggingIn = false;
                                                });
                                              }
                                            },
                                      borderRadius: BorderRadius.circular(14),
                                      child: Ink(
                                        height: 50,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          color: Colors.white,
                                          border: Border.all(
                                            color: const Color(0xFFE0D0FF),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Image.asset(
                                              ImageConstants.googleLogo,
                                              width: 20,
                                              height: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              _isLoggingIn
                                                  ? 'Conectando...'
                                                  : 'Continuar com Google',
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                color: _ink,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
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
