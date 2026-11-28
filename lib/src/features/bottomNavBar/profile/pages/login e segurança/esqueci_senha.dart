import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/core/ui/constants.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_action_dialog.dart';

class EsqueciSenha extends StatefulWidget {
  const EsqueciSenha({super.key});

  @override
  State<EsqueciSenha> createState() => _EsqueciSenhaState();
}

class _EsqueciSenhaState extends State<EsqueciSenha> {
  final emailEC = TextEditingController();

  Future<void> passwordReset() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailEC.text);
      if (!mounted) return;
      await ProfileActionDialog.showInfo(
        context: context,
        title: 'E-mail enviado',
        message:
            'Link de redefinição de senha enviado! Verifique sua caixa de entrada.',
        buttonLabel: 'Fechar',
      );
    } catch (e) {
      if (!mounted) return;
      await ProfileActionDialog.showInfo(
        context: context,
        title: 'Ops...',
        message: 'Não foi possível enviar o link. Verifique o e-mail informado.',
        buttonLabel: 'Fechar',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double firstContainer = (179 / 732) * screenHeight;
    final double voltarButtonWidth = (202 / 412) * screenWidth;
    final double voltarButtonHeight = (37 / 732) * screenHeight;
    final double enviarButtonWidth = (74 / 412) * screenWidth;
    final double enviarButtonHeight = (30 / 732) * screenHeight;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(
                  height: firstContainer,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        ImageConstants.serpentinae,
                      ),
                      const Text('festou\ncadastro'),
                      Image.asset(
                        ImageConstants.serpentinad,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(
                          hintText: 'Email',
                        ),
                        controller: emailEC,
                        obscureText: false,
                      ),
                      InkWell(
                        onTap: passwordReset,
                        child: Container(
                          alignment: Alignment.center,
                          width: enviarButtonWidth,
                          height: enviarButtonHeight,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 13, 46, 89),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: const Align(
                            alignment: Alignment.center,
                            child: Text(
                              'enviar código',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          alignment: Alignment.center,
                          width: voltarButtonWidth,
                          height: voltarButtonHeight,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 13, 46, 89),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'VOLTAR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
