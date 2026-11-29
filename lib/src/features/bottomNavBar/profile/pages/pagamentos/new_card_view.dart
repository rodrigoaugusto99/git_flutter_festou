import 'dart:developer';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_action_dialog.dart';
import 'package:festou/src/models/card_model.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:festou/src/services/encryption_service.dart';
import 'package:festou/src/services/user_service.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:validatorless/validatorless.dart';

class NewCardView extends StatefulWidget {
  String? id;
  final String? name;
  final String? cardName;
  final String? number;
  final String? validateDate;
  final String? cvv;

  NewCardView({
    super.key,
    this.id,
    this.name,
    this.cardName,
    this.number,
    this.validateDate,
    this.cvv,
  });

  @override
  State<NewCardView> createState() => _NewCardViewState();
}

class _NewCardViewState extends State<NewCardView> {
  final encryptionService =
      EncryptionService("criptfestouaplic", "2199478465899478");
  UserModel? userModel;
  TextEditingController nameEC = TextEditingController();
  TextEditingController cardNameEC = TextEditingController();
  TextEditingController numberEC = TextEditingController();
  TextEditingController validateDateEC = TextEditingController();
  TextEditingController cvvEC = TextEditingController();
  TextEditingController flagEC = TextEditingController();
  bool _isChecked = false;
  bool _isNewCard = true;
  bool _wasItThisCard = false;
  bool _showCardBack = false;
  final FocusNode _cvvFocusNode = FocusNode();

  Future<void> fetchUser() async {
    userModel = await UserService().getCurrentUserModel();
    setState(() {});
  }

