import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:festou/src/core/providers/application_providers.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/logout_dialog.dart';
import 'package:festou/src/features/login/login_page.dart';
import 'package:intl/intl.dart';

class ServiceTermsPage extends ConsumerStatefulWidget {
  final bool duringLogin;

  const ServiceTermsPage({super.key, this.duringLogin = false});

  @override
  ConsumerState<ServiceTermsPage> createState() => _ServiceTermsPageState();
}

class _ServiceTermsPageState extends ConsumerState<ServiceTermsPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final String serviceTermsHtml = '''
  <h1>Termos de Serviço do Festou</h1>
  <h2>1. Introdução</h2>
  <p>Bem-vindo ao Festou. Estes Termos de Serviço regem o uso de nosso aplicativo móvel para aluguel de espaços para eventos. Ao utilizar nosso aplicativo, você concorda com estes termos. Se você não concorda com qualquer parte destes termos, não deve usar o Festou.</p>
  <h2>2. Definições</h2>
  <p><strong>Usuário:</strong> Qualquer pessoa que se cadastra no Festou, podendo ser um Locatário ou Locador.<br>
  <strong>Locatário:</strong> Usuário que aluga espaços para realizar eventos.<br>
  <strong>Locador:</strong> Usuário que disponibiliza espaços para aluguel.<br>
  <strong>Serviço:</strong> Mediação de contratos de aluguel de espaços para eventos através do aplicativo Festou.</p>
  <h2>3. Cadastro</h2>
  <p>Para utilizar o Festou, o usuário deve fornecer as seguintes informações:<br>
  Nome completo<br>
  CPF ou CNPJ<br>
  Telefone<br>
  E-mail<br>
  Endereço completo<br>
  Senha<br>
  Ao se cadastrar, o usuário automaticamente assume o papel de Locatário.</p>
  <h2>4. Migração de Locatário para Locador</h2>
  <p>O usuário pode solicitar a migração para Locador. Poderá ser solicitado ao Locador fornecer informações adicionais e documentos que comprovem a propriedade ou direito de uso do espaço. A migração está sujeita à aprovação da equipe do Festou.</p>
  <h2>5. Uso do Serviço</h2>
  <p>O Festou atua apenas como intermediário, facilitando a comunicação e os contratos de aluguel entre Locatários e Locadores. O Festou não possui, gerencia ou aluga diretamente os espaços disponíveis.</p>
  <h2>6. Obrigações dos Usuários</h2>
  <p><strong>Locatários:</strong> Devem cumprir todas as regras do espaço alugado e realizar o pagamento conforme acordado.<br>
  <strong>Locadores:</strong> Devem garantir que os espaços estejam em condições adequadas para o uso e cumprir com as obrigações contratuais.</p>
  <h2>7. Pagamentos</h2>
  <p>Todos os pagamentos são realizados através do aplicativo Festou. O Festou cobra uma taxa de serviço sobre o valor do aluguel, que será detalhada no momento da contratação.</p>
  <h2>8. Cancelamentos e Reembolsos</h2>
  <p>Políticas de cancelamento e reembolso variam de acordo com o Locador e devem ser claramente especificadas no contrato de aluguel. Em caso de cancelamento, o Festou retém a taxa de serviço.</p>
  <h2>9. Responsabilidades</h2>
  <p>O Festou não se responsabiliza por danos, perdas ou problemas decorrentes do uso dos espaços alugados. O usuário é responsável por fornecer informações verídicas e atualizadas no aplicativo.</p>
  <h2>10. Privacidade</h2>
  <p>Coletamos e utilizamos informações pessoais conforme nossa Política de Privacidade, disponível no aplicativo. As informações dos usuários são protegidas e não são compartilhadas com terceiros sem consentimento.</p>
  <h2>11. Modificações nos Termos</h2>
  <p>O Festou pode alterar estes Termos de Serviço a qualquer momento. As alterações serão notificadas aos usuários, que devem aceitar os novos termos para continuar utilizando o serviço.</p>
  <h2>12. Resolução de Disputas</h2>
  <p>Em caso de disputas entre usuários, o Festou pode mediar a situação, mas não é obrigado a resolver o conflito. Disputas legais serão resolvidas conforme as leis vigentes no país de operação do usuário.</p>
  <h2>13. Disposições Gerais</h2>
  <p>Estes Termos de Serviço constituem o acordo completo entre o usuário e o Festou. Caso alguma disposição destes termos seja considerada inválida, as demais disposições continuarão em pleno vigor e efeito.</p>
  <h2>14. Contato</h2>
  <p>Para dúvidas ou suporte, entre em contato através do suporte@festou.com.<br>
  Última atualização: 20/06/2024</p>
  ''';

  bool _isAccepted = false;
  DateTime? _acceptedAt;

  @override
  void initState() {
    super.initState();
    _fetchServiceTermsAcceptance();
  }

  DateTime? _parseAcceptedAt(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  void _fetchServiceTermsAcceptance() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final usersCollection = FirebaseFirestore.instance.collection('users');
      final userQuery =
          await usersCollection.where('uid', isEqualTo: currentUser.uid).get();
      if (userQuery.docs.isNotEmpty) {
        final userDoc = userQuery.docs.first;
        final userData = userDoc.data();
        setState(() {
          _isAccepted = userData['service_terms_acceptance'] ?? false;
          _acceptedAt = _isAccepted
              ? _parseAcceptedAt(userData['service_terms_accepted_at'])
              : null;
        });
      }
    }
  }

  void _updateServiceTermsAcceptance(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final usersCollection = FirebaseFirestore.instance.collection('users');
      final userQuery =
          await usersCollection.where('uid', isEqualTo: currentUser.uid).get();
      if (userQuery.docs.isNotEmpty) {
        final userDocRef = usersCollection.doc(userQuery.docs.first.id);

        if (_isAccepted) {
          try {
            final now = DateTime.now();
            final payload = <String, dynamic>{
              'service_terms_acceptance': true,
            };
            if (_acceptedAt == null) {
              payload['service_terms_accepted_at'] = Timestamp.fromDate(now);
            }
            await userDocRef.set(payload, SetOptions(merge: true));
            if (_acceptedAt == null) {
              setState(() => _acceptedAt = now);
            }
            Messages.showSuccess('Aceite atualizado com sucesso', context);
            if (!widget.duringLogin) {
              Navigator.of(context).pop(false);
            } else {
              Navigator.of(context).pushReplacementNamed('/auth');
            }
          } catch (e) {
            Messages.showError('Erro ao salvar, tente novamente: $e', context);
          }
        } else {
          bool? confirmLogout = await LogoutDialog.show(
            context: context,
            ref: ref,
            triggerLogoutOnConfirm: true,
            message:
                'Não aceitar os Termos de Serviço resultará no seu logout. Deseja continuar?',
          );

          if (confirmLogout == true) {
            await userDocRef.set(
              {
                'service_terms_acceptance': false,
                'service_terms_accepted_at': FieldValue.delete(),
              },
              SetOptions(merge: true),
            );
            await FirebaseAuth.instance.signOut();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginPage()),
              (Route<dynamic> route) => false,
            );
          }
        }
      }
    }
  }

  Map<String, Style> get _htmlStyles => {
        'body': Style(
          fontFamily: 'Inter',
          fontSize: FontSize(13.0),
          color: _ink,
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
        ),
        'p': Style(
          fontFamily: 'Inter',
          fontSize: FontSize(13.0),
          color: _ink,
          lineHeight: const LineHeight(1.45),
          margin: Margins.only(bottom: 10),
        ),
        'h1': Style(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: FontSize(18.0),
          color: _ink,
          margin: Margins.only(bottom: 10, top: 4),
        ),
        'h2': Style(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: FontSize(15.0),
          color: _accent,
          margin: Margins.only(bottom: 8, top: 12),
        ),
        'strong': Style(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          color: _ink,
        ),
      };

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          if (!widget.duringLogin)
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
            )
          else
            const SizedBox(width: 48),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Termos de serviço',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Regras de uso do Festou',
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
              Icons.description_rounded,
              color: _accent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required VoidCallback onTap,
    bool outlined = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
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
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: outlined ? _accent : Colors.white,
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
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE8DFF8)),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Html(
                        data: serviceTermsHtml,
                        style: _htmlStyles,
                      ),
                      if (_isAccepted && _acceptedAt != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F1FF),
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: const Color(0xFFE0D0FF)),
                          ),
                          child: Text(
                            'Este termo foi aceito dia ${DateFormat('dd/MM/yyyy').format(_acceptedAt!)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  top: BorderSide(color: Color(0xFFE8DFF8)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() => _isAccepted = !_isAccepted);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _isAccepted,
                              activeColor: _accent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              onChanged: (bool? value) {
                                setState(() {
                                  _isAccepted = value ?? false;
                                });
                              },
                            ),
                            const Expanded(
                              child: Text(
                                'Li e aceito os termos de serviço',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _actionButton(
                      label: 'Salvar',
                      onTap: () => _updateServiceTermsAcceptance(context),
                    ),
                    if (widget.duringLogin) ...[
                      const SizedBox(height: 10),
                      _actionButton(
                        label: 'Cancelar',
                        outlined: true,
                        onTap: () async {
                          await FirebaseAuth.instance.signOut();
                          ref.invalidate(userFirestoreRepositoryProvider);
                          ref.invalidate(userAuthRepositoryProvider);
                          ref.read(logoutProvider.future);
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const LoginPage()),
                            (Route<dynamic> route) => false,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
