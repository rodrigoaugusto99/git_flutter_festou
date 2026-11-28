import 'dart:ui';

import 'package:easy_mask/easy_mask.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/ui/constants.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/register/user/user_register_vm.dart';

class UserRegisterPage extends ConsumerStatefulWidget {
  const UserRegisterPage({super.key});

  @override
  ConsumerState<UserRegisterPage> createState() => _UserRegisterPageState();
}

class _UserRegisterPageState extends ConsumerState<UserRegisterPage> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final emailEC = TextEditingController();
  final cpfOuCnpjEC = TextEditingController();
  final nameEC = TextEditingController();
  final passwordEC = TextEditingController();
  final confirmPasswordEC = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isVisible = false;
  bool confirmIsVisible = false;

  @override
  void dispose() {
    emailEC.dispose();
    cpfOuCnpjEC.dispose();
    nameEC.dispose();
    passwordEC.dispose();
    confirmPasswordEC.dispose();
    super.dispose();
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffix,
    List<TextInputFormatter>? inputFormatters,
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
        validator: validator,
        inputFormatters: inputFormatters,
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
          errorStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          prefixIcon: Icon(icon, color: _accent, size: 20),
          suffixIcon: suffix,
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
    final userRegisterVM = ref.watch(userRegisterVmProvider.notifier);

    ref.listen(userRegisterVmProvider, (_, state) {
      switch (state) {
        case UserRegisterStateStatus.initial:
          break;
        case UserRegisterStateStatus.success:
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/emailVerification', (route) => false);
          setState(() {
            isLoading = false;
          });
        case UserRegisterStateStatus.registrationError:
          Messages.showError('Erro ao registrar usuário', context);
          setState(() {
            isLoading = false;
          });
        case UserRegisterStateStatus.formInvalid:
          Messages.showError('Formulário inválido', context);
          setState(() {
            isLoading = false;
          });
      }
    });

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
                  final logoWidth = constraints.maxWidth * 0.35;

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        Image.asset(
                          ImageConstants.festouLogo,
                          width: logoWidth,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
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
                                  'Cadastre-se',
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
                                  'Crie sua conta para começar a usar o Festou.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withOpacity(0.8),
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _inputField(
                                  controller: nameEC,
                                  hint: 'Nome',
                                  icon: Icons.person_outline_rounded,
                                  validator: userRegisterVM.validateName(),
                                ),
                                const SizedBox(height: 12),
                                _inputField(
                                  controller: cpfOuCnpjEC,
                                  hint: 'CPF / CNPJ',
                                  icon: Icons.badge_outlined,
                                  validator: userRegisterVM.validateCpf(),
                                  inputFormatters: [
                                    TextInputMask(
                                      mask: [
                                        '999.999.999-99',
                                        '99.999.999/9999-99'
                                      ],
                                      reverse: false,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _inputField(
                                  controller: emailEC,
                                  hint: 'E-mail',
                                  icon: Icons.email_outlined,
                                  validator: userRegisterVM.validateEmail(),
                                ),
                                const SizedBox(height: 12),
                                _inputField(
                                  controller: passwordEC,
                                  hint: 'Senha',
                                  icon: Icons.lock_outline_rounded,
                                  obscure: !isVisible,
                                  validator: userRegisterVM.validatePassword(),
                                  suffix: IconButton(
                                    onPressed: () =>
                                        setState(() => isVisible = !isVisible),
                                    icon: Icon(
                                      isVisible
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                      color: _muted,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _inputField(
                                  controller: confirmPasswordEC,
                                  hint: 'Confirme sua senha',
                                  icon: Icons.lock_outline_rounded,
                                  obscure: !confirmIsVisible,
                                  validator: userRegisterVM
                                      .confirmPassword(passwordEC),
                                  suffix: IconButton(
                                    onPressed: () => setState(() =>
                                        confirmIsVisible = !confirmIsVisible),
                                    icon: Icon(
                                      confirmIsVisible
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                      color: _muted,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                _actionButton(
                                  label: 'Cadastrar',
                                  loading: isLoading,
                                  onTap: () async {
                                    setState(() => isLoading = true);
                                    final response =
                                        await userRegisterVM.validateForm(
                                      context,
                                      formKey,
                                      emailEC,
                                      passwordEC,
                                      nameEC,
                                      cpfOuCnpjEC,
                                    );
                                    if (!response && mounted) {
                                      setState(() => isLoading = false);
                                    }
                                  },
                                ),
                                const SizedBox(height: 10),
                                _actionButton(
                                  label: 'Voltar',
                                  outlined: true,
                                  onTap: () =>
                                      Navigator.of(context).pushNamed('/login'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                        const SizedBox(height: 12),
                      ],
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