  var dateMaskFormatter = MaskTextInputFormatter(
    mask: '##/##',
    filter: {"#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );
  var cvvFormatter = MaskTextInputFormatter(
    mask: '###',
    filter: {"#": RegExp('[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );
  var cardNumberFormatter = MaskTextInputFormatter(
    mask: '#### #### #### ####',
    filter: {"#": RegExp('[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  @override
  void initState() {
    super.initState();
    initializeData();

    // Função para verificar se o texto está criptografado
    bool isEncrypted(String? text) {
      if (text == null || text.isEmpty) return false;
      return !(text.length == 16 || text.length == 3 || text.length == 4);
    }

    // Verificar e descriptografar os valores, se necessário
    final decryptedNumber = widget.number != null && isEncrypted(widget.number)
        ? encryptionService.decrypt(widget.number!)
        : widget.number ?? ''; // Já descriptografado ou vazio
    final decryptedValidateDate =
        widget.validateDate != null && isEncrypted(widget.validateDate)
            ? encryptionService.decrypt(widget.validateDate!)
            : widget.validateDate ?? '';
    final decryptedCVV = widget.cvv != null && isEncrypted(widget.cvv)
        ? encryptionService.decrypt(widget.cvv!)
        : widget.cvv ?? '';

    // Inicializando os controladores com os valores descriptografados ou já prontos
    nameEC = TextEditingController(text: widget.name ?? '');
    cardNameEC = TextEditingController(text: widget.cardName ?? '');
    numberEC = TextEditingController(
      text: decryptedNumber.isNotEmpty
          ? cardNumberFormatter.maskText(decryptedNumber)
          : '',
    );
    validateDateEC = TextEditingController(
      text: decryptedValidateDate.isNotEmpty
          ? dateMaskFormatter.maskText(decryptedValidateDate)
          : '',
    );
    cvvEC = TextEditingController(
      text: decryptedCVV.isNotEmpty ? cvvFormatter.maskText(decryptedCVV) : '',
    );

    if (nameEC.text.isNotEmpty || cardNameEC.text.isNotEmpty) {
      _isNewCard = false;
    }

    _cvvFocusNode.addListener(() {
      setState(() => _showCardBack = _cvvFocusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _cvvFocusNode.dispose();
    nameEC.dispose();
    cardNameEC.dispose();
    numberEC.dispose();
    validateDateEC.dispose();
    cvvEC.dispose();
    flagEC.dispose();
    super.dispose();
  }

  /// Inicializa os dados do usuário e verifica o método principal de pagamento
  void initializeData() async {
    await fetchUser(); // Aguarda a conclusão do carregamento do usuário
    if (userModel != null) {
      checkIfMainPaymentMethod(); // Só chama a verificação após o usuário estar carregado
    }
  }

  void checkIfMainPaymentMethod() async {
    try {
      final userId = userModel?.docId ?? '';
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(userId);

      final userSnapshot = await userRef.get();
      if (userSnapshot.exists) {
        final userData = userSnapshot.data();
        if (userData != null) {
          final isPrincipal = userData['principal_method_payment'] == widget.id;

          setState(() {
            _wasItThisCard = isPrincipal; // Define se era o cartão principal
            _isChecked = isPrincipal; // Marca a checkbox automaticamente
          });
        }
      }
    } catch (e) {
      log('Erro ao verificar o método principal de pagamento: $e');
    }
  }

  DocumentReference getUserRef() {
    final userId = userModel?.docId ?? '';
    return FirebaseFirestore.instance.collection('users').doc(userId);
  }

  Future<void> updatePrincipalPaymentMethod(String? cardId) async {
    final userRef = getUserRef();
    await userRef.update({'principal_method_payment': cardId ?? ''});
  }

  Future<void> saveOrUpdateCard(CardModel card) async {
    // return;
    final cardRef = getUserRef().collection('cards').doc(widget.id);

    if (widget.id != null) {
      final snapshot = await cardRef.get();

      if (snapshot.exists) {
        // Atualiza os dados do cartão existente
        await cardRef.update(card.toMap(isUpdate: true));

        // Atualiza o método principal de pagamento, se necessário
        if (_isChecked && !_wasItThisCard) {
          await updatePrincipalPaymentMethod(widget.id);
        } else if (!_isChecked && _wasItThisCard) {
          await updatePrincipalPaymentMethod(null);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados atualizado com sucesso!')),
        );
      } else {
        // Cria um novo cartão caso o ID exista no widget mas o cartão não esteja no Firestore
        await cardRef.set(card.toMap());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cartão criado com sucesso!')),
        );
      }
    } else {
      // Cria um novo cartão caso o ID não exista
      final newCardRef = await getUserRef()
          .collection('cards')
          .add(card.toMap(isUpdate: false));
      card.id = newCardRef.id;

      if (_isChecked) {
        await updatePrincipalPaymentMethod(card.id);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Novo cartão adicionado com sucesso!')),
      );
    }
  }

  final formKey = GlobalKey<FormState>();

  bool isValidDate(String input) {
    if (input.length != 4) {
      return false;
    }

    List<String> parts = [];
    parts.add(input.substring(0, 2));
    parts.add(input.substring(2));
    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);

    if (month == null || year == null) {
      return false;
    }

    // Verificar se o mês está entre 1 e 12
    if (month < 1 || month > 12) {
      return false;
    }

    // Verificar se o ano está entre 0 e 99
    if (year < 0 || year > 99) {
      return false;
    }

    return true;
  }

  FormFieldValidator<String> validate() {
    return Validatorless.required('Campo obrigatório');
  }

  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(null),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isNewCard ? 'Adicionar cartão' : 'Editar cartão',
                          style: const TextStyle(
                            fontFamily: 'RedHatDisplay',
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            letterSpacing: -0.4,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isNewCard
                              ? 'Cadastre um novo cartão'
                              : 'Atualize os dados do cartão',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: _DigitalCardPreview(
                        cardName: cardNameEC.text,
                        holderName: nameEC.text,
                        number: numberEC.text,
                        expiry: validateDateEC.text,
                        cvv: cvvEC.text,
                        showBack: _showCardBack,
                        width: screenWidth - 32,
                        onTap: () {
                          setState(() => _showCardBack = !_showCardBack);
                          if (!_showCardBack) {
                            _cvvFocusNode.unfocus();
                          }
                        },
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: Text(
                        'Preencha com os dados exatos do seu cartão.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _muted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Form(
                        key: formKey,
                        child: Column(
                          children: [
                            _CardInputField(
                              label: 'Nome do portador',
                              icon: Icons.person_rounded,
                              controller: nameEC,
                              validator: validate(),
                              onChanged: (_) => setState(() {}),
                              onFocusChange: (focused) {
                                if (focused)
                                  setState(() => _showCardBack = false);
                              },
                            ),
                            const SizedBox(height: 12),
                            _CardInputField(
                              label: 'Número do cartão',
                              icon: Icons.credit_card_rounded,
                              controller: numberEC,
                              keyboardType: TextInputType.number,
                              inputFormatters: [cardNumberFormatter],
                              validator: validate(),
                              onChanged: (_) => setState(() {}),
                              onFocusChange: (focused) {
                                if (focused)
                                  setState(() => _showCardBack = false);
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _CardInputField(
                                    label: 'CVV',
                                    icon: Icons.lock_rounded,
                                    controller: cvvEC,
                                    focusNode: _cvvFocusNode,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [cvvFormatter],
                                    validator: validate(),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _CardInputField(
                                    label: 'MM/AA',
                                    icon: Icons.calendar_month_rounded,
                                    controller: validateDateEC,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [dateMaskFormatter],
                                    validator: (value) {
                                      final unmaskedValue = value != null &&
                                              value.isNotEmpty
                                          ? dateMaskFormatter.unmaskText(value)
                                          : dateMaskFormatter.getUnmaskedText();

                                      if (!isValidDate(unmaskedValue)) {
                                        return 'Data inválida (MM/AA)';
                                      }
                                      return null;
                                    },
                                    onChanged: (_) => setState(() {}),
                                    onFocusChange: (focused) {
                                      if (focused) {
                                        setState(() => _showCardBack = false);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _CardInputField(
                              label: 'Nome do cartão',
                              icon: Icons.sell_rounded,
                              controller: cardNameEC,
                              validator: validate(),
                              onChanged: (_) => setState(() {}),
                              onFocusChange: (focused) {
                                if (focused)
                                  setState(() => _showCardBack = false);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                setState(() => _isChecked = !_isChecked);
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: _isChecked,
                                      activeColor: _accent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (bool? value) {
                                        setState(() {
                                          _isChecked = value ?? false;
                                        });
                                      },
                                    ),
                                    const Expanded(
                                      child: Text(
                                        'Definir como método de pagamento principal',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: _ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _primaryButton(
                            label: _isNewCard
                                ? 'Adicionar cartão'
                                : 'Salvar alterações',
                            onTap: () async {
                              if (formKey.currentState?.validate() == false) {
                                return;
                              }

                              final card = CardModel(
                                id: widget.id,
                                name: nameEC.text,
                                cardName: cardNameEC.text,
                                number: encryptionService
                                    .encrypt(numberEC.text.replaceAll(' ', '')),
                                validateDate: encryptionService.encrypt(
                                    validateDateEC.text.replaceAll('/', '')),
                                cvv: encryptionService.encrypt(cvvEC.text),
                              );

                              try {
                                saveOrUpdateCard(card);
                                Navigator.of(context).pop(card);
                              } on Exception catch (e) {
                                log(e.toString());
                                Messages.showError(
                                    'Erro ao salvar o cartão', context);
                              }
                            },
                          ),
                          if (!_isNewCard) ...[
                            const SizedBox(height: 10),
                            _dangerButton(
                              label: 'Excluir cartão',
                              onTap: () async {
                                try {
                                  final confirmed =
                                      await ProfileActionDialog.showConfirm(
                                    context: context,
                                    title: 'Excluir cartão',
                                    message:
                                        'Tem certeza de que deseja excluir o cartão?',
                                    confirmLabel: 'Excluir',
                                    danger: true,
                                  );
                                  if (confirmed != true) return;

                                  if (widget.id != null) {
                                    final cardSnapshot = await FirebaseFirestore
                                        .instance
                                        .collection('users')
                                        .doc(userModel?.docId)
                                        .collection('cards')
                                        .doc(widget.id)
                                        .get();

                                    if (cardSnapshot.exists) {
                                      await cardSnapshot.reference.delete();
                                      if (!mounted) return;
                                      Messages.showSuccess(
                                        'Cartão excluído com sucesso!',
                                        context,
                                      );
                                      Navigator.of(context).pop('deleted');
                                    } else {
                                      if (!mounted) return;
                                      Messages.showError(
                                        'Cartão não encontrado!',
                                        context,
                                      );
                                    }
                                  } else {
                                    Messages.showError(
                                      'Erro: número do cartão inválido!',
                                      context,
                                    );
                                  }
                                } catch (e) {
                                  if (!mounted) return;
                                  Messages.showError(
                                    'Erro ao excluir cartão: $e',
                                    context,
                                  );
                                }
                              },
                            ),
                          ],
                          const SizedBox(height: 10),
                          _secondaryButton(
                            label: 'Voltar',
                            onTap: () => Navigator.of(context).pop(null),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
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
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE0D0FF)),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: _accent,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dangerButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            border: Border.all(color: const Color(0xFFFFD0D8)),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFFFF4D6D),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DigitalCardPreview extends StatefulWidget {
  final String cardName;
  final String holderName;
  final String number;
  final String expiry;
  final String cvv;
  final bool showBack;
  final double width;
  final VoidCallback? onTap;

  const _DigitalCardPreview({
    required this.cardName,
    required this.holderName,
    required this.number,
    required this.expiry,
    required this.cvv,
    required this.showBack,
    required this.width,
    this.onTap,
  });

  @override
  State<_DigitalCardPreview> createState() => _DigitalCardPreviewState();
}

class _DigitalCardPreviewState extends State<_DigitalCardPreview>
    with SingleTickerProviderStateMixin {
  static const _accent = Color(0xFF7C3AED);

  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    if (widget.showBack) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant _DigitalCardPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showBack != oldWidget.showBack) {
      if (widget.showBack) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _displayNumber {
    final digits = widget.number.replaceAll(' ', '');
    if (digits.isEmpty) return '••••  ••••  ••••  ••••';
    return widget.number.trim();
  }

  String get _displayHolder {
    if (widget.holderName.trim().isEmpty) return 'NOME DO PORTADOR';
    return widget.holderName.trim().toUpperCase();
  }

  String get _displayExpiry {
    if (widget.expiry.trim().isEmpty) return 'MM/AA';
    return widget.expiry.trim();
  }

  String get _displayLabel {
    if (widget.cardName.trim().isEmpty) return 'Festou Card';
    return widget.cardName.trim();
  }

  String get _displayCvv {
    if (widget.cvv.trim().isEmpty) return '•••';
    return widget.cvv.trim();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.width / 1.68;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final angle = _animation.value * math.pi;
          final isBack = _animation.value >= 0.5;

          return Container(
            width: widget.width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: _accent.withOpacity(0.32),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(angle),
              child: isBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _buildBack(height),
                    )
                  : _buildFront(height),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFront(double height) {
    final width = widget.width;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFB56CFF),
                    Color(0xFF9747FF),
                    Color(0xFF6100FF),
                    Color(0xFF4A00D0),
                  ],
                  stops: [0.0, 0.35, 0.75, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: -height * 0.28,
            right: -width * 0.12,
            child: Container(
              width: width * 0.55,
              height: width * 0.55,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -height * 0.35,
            left: -width * 0.18,
            child: Container(
              width: width * 0.5,
              height: width * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            top: height * 0.14,
            right: width * 0.1,
            child: Image.asset(
              'lib/assets/images/logo_festou.png',
              height: height * 0.45,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              width * 0.065,
              height * 0.1,
              width * 0.065,
              height * 0.1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                SizedBox(height: height * 0.07),
                Container(
                  width: 46,
                  height: 34,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFF6E27A),
                        Color(0xFFD4A84B),
                        Color(0xFFE8C96A),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Container(
                        width: 10,
                        height: 14,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(
                            color: const Color(0xFFB8860B).withOpacity(0.55),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _displayNumber,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    letterSpacing: 1.4,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: height * 0.07),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PORTADOR',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 9,
                              letterSpacing: 0.8,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _displayHolder,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'VALIDADE',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 9,
                            letterSpacing: 0.8,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _displayExpiry,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBack(double height) {
    final width = widget.width;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color(0xFF4A00D0),
                    Color(0xFF6100FF),
                    Color(0xFF9747FF),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: height * 0.16,
            left: 0,
            right: 0,
            child: Container(
              height: height * 0.18,
              color: const Color(0xFF1C1426),
            ),
          ),
          Positioned(
            top: height * 0.42,
            left: width * 0.06,
            right: width * 0.06,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CÓDIGO DE SEGURANÇA',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 9,
                    letterSpacing: 0.8,
                    color: Colors.white.withOpacity(0.72),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'CVV',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Colors.black.withOpacity(0.45),
                          ),
                        ),
                      ),
                      Text(
                        _displayCvv,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          letterSpacing: 2,
                          color: Color(0xFF1C1426),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: height * 0.07,
            left: width * 0.06,
            right: width * 0.06,
            child: Row(
              children: [
                Text(
                  'Toque para virar',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.65),
                  ),
                ),
                const Spacer(),
                Image.asset(
                  'lib/assets/images/logo_festou.png',
                  height: 26,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Festou',
                  style: TextStyle(
                    fontFamily: 'RedHatDisplay',
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: -0.2,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardInputField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<bool>? onFocusChange;
  final FocusNode? focusNode;

  const _CardInputField({
    required this.label,
    required this.icon,
    required this.controller,
    this.validator,
    this.inputFormatters,
    this.keyboardType,
    this.onChanged,
    this.onFocusChange,
    this.focusNode,
  });

  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: (_) {
        if (validator != null) return validator!(controller.text);
        return null;
      },
      builder: (state) {
        final hasError = state.hasError;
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
              child: Focus(
                onFocusChange: onFocusChange,
                child: TextField(
                  focusNode: focusNode,
                  controller: controller,
                  keyboardType: keyboardType,
                  inputFormatters: inputFormatters,
                  onChanged: (value) {
                    state.didChange(value);
                    if (state.hasError) state.validate();
                    onChanged?.call(value);
                  },
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    color: _ink,
                    fontSize: 14,
                  ),
                  cursorColor: _accent,
                  decoration: InputDecoration(
                    labelText: label,
                    labelStyle: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: hasError ? _danger : _muted,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    prefixIcon: Icon(
                      icon,
                      color: hasError ? _danger : _accent,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _danger,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
