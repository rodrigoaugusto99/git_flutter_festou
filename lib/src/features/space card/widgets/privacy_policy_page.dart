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

class PrivacyPolicyPage extends ConsumerStatefulWidget {
  final bool duringLogin;

  const PrivacyPolicyPage({super.key, this.duringLogin = false});

  @override
  ConsumerState<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends ConsumerState<PrivacyPolicyPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final String privacyPolicyHtml = '''
  <h1>Política de Privacidade do Festou</h1>
  <p>A presente Política de Privacidade contém informações sobre a coleta, uso, armazenamento, tratamento e proteção dos dados pessoais dos usuários e/ou visitantes do Festou, com a finalidade de demonstrar absoluta transparência quanto ao assunto e esclarecer a todos os interessados sobre os tipos de dados que são coletados, os motivos da coleta e a forma como os usuários podem gerenciar ou excluir suas informações pessoais.</p>
  <p>O Festou foi desenvolvido e seus serviços são fornecidos pela Festou Corporation – CNPJ 12.345.678/0009-01, sendo assim, portanto, sua proprietária e detentora de todos os seus direitos.</p>
  <p>O presente documento foi elaborado em conformidade com a Lei Geral de Proteção de Dados Pessoais (Lei nº 13.709/18), o Marco Civil da Internet (Lei nº 12.965/14) e o Regulamento da UE nº 2016/6790. Este documento poderá ser atualizado em decorrência de eventual atualização normativa, razão pela qual se convida o usuário a consultar periodicamente esta seção.</p>
  <p>Ao utilizar os serviços fornecidos pelo Festou, de forma expressa e formal, o usuário concordará com a coleta e uso de suas informações pessoais nos limites e formas estabelecidas nesta Política de Privacidade.</p>
  <p>Toda e qualquer informação pessoal coletada pelo Festou será utilizada somente para o serviço em si e com o intuito de proporcionar melhorias ao Sistema. As informações coletadas não serão utilizadas ou mesmo compartilhadas com terceiros, excetuando-se as condições aqui previstas.</p>
  <p>Os termos usados ​​nesta Política de Privacidade têm os mesmos significados que os nossos Termos e Condições, que estão acessíveis nos aplicativos, a menos que definido de outra forma nesta Política de Privacidade.</p>
  <h2>Coleta e Utilização de Informações</h2>
  <p>Ao utilizar o Festou, será exigido que o usuário forneça informações de identificação pessoal, tais como, mas não se limitando a, nome completo, endereço eletrônico (e-mail), cidade de residência, CPF/CNPJ, telefone e endereço completo. Todos estes dados (informações pessoais) solicitados serão retidos na base do Festou e receberão o devido tratamento, conforme esta Política de Privacidade.</p>
  <p>O Festou poderá utilizar serviços de terceiros, que por sua vez podem realizar coletas de dados (informações pessoais) conforme suas políticas de privacidade.</p>
  <h2>Dados de Log</h2>
  <p>Caso ocorra algum erro ou instabilidade na utilização do Festou, serão coletados dados e informações (através de produtos de terceiros) em seu dispositivo móvel (telefone celular) chamados de Log Data. Esses dados de registro podem incluir informações como o endereço do protocolo de Internet ("IP") do seu dispositivo móvel, nome do dispositivo, versão do sistema operacional, configuração do aplicativo, hora e data de uso e outras estatísticas.</p>
  <h2>Cookies</h2>
  <p>O Festou não utiliza de forma direta cookies, entretanto, poderão eventualmente ser utilizados por terceiros ou mesmo bibliotecas com o objetivo de coletar informações que permitam a melhora de seus serviços. O usuário do Festou sempre terá a opção de aceitar ou recusar esses cookies, bem como ser informado sobre o momento em que um cookie será enviado ao seu dispositivo. Importante informar que, caso decida pela recusa dos cookies, poderá haver a possibilidade de não usufruir da totalidade dos serviços do Festou. Cookies são arquivos com uma pequena quantidade de dados que são comumente usados ​​como identificadores exclusivos anônimos. Eles são enviados para o seu navegador a partir dos sites que você visita e são armazenados na memória interna do seu dispositivo.</p>
  <h2>Provedores de Serviço</h2>
  <p>O Festou, para seu perfeito funcionamento e constante aprimoramento, poderá contar com serviços prestados por terceiros (pessoas físicas e/ou jurídicas). Estes terceiros (pessoas físicas e/ou jurídicas) terão acesso às informações pessoais dos usuários do Festou, condição necessária para que possam executar suas atribuições contratadas. Todos estes terceiros (pessoas físicas e/ou jurídicas) envolvidos no Festou são formalmente contratados e proibidos de divulgar ou mesmo utilizar as informações dos usuários para outro fim, que não o estritamente constante no escopo de seus contratos.</p>
  <h2>Segurança</h2>
  <p>[Nome da Empresa] valoriza a confiança concedida por cada usuário do Festou e garante que nunca deixará de medir esforços para proteger desde o dado mais sensível até aquele menos relevante, empregando todos os meios lícitos e disponíveis em tal proteção. Entretanto, sabemos que não existe nenhum método de transmissão pela internet, ou método de armazenamento eletrônico 100% seguro e confiável, razão pela qual, situações excepcionais poderão ocorrer, mas mesmo nessas atuaremos da melhor e mais eficiente forma possível.</p>
  <h2>Links para Outros Sites</h2>
  <p>O Festou poderá conter links de direcionamento para outros sites, de propriedade de terceiros. Recomendamos que o usuário revise as Políticas de Privacidade destes sites de terceiros. [Nome da Empresa] não possui controle ou gestão sobre estes sites de terceiros, portanto, não poderá ser responsabilizada por eventual utilização inadequada dos dados pessoais dos usuários por parte destes terceiros.</p>
  <h2>Privacidade Infantil</h2>
  <p>O Festou, por sua própria natureza, é direcionado a usuários que tenham 16 (dezesseis) anos ou mais. Não haverá coleta intencional de dados pessoais de usuários que tenham menos de 16 (dezesseis) anos. Caso seja descoberto que o usuário cadastrado não preenche este requisito, haverá sua imediata exclusão e eliminação completa de todos os seus dados fornecidos em nossa base. Se o responsável legal de algum usuário com menos de 16 (dezesseis) anos tiver conhecimento de que seus dados estão em nossas bases, poderá nos contactar imediatamente para que as necessárias medidas sejam adotadas.</p>
  <h2>Alterações nesta Política de Privacidade</h2>
  <p>Esta Política de Privacidade poderá ser atualizada a qualquer tempo. Cada usuário do Festou será notificado quando ocorrerem alterações nesta Política de Privacidade.</p>
  <h2>Contate-nos</h2>
  <p>Se você tiver alguma dúvida ou sugestão sobre nossa Política de Privacidade, não hesite em nos contatar em fale-conosco@festou.com.br.</p>
  <p>Esta Política de Privacidade é efetiva desde 20/06/2024.</p>
  ''';

