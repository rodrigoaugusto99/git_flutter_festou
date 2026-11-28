// ignore_for_file: use_build_context_synchronously

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/helpers/keys.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/providers/application_providers.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/login%20e%20seguran%C3%A7a/widget/patternedButton.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/login%20e%20seguran%C3%A7a/widget/passwordField.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_action_dialog.dart';
import 'package:festou/src/features/login/forgot_password_page.dart';
import 'package:festou/src/services/auth_services.dart';
import 'package:festou/src/services/user_service.dart';
import 'package:lottie/lottie.dart';
import 'package:validatorless/validatorless.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginSeguranca extends ConsumerStatefulWidget {
  const LoginSeguranca({super.key});

  @override
  ConsumerState<LoginSeguranca> createState() => _LoginSegurancaState();
}

class _LoginSegurancaState extends ConsumerState<LoginSeguranca>
    with WidgetsBindingObserver {
  final TextEditingController novaSenhaController = TextEditingController();
  final TextEditingController confirmarSenhaController =
      TextEditingController();
  final TextEditingController senhaAtualController = TextEditingController();
  bool isPasswordVisible = false;

  @override
  void initState() {
    // Adiciona o observer para monitorar mudanças de ciclo de vida do widget
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void dispose() {
    novaSenhaController.dispose();
    confirmarSenhaController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      yourFunctionToBeCalled();
      displayAuthProviderList();
      setState(() {});
    });
  }

  void yourFunctionToBeCalled() {
    log("\nTela completamente construída!");
  }

  bool isUpdatingPassword = false;

  List<String> providers = [];

  Future<void> displayAuthProviderList() async {
    try {
      // Obtenha o usuário atualmente autenticado
      final user = FirebaseAuth.instance.currentUser!;
      providers = [];

      // Obtém a lista de provedores associados ao usuário
      for (UserInfo userInfo in user.providerData) {
        providers.add(userInfo.providerId);
      }

      // Exibe a lista de provedores
      log("\nProvedores associados ao usuário: $providers");
    } catch (e) {
      log("Erro ao obter a lista de provedores: $e");
    }
  }

  Widget buildGoogleWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              'lib/assets/images/logo_google.png',
              width: 24,
              height: 24,
            ),
            const SizedBox(
              width: 10,
            ),
            const Text("Google"),
          ],
        ),
        InkWell(
          onTap: () {},
          child: const Text(
            'Desvincular',
            style: TextStyle(
              color: Color(0XFF4300B1),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Future<bool> reauthentication(User user, String senhaAtual) async {
    try {
      if (providers.contains("google.com") && senhaAtual == '') {
        await AuthService(context: context).signInWithGoogle();
        return true; // Retorna true se a reautenticação foi bem-sucedida
      } else {
        // Reautentica o usuário com a nova senha
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: senhaAtual,
        );
        await user.reauthenticateWithCredential(credential);
        return true; // Retorna true se a reautenticação foi bem-sucedida
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential') {
        await ProfileActionDialog.showInfo(
          context: context,
          title: 'Ops...',
          message: 'Senha atual inválida!',
          buttonLabel: 'Fechar',
        );
        return false;
      } else {
        await ProfileActionDialog.showInfo(
          context: context,
          title: 'Ops...',
          message: 'Não foi possível reautenticar. Refaça o login!',
          buttonLabel: 'Fechar',
        );
        log('Erro ao reautenticar: $e');
        return false;
      }
    }
  }

  Future<void> _showRegisterPasswordAfterUnlink(User user) async {
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return ProfileActionDialog.shell(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'lib/assets/animations/info.json',
                width: 80,
                height: 80,
                repeat: false,
              ),
              const SizedBox(height: 8),
              ProfileActionDialog.titleText('Cadastrar senha'),
              const SizedBox(height: 8),
              ProfileActionDialog.bodyText(
                'Agora você deve cadastrar uma senha para login com e-mail.',
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: newPasswordController,
                label: 'Nova senha',
              ),
              const SizedBox(height: 12),
              PasswordField(
                controller: confirmPasswordController,
                label: 'Confirmar senha',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ProfileActionDialog.secondaryButton(
                      label: 'Cancelar',
                      onTap: () => Navigator.of(dialogContext).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ProfileActionDialog.primaryButton(
                      label: 'Cadastrar',
                      onTap: () async {
                        final newPassword =
                            newPasswordController.text.trim();
                        final confirmPassword =
                            confirmPasswordController.text.trim();

                        if (newPassword.isEmpty || confirmPassword.isEmpty) {
                          await ProfileActionDialog.showInfo(
                            context: dialogContext,
                            title: 'Ops...',
                            message: 'Os campos não podem estar vazios!',
                            buttonLabel: 'Fechar',
                          );
                          return;
                        }
                        if (newPassword.length < 6) {
                          await ProfileActionDialog.showInfo(
                            context: dialogContext,
                            title: 'Ops...',
                            message:
                                'A senha deve conter no mínimo 6 caracteres!',
                            buttonLabel: 'Fechar',
                          );
                          return;
                        }
                        if (newPassword != confirmPassword) {
                          await ProfileActionDialog.showInfo(
                            context: dialogContext,
                            title: 'Ops...',
                            message: 'As senhas não coincidem!',
                            buttonLabel: 'Fechar',
                          );
                          return;
                        }

                        try {
                          await user.updatePassword(newPassword);
                          await user.unlink('google.com');
                          if (mounted) {
                            setState(() => displayAuthProviderList());
                            Navigator.of(dialogContext).pop();
                            Messages.showSuccess(
                              'Senha cadastrada e Google desvinculado com sucesso!',
                              context,
                            );
                          }
                        } on FirebaseAuthException catch (e) {
                          log('Erro ao cadastrar senha: ${e.code}, ${e.message}');
                          await ProfileActionDialog.showInfo(
                            context: dialogContext,
                            title: 'Ops...',
                            message:
                                'Erro ao cadastrar senha: ${e.message ?? e.code}',
                            buttonLabel: 'Fechar',
                          );
                        } catch (e) {
                          log('Erro desconhecido ao cadastrar senha: $e');
                          await ProfileActionDialog.showInfo(
                            context: dialogContext,
                            title: 'Ops...',
                            message: 'Erro desconhecido ao cadastrar senha.',
                            buttonLabel: 'Fechar',
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    newPasswordController.dispose();
    confirmPasswordController.dispose();
  }

  Future<void> areYouSureAboutDisconnect(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final providersData = user?.providerData;
    bool onlyGoogle = false;

    if (user == null) {
      log('Usuário não autenticado');
      return;
    }

    if (providersData!.length == 1 &&
        providersData[0].providerId == "google.com") {
      onlyGoogle = true;
    }

    if (!providers.contains("google.com")) {
      log('O usuário não possui o provedor Google associado.');
      return;
    }

    final confirmed = await ProfileActionDialog.showConfirm(
      context: context,
      title: 'Desvinculação',
      message: onlyGoogle
          ? 'O Google é seu único provedor. Se você desvincular, precisará configurar uma senha para continuar acessando sua conta.'
          : 'Tem certeza de que deseja desvincular o Google? O login só poderá ser realizado via e-mail e senha.',
      confirmLabel: 'Desvincular',
      confirmKey: Keys.kDialogConfirm,
    );

    if (confirmed != true) return;

    final ok = await reauthentication(user, '');
    if (!ok) return;

    if (onlyGoogle) {
      await _showRegisterPasswordAfterUnlink(user);
    } else {
      await user.unlink('google.com');
      if (mounted) {
        setState(() => displayAuthProviderList());
        Messages.showSuccess(
          'Conta do Google desvinculada com sucesso!',
          context,
        );
      }
    }
  }

  //validação senha
  FormFieldValidator<String> validatePassword() {
    return Validatorless.multiple([
      Validatorless.required('Senha obrigatória'),
      Validatorless.min(6, 'Senha deve ter no mínimo 6 caracteres'),
      (value) {
        if (!RegExp(r'^(?=.*[A-Z])').hasMatch(value!)) {
          return 'Senha deve conter pelo menos uma letra maiúscula';
        }
        if (!RegExp(r'^(?=.*[a-z])').hasMatch(value)) {
          return 'Senha deve conter pelo menos uma letra minúscula';
        }
        if (!RegExp(r'^(?=.*\d)').hasMatch(value)) {
          return 'Senha deve conter pelo menos um número';
        }
        if (!RegExp(r'^(?=.*[@$!%*?&])').hasMatch(value)) {
          return 'Senha deve conter pelo menos um caractere especial (@, \$, !, %, *, ?, &)';
        }
        return null;
      },
    ]);
  }

  Future<void> vincularContaGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn(
      scopes: ['email', 'profile'],
    ).signIn();

    // Obtain the auth details from the request
    final GoogleSignInAuthentication? googleAuth =
        await googleUser?.authentication;

    if (googleAuth == null) {
      Messages.showError('Falha na autenticação com o Google', context);
      throw Exception('Google auth failed');
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    try {
      final userCredential = await FirebaseAuth.instance.currentUser
          ?.linkWithCredential(credential);

      // Se chegou até aqui, a vinculação foi bem-sucedida
      if (userCredential != null) {
        // Recarrega o usuário para obter os dados atualizados
        await FirebaseAuth.instance.currentUser?.reload();

        // Atualiza a lista de provedores
        setState(() {
          displayAuthProviderList();
        });

        Messages.showSuccess('Conta do Google vinculada com sucesso!', context);
      }
    } on FirebaseAuthException catch (e) {
      log('Erro ao vincular conta do Google: ${e.code}, ${e.message}');
      String errorMessage = 'Erro ao vincular conta do Google';

      switch (e.code) {
        case "provider-already-linked":
          errorMessage = "A conta do Google já está vinculada.";
          break;
        case "invalid-credential":
          errorMessage = "Credencial do Google inválida.";
          break;
        case "credential-already-in-use":
          errorMessage =
              "Esta conta do Google já está sendo usada por outro usuário.";
          break;
        case "email-already-in-use":
          errorMessage = "Este e-mail já está sendo usado por outro usuário.";
          break;
        case "account-exists-with-different-credential":
          errorMessage =
              "Já existe uma conta com este e-mail usando outro método de login.";
          break;
        default:
          errorMessage = "Erro desconhecido ao vincular conta do Google.";
      }

      Messages.showError(errorMessage, context);
    } catch (e) {
      log('Erro desconhecido ao vincular conta do Google: $e');
      Messages.showError('Erro desconhecido ao vincular conta do Google', context);
    }
  }

  final formKey = GlobalKey<FormState>();

//confirmação senha
  FormFieldValidator<String> confirmPassword(TextEditingController passwordEC) {
    return Validatorless.multiple([
      Validatorless.required('Confirme sua senha'),
      Validatorless.min(6, 'Senha deve ter no minimo 6 caracteres'),
      Validatorless.compare(passwordEC, 'Senha precisam ser iguais')
    ]);
  }

  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'RedHatDisplay',
        fontWeight: FontWeight.w800,
        fontSize: 16,
        letterSpacing: -0.2,
        color: _ink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(),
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
                          'Login e segurança',
                          style: TextStyle(
                            fontFamily: 'RedHatDisplay',
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            letterSpacing: -0.4,
                            color: _ink,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Senha, contas vinculadas e exclusão',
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
                      color: const Color(0xFFF7F1FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: _accent,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('Login'),
                      const SizedBox(height: 8),
                      PatternedButton(
                  widget: const Icon(
                    Icons.lock_rounded,
                    color: _accent,
                    size: 20,
                  ),
                  title: 'Senha',
                  textButton: !isUpdatingPassword ? 'Atualizar' : 'Cancelar',
                  onTap: () {
                    setState(() {
                      isUpdatingPassword = !isUpdatingPassword;
                    });
                  },
                ),
                if (isUpdatingPassword) ...[
                  Column(
                    key: const ValueKey('updatePasswordFields'),
                    children: [
                      if (providers.contains("password")) ...[
                        PasswordField(
                          controller: senhaAtualController,
                          label: 'Senha atual',
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            InkWell(
                                onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return const ForgotPasswordPage();
                                        },
                                      ),
                                    ),
                                child: const Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 4.0),
                                  child: Text(
                                    'Esqueci minha senha',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: _accent,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      PasswordField(
                        validator: validatePassword(),
                        controller: novaSenhaController,
                        label: 'Nova Senha',
                      ),
                      PasswordField(
                        validator: confirmPassword(confirmarSenhaController),
                        controller: confirmarSenhaController,
                        label: 'Confirmar Senha',
                      ),
                      const SizedBox(height: 0),
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () async {
                            final user = FirebaseAuth.instance.currentUser;
                            if (user != null) {
                              try {
                                String novaSenha = novaSenhaController.text;
                                String confirmarSenha =
                                    confirmarSenhaController.text;
                                String senhaAtual = '';
                                bool itsRegister = true;

                                if (providers.contains("password")) {
                                  senhaAtual = senhaAtualController.text;
                                  itsRegister = false;
                                }
                                if (formKey.currentState?.validate() == false) {
                                  return;
                                }

                                if (novaSenha.isEmpty ||
                                    confirmarSenha.isEmpty) {
                                  await ProfileActionDialog.showInfo(
                                    context: context,
                                    title: 'Ops...',
                                    message: 'As senhas não podem estar vazias!',
                                    buttonLabel: 'Fechar',
                                  );
                                  return;
                                }

                                if (novaSenha != confirmarSenha) {
                                  await ProfileActionDialog.showInfo(
                                    context: context,
                                    title: 'Ops...',
                                    message: 'As senhas não coincidem!',
                                    buttonLabel: 'Fechar',
                                  );
                                  return;
                                }

                                if (senhaAtual.isNotEmpty || itsRegister) {
                                  // Verifica se a reautenticação foi bem-sucedida
                                  bool reauthenticated =
                                      await reauthentication(user, senhaAtual);
                                  if (!reauthenticated) {
                                    return; // Se falhou na reautenticação, retorna sem continuar
                                  }

                                  // Atualiza a senha do usuário
                                  await user.updatePassword(novaSenha);

                                  Messages.showSuccess(
                                    providers.contains("password")
                                        ? 'Senha atualizada com sucesso.'
                                        : 'Senha cadastrada com sucesso.',
                                    context,
                                  );

                                  setState(() {
                                    isUpdatingPassword = false;
                                  });

                                  // Recarregar a página atual
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (BuildContext context) =>
                                            super.widget),
                                  );
                                } else {
                                  await ProfileActionDialog.showInfo(
                                    context: context,
                                    title: 'Ops...',
                                    message: 'É necessário informar a senha atual!',
                                    buttonLabel: 'Fechar',
                                  );
                                  return;
                                }
                              } on FirebaseAuthException catch (e) {
                                if (e.code == 'weak-password') {
                                  await ProfileActionDialog.showInfo(
                                    context: context,
                                    title: 'Ops...',
                                    message: 'A senha fornecida é muito fraca!',
                                    buttonLabel: 'Fechar',
                                  );
                                } else {
                                  log('Erro ao atualizar a senha: ${e.code}, ${e.message}');
                                }
                              } catch (e) {
                                log('Erro desconhecido ao atualizar a senha: $e');
                              }
                            }
                          },
                          child: Text(
                            providers.contains("password")
                                ? 'Alterar senha'
                                : 'Cadastrar senha',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        ),
                      ),
                    ],
                  )
                ],
                const SizedBox(height: 22),
                _sectionTitle('Contas sociais'),
                const SizedBox(height: 8),
                providers.contains("google.com")
                    ? PatternedButton(
                        widget: Image.asset(
                          'lib/assets/images/logo_google.png',
                          width: 18,
                          height: 18,
                        ),
                        title: 'Google',
                        textButton: 'Desvincular',
                        onTap: () async {
                          final user = FirebaseAuth.instance.currentUser;
                          if (user != null) {
                            try {
                              await areYouSureAboutDisconnect(context);

                              // Recarrega o usuário
                              await FirebaseAuth.instance.currentUser?.reload();
                            } on FirebaseAuthException catch (e) {
                              log('Erro ao desvincular conta do Google: ${e.message}');
                            } catch (e) {
                              log('Erro desconhecido ao desvincular conta do Google: $e');
                            }
                          }
                        },
                      )
                    : Container(),
                providers.isEmpty ||
                        (providers.length == 1 &&
                            providers.contains("password"))
                    ? PatternedButton(
                        widget: const Icon(
                          Icons.link_rounded,
                          color: _accent,
                          size: 20,
                        ),
                        title: 'Nenhuma conta vinculada',
                        onTap: () => vincularContaGoogle(),
                        textButton: 'Vincular')
                    : Container(),
                const SizedBox(height: 22),
                _sectionTitle('Conta'),
                const SizedBox(height: 8),
                PatternedButton(
                    widget: const Icon(
                      Icons.delete_forever_rounded,
                      color: _accent,
                      size: 20,
                    ),
                    title: 'Excluir minha conta',
                    textButton: 'Excluir',
                    onTap: () async {
                      final user = FirebaseAuth.instance.currentUser;

                      if (user != null) {
                        final confirmed = await ProfileActionDialog.showConfirm(
                          context: context,
                          title: 'Exclusão de Conta',
                          message:
                              'Sua conta será excluída e todos os seus dados serão perdidos, '
                              'sem possibilidade de recuperação. Deseja continuar?',
                          confirmLabel: 'Excluir',
                          confirmKey: Keys.kDialogConfirm,
                          danger: true,
                        );
                        if (confirmed != true) return;

                        if (!providers.contains("password")) {
                          await ProfileActionDialog.showInfo(
                            context: context,
                            title: 'Ops...',
                            message:
                                'É necessário possuir uma senha cadastrada para prosseguir com exclusão de conta!',
                            buttonLabel: 'Ok',
                          );
                          return;
                        }

                        // Primeiro validar se não há contrato ativo ou espaço cadastrado
                        final userModel =
                            await UserService().getCurrentUserModel();

                        final queryReservationsSnapshot = await FirebaseFirestore
                            .instance
                            .collection('reservations')
                            .where('client_id', isEqualTo: userModel!.uid)
                            .where('selectedFinalDate',
                                isGreaterThan: DateTime.now())
                            .limit(1)
                            .get(); // Limita para apenas verificar se existe um contrato ativo
                        if (queryReservationsSnapshot.docs.isNotEmpty) {
                          await ProfileActionDialog.showInfo(
                            context: context,
                            title: 'Não permitido!',
                            message: 'O usuário possui reservas em aberto.',
                            buttonLabel: 'Ok',
                          );
                          return;
                        }

                        final querySpacesSnapshot = await FirebaseFirestore
                            .instance
                            .collection('spaces')
                            .where('user_id', isEqualTo: userModel.uid)
                            .where('deletedAt', isNull: true)
                            .limit(1)
                            .get(); // Limita para apenas verificar se existe um espaço cadastrado

                        if (querySpacesSnapshot.docs.isNotEmpty) {
                          await ProfileActionDialog.showInfo(
                            context: context,
                            title: 'Ops...',
                            message: 'O usuário possui espaço cadastrado!',
                            buttonLabel: 'Ok',
                          );
                          return;
                        }

                        final passwordController = TextEditingController();
                        final passwordConfirmed = await showDialog<bool>(
                          context: context,
                          barrierDismissible: false,
                          builder: (dialogContext) {
                            return ProfileActionDialog.shell(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ProfileActionDialog.titleText(
                                      'Exclusão de Conta'),
                                  const SizedBox(height: 8),
                                  ProfileActionDialog.bodyText(
                                      'Confirme sua senha para prosseguir'),
                                  const SizedBox(height: 16),
                                  PasswordField(
                                    controller: passwordController,
                                    label: 'Senha',
                                    padding: 0,
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(
                                        child:
                                            ProfileActionDialog.secondaryButton(
                                          label: 'Cancelar',
                                          onTap: () => Navigator.of(dialogContext)
                                              .pop(false),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ProfileActionDialog.primaryButton(
                                          label: 'Confirmar',
                                          danger: true,
                                          onTap: () => Navigator.of(dialogContext)
                                              .pop(true),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );

                        final password = passwordController.text;
                        passwordController.dispose();
                        if (passwordConfirmed != true) return;

                        try {
                          // Reautentica o usuário antes de excluir a conta
                          AuthCredential credential =
                              EmailAuthProvider.credential(
                            email: userModel.email,
                            password: password,
                          );
                          await user.reauthenticateWithCredential(credential);

                          // Exclui a conta do usuário após a reautenticação
                          await user.delete();

                          await ref
                              .read(userFirestoreRepositoryProvider)
                              .deleteUserDocument(user);
                          ref.read(logoutProvider.future);
                          log('Conta excluída com sucesso.');
                        } on FirebaseAuthException catch (e) {
                          if (e.code == 'invalid-credential') {
                            await ProfileActionDialog.showInfo(
                              context: context,
                              title: 'Ops...',
                              message: 'Senha atual inválida!',
                              buttonLabel: 'Fechar',
                            );
                          }
                          log('Erro ao excluir a conta: ${e.code}, ${e.message}');
                        } catch (e) {
                          log('Erro desconhecido ao excluir a conta: $e');
                        }
                      } else {
                        log('Usuário não autenticado');
                      }
                    }),
                    ],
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