  bool _isAccepted = false;
  DateTime? _acceptedAt;

  @override
  void initState() {
    super.initState();
    _fetchPrivacyPolicyAcceptance();
  }

  DateTime? _parseAcceptedAt(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  void _fetchPrivacyPolicyAcceptance() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final usersCollection = FirebaseFirestore.instance.collection('users');
      final userQuery =
          await usersCollection.where('uid', isEqualTo: currentUser.uid).get();
      if (userQuery.docs.isNotEmpty) {
        final userDoc = userQuery.docs.first;
        final userData = userDoc.data();
        setState(() {
          _isAccepted = userData['privacy_policy_acceptance'] ?? false;
          _acceptedAt = _isAccepted
              ? _parseAcceptedAt(userData['privacy_policy_accepted_at'])
              : null;
        });
      }
    }
  }

  void _updatePrivacyPolicyAcceptance(BuildContext context) async {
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
              'privacy_policy_acceptance': true,
            };
            if (_acceptedAt == null) {
              payload['privacy_policy_accepted_at'] = Timestamp.fromDate(now);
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
                'Desmarcar essa opção resultará no seu logout. Deseja continuar?',
          );

          if (confirmLogout == true) {
            await userDocRef.set(
              {
                'privacy_policy_acceptance': false,
                'privacy_policy_accepted_at': FieldValue.delete(),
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
                  'Política de privacidade',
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
                  'Como tratamos seus dados',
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
              Icons.privacy_tip_rounded,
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
                        data: privacyPolicyHtml,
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
                            'Esta política foi aceita dia ${DateFormat('dd/MM/yyyy').format(_acceptedAt!)}',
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
                                'Li e aceito a política de privacidade',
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
                      onTap: () => _updatePrivacyPolicyAcceptance(context),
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
                          Navigator.of(context).pushReplacementNamed('/login');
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
