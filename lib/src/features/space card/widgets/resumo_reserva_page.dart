// ignore_for_file: use_full_hex_values_for_flutter_colors, use_build_context_synchronously

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:festou/src/features/bottomNavBar/profile/pages/reservas%20e%20avalia%C3%A7%C3%B5es/reservas_avaliacoes_page.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/features/space%20card/widgets/pix_page2.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/pagamentos/pagamentos.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/widgets/profile_action_dialog.dart';
import 'package:festou/src/features/space%20card/widgets/constants2.dart';
import 'package:festou/src/features/space%20card/widgets/contrato_page.dart';
import 'package:festou/src/features/space%20card/widgets/html_page.dart';
import 'package:festou/src/features/space%20card/widgets/new_space_card.dart';
import 'package:festou/src/features/space%20card/widgets/summary_data.dart';
import 'package:festou/src/helpers/helpers.dart';
import 'package:festou/src/models/card_model.dart';
import 'package:festou/src/models/cupom_model.dart';
import 'package:festou/src/models/reservation_model.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:festou/src/services/encryption_service.dart';
import 'package:festou/src/services/reserva_service.dart';
import 'package:festou/src/services/user_service.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

// ignore: must_be_immutable
class ResumoReservaPage extends StatefulWidget {
  SummaryData summaryData;
  CupomModel? cupomModel;
  bool assinado;
  String? html;
  CardModel? card;
  bool isPix;
  ResumoReservaPage({
    super.key,
    required this.summaryData,
    required this.cupomModel,
    required this.html,
    this.assinado = false,
    this.card,
    this.isPix = false,
  });

  @override
  State<ResumoReservaPage> createState() => _ResumoReservaPageState();
}

class _ResumoReservaPageState extends State<ResumoReservaPage> {
  OverlayEntry? _overlayEntry;

  void _showPopup(BuildContext context, Offset offset) {
    if (_overlayEntry != null) {
      _removePopup();
      return;
    }

    final screen = MediaQuery.of(context).size;
    const tooltipWidth = 240.0;
    final left = (offset.dx - tooltipWidth / 2)
        .clamp(16.0, screen.width - tooltipWidth - 16);
    final top = (offset.dy - 150).clamp(24.0, screen.height - 220);

    _overlayEntry = OverlayEntry(
      builder: (context) => Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _removePopup,
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              child: Container(
                width: tooltipWidth,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8DFF8)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withOpacity(0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: Color(0xFF7C3AED),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Taxa Concierge',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1C1426),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'A Taxa Concierge é cobrada para manter a aplicação no ar. Sem ela, não seria possível reunir os melhores espaços para o seu evento.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                        color: Color(0xFF8A8096),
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

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removePopup() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _handleTap(BuildContext context, TapDownDetails details) {
    _showPopup(context, details.globalPosition);
  }

  @override
  void dispose() {
    _removePopup();
    cupomController.dispose();
    super.dispose();
  }

  UserModel? userModel;
  String? principalPaymentMethod;
  @override
  void initState() {
    isPix = widget.isPix;
    card = widget.card;
    init();
    super.initState();
  }

  Future<void> showLoading() async {
    showDialog(
      context: context,
      barrierDismissible: false, // Impede que o usuário feche tocando fora
      builder: (context) => const Dialog(
        backgroundColor: Colors.transparent, // Deixa apenas a animação visível
        elevation: 0,
        child: CustomLoadingIndicator(),
      ),
    );

    // Fecha o dialog após 3 segundos
    await Future.delayed(const Duration(seconds: 3), () {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  Future<void> showPaymentLottieDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false, // Impede que o usuário feche tocando fora
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent, // Deixa apenas a animação visível
        elevation: 0,
        child: Lottie.asset(
          'lib/assets/animations/payment.json',
          repeat: false,
          width: 400,
          height: 400,
          //frameRate: const FrameRate(1),
        ),
      ),
    );

    // Fecha o dialog após 3 segundos
    await Future.delayed(const Duration(seconds: 3), () {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  Future<void> showReservationLottieDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false, // Impede que o usuário feche tocando fora
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent, // Deixa apenas a animação visível
        elevation: 0,
        child: Lottie.asset(
          'lib/assets/animations/party.json',
          width: screenWidth(context),
          height: screenHeight(context),
        ),
      ),
    );

    // Fecha o dialog após 3 segundos
    await Future.delayed(const Duration(seconds: 3), () {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  Future<void> getPrincipalPaymentMethod() async {
    try {
      final userId = userModel?.docId ?? '';
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(userId);

      final userSnapshot = await userRef.get();
      if (userSnapshot.exists) {
        final userData = userSnapshot.data();
        if (userData != null && userData['principal_method_payment'] != null) {
          principalPaymentMethod = userData['principal_method_payment'];
          setFuckingState();
        }
      }
    } catch (e) {
      dev.log('Erro ao verificar o método principal de pagamento: $e');
    }
  }

  void setFuckingState() {
    if (!mounted) return;
    setState(() {});
  }

  void setPrincipalPaymentMethod() {
    if (principalPaymentMethod == null && principalPaymentMethod == '') return;
    if (principalPaymentMethod == 'pix') {
      isPix = true;
      return;
    }
    for (final card in cards) {
      if (card.id == principalPaymentMethod) {
        this.card = card;
      }
    }
    setFuckingState();
  }

  Future<void> init() async {
    await getUser();

    cards = await fetchCardsFromFirestore();

    await getPrincipalPaymentMethod();
    if (!isPix) {
      setPrincipalPaymentMethod();
    }
  }

  List<CardModel> cards = [];

  Future<List<CardModel>> fetchCardsFromFirestore() async {
    final encryptionService =
        EncryptionService("criptfestouaplic", "2199478465899478");
    try {
      // Obter o documento do usuário pelo `userId`
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('uid', isEqualTo: userModel!.uid)
          .get();

      // Garantir que os documentos retornados não estejam vazios
      if (querySnapshot.docs.isNotEmpty) {
        final userDoc = querySnapshot.docs.first; // Primeiro usuário encontrado

        // Acessar a subcoleção `cards` dentro do usuário
        final cardsSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(userDoc.id) // ID do usuário
            .collection('cards') // Subcoleção
            .get();

        // Mapear os documentos da subcoleção `cards` para `CardModel`
        return cardsSnapshot.docs.map((cardDoc) {
          final data = cardDoc.data();

          // Descriptografar os campos sensíveis
          return CardModel(
            id: cardDoc.id,
            name: data['name'],
            cardName: data['cardName'],
            number: encryptionService
                .decrypt(data['number']), // Descriptografar número
            validateDate: encryptionService
                .decrypt(data['validateDate']), // Descriptografar validade
            cvv: encryptionService.decrypt(data['cvv']), // Descriptografar CVV
          );
        }).toList();
      } else {
        // Caso nenhum usuário seja encontrado, retorne uma lista vazia
        return [];
      }
    } catch (e) {
      throw Exception('Erro ao buscar os dados: $e');
    }
  }

  CardModel? card;
  bool isPix = false;
  Future<void> getUser() async {
    UserService userService = UserService();
    userModel = await userService.getCurrentUserModel();
  }

  DateTime? dataTermino;

  Future replaceMarkers({
    // required String cpf,
    // required String name,
    required String valorTotalDasHoras,
    required String valorDaTaxaConcierge,
    required String valorTotalAPagar,
    required String valorDaMultaPorHoraExtrapolada,
    required String nomeDoCliente,
    required String cpfDoCliente,

    // required String nomeDoCliente,
    // required String nomeDoCliente,
    ui.Image? image,
    required hoursDifference,
  }) async {
    if (userModel == null) {
      dev.log('User is null');
      return;
    }

    if (widget.html != null && widget.assinado) {
      dev.log('tem um html assinado na memoria hein');
    }
    if (widget.html == null) {
      dev.log('nao tem html');
    }
    if (!widget.assinado) {
      dev.log('nao ta assinado');
    }
    if (!widget.assinado && widget.html == null) {
      dev.log('nao ta assinado, n existe html');
    }
    String modifiedHtml = '';
    if (cupomModel != null) {
      modifiedHtml = Constants2.html;
    } else {
      modifiedHtml = Constants2.htmlSemCupom;
    }

    widget.summaryData.valorTotalDasHoras = valorTotalDasHoras;
    widget.summaryData.valorDaTaxaConcierge = valorDaTaxaConcierge;
    // if (cupomModel != null) {
    //   widget.summaryData.cupomModel.valorDesconto = int.parse(valorDoDesconto);
    //   widget.summaryData.cupomModel.codigo = codigoDoCupom;
    // }

    widget.summaryData.valorTotalAPagar = valorTotalAPagar;
    widget.summaryData.valorDaMultaPorHoraExtrapolada =
        valorDaMultaPorHoraExtrapolada;
    widget.summaryData.nomeDoCliente = nomeDoCliente;
    widget.summaryData.cpfDoCliente = cpfDoCliente;
    widget.summaryData.nomeDoLocador = hoursDifference;
    widget.summaryData.cpfDoLocador = hoursDifference;

//todo: replace all markers
    modifiedHtml = modifiedHtml.replaceAll('{Hora de Início do Evento}',
        '<b>${widget.summaryData.checkInTime}:00h</b>');
    modifiedHtml = modifiedHtml.replaceAll('{Hora de Término do Evento}',
        '<b>${widget.summaryData.checkOutTime}:59h</b>');
    modifiedHtml = modifiedHtml.replaceAll('{Data de Início do Evento}',
        '<b>${DateFormat('d \'de\' MMMM \'de\' y', 'pt_BR').format(widget.summaryData.selectedDate)}</b>');

    // Verificar se o checkOutTime está entre 00 e 04
    dataTermino = widget.summaryData.selectedDate;
    int checkOutTimeStr = widget.summaryData.checkOutTime;
    dataTermino ??= widget.summaryData.selectedDate;
    if (checkOutTimeStr >= 0 && checkOutTimeStr <= 4) {
      dataTermino = dataTermino!.add(const Duration(days: 1));
    }
    widget.summaryData.selectedFinalDate = dataTermino;
    dev.log(dataTermino.toString());

// Substituir a data de término do evento
    modifiedHtml = modifiedHtml.replaceAll('{Data de Término do Evento}',
        '<b>${DateFormat('d \'de\' MMMM \'de\' y', 'pt_BR').format(dataTermino!)}</b>');
    modifiedHtml =
        modifiedHtml.replaceAll('{Número de Horas}', '<b>$hoursDifference</b>');
    modifiedHtml = modifiedHtml.replaceAll('{Valor por Hora}',
        '<b>${trocarPontoPorVirgula(widget.summaryData.spaceModel.preco)}</b>');
    modifiedHtml = modifiedHtml.replaceAll('{Valor Total das Horas}',
        '<b>${widget.summaryData.valorTotalDasHoras}</b>');
    modifiedHtml = modifiedHtml.replaceAll('{Valor da Taxa Concierge}',
        '<b>${widget.summaryData.valorDaTaxaConcierge}</b>');
    if (cupomModel != null) {
      modifiedHtml = modifiedHtml.replaceAll(
          '{Valor do Desconto}', '<b>${cupomModel!.valorDesconto}</b>');
      modifiedHtml = modifiedHtml.replaceAll(
          '{Código do Cupom}', '<b>${cupomModel!.codigo}</b>');
    }
    modifiedHtml = modifiedHtml.replaceAll('{Valor Total a Pagar}',
        '<b>${widget.summaryData.valorTotalAPagar}</b>');
    modifiedHtml = modifiedHtml.replaceAll(
        '{Valor da Multa por Hora Extrapolada}',
        '<b>${widget.summaryData.valorDaMultaPorHoraExtrapolada}</b>');
    modifiedHtml = modifiedHtml.replaceAll(
        '{Cidade}', '<b>${widget.summaryData.spaceModel.cidade}</b>');

    modifiedHtml = modifiedHtml.replaceAll('{Data}',
        '<b>${DateFormat("d 'de' MMMM 'de' y", 'pt_BR').format(DateTime.now())}</b>');
//Nome Responsável

    modifiedHtml = modifiedHtml.replaceAll(
        '{Nome do Espaço}', '<b>${widget.summaryData.spaceModel.titulo}</b>');
    //todo: municipio
    modifiedHtml = modifiedHtml.replaceAll('{Bairro e Município do Espaço}',
        '<b>${widget.summaryData.spaceModel.bairro}, ${widget.summaryData.spaceModel.cidade}</b>');
    modifiedHtml = modifiedHtml.replaceAll(
        '{Nome do Cliente}', '<b>${userModel!.name}</b>');
    modifiedHtml =
        modifiedHtml.replaceAll('{CPF do Cliente}', '<b>${userModel!.cpf}</b>');

    modifiedHtml = modifiedHtml.replaceAll('{CPF do responsável pelo espaço}',
        '<b>${widget.summaryData.spaceModel.locadorCpf}</b>');
    modifiedHtml = modifiedHtml.replaceAll(
        '{Estado}', '<b>${widget.summaryData.spaceModel.estado}</b>');
    modifiedHtml = modifiedHtml.replaceAll('{Nome da Empresa Locadora}',
        '<b>${widget.summaryData.spaceModel.nomeEmpresaLocadora}</b>');
    if (widget.summaryData.spaceModel.cnpjEmpresaLocadora.isNotEmpty) {
      modifiedHtml = modifiedHtml.replaceAll('{CNPJ da Empresa Locadora}',
          '<b>${widget.summaryData.spaceModel.cnpjEmpresaLocadora}</b>');
      modifiedHtml = modifiedHtml.replaceAll('{CNPJ ou CPF}', 'CNPJ');
      modifiedHtml =
          modifiedHtml.replaceAll('{Tipo pessoa}', 'Pessoa jurídica');
      modifiedHtml = modifiedHtml.replaceAll('{Nome Responsável}',
          '<b>${widget.summaryData.spaceModel.nomeEmpresaLocadora}</b>');
    } else {
      modifiedHtml = modifiedHtml.replaceAll('{CNPJ da Empresa Locadora}',
          '<b>${widget.summaryData.spaceModel.locadorCpf}</b>');
      modifiedHtml = modifiedHtml.replaceAll('{CNPJ ou CPF}', 'CPF');
      modifiedHtml = modifiedHtml.replaceAll('{Nome Responsável}',
          '<b>${widget.summaryData.spaceModel.locadorName}</b>');
      modifiedHtml = modifiedHtml.replaceAll('{Tipo pessoa}', 'Pessoa física');
    }

    modifiedHtml = modifiedHtml.replaceAll(
        '[Assinatura registrada do responsável pelo espaço]',
        '<img src="${widget.summaryData.spaceModel.locadorAssinatura}" alt="Descrição da imagem"/>');

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContratoPage(
          summaryData: widget.summaryData,
          cupomModel: cupomModel,
          html: modifiedHtml,
          card: card,
          isPix: isPix,
        ),
      ),
    );
  }

  Future<String> imageToBase64(ui.Image image) async {
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData!.buffer.asUint8List();
    final String base64String = base64Encode(uint8List);
    return 'data:image/png;base64,$base64String';
  }

  final TextEditingController cupomController = TextEditingController();

  CupomModel? cupomModel;

  void checkCupom() async {
    //todo: ver se existe
    UserService userService = UserService();
    String codigo = cupomController.text;
    final cupom = await userService.getCupom(codigo);
    if (cupom == null) {
      Messages.showError('Cupom inválido', context);
      dev.log('Cupom nao existe');
      return;
    }
    dev.log('Cupom existe!!');
    //todo: ver se eh valido
    DateTime cupomValidade = cupom.validade.toDate();
    if (!cupomValidade.isAfter(DateTime.now())) {
      dev.log('Cupom nao eh valido');
      Messages.showError('Cupom expirado', context);
      return;
    }
    //todo: aplicar
    dev.log('Cupom eh valido!!');

    cupomController.text = '';
    cupomModel = cupom;

    setFuckingState();
  }

  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _border = Color(0xFFE8DFF8);
  static const _soft = Color(0xFFF7F1FF);

  int _imageIndex = 0;

  @override
  Widget build(BuildContext context) {
    int hoursDifference =
        widget.summaryData.checkOutTime - widget.summaryData.checkInTime + 1;
    if (hoursDifference < 0) {
      hoursDifference += 24;
    }
    String formattedDate = DateFormat("d 'de' MMMM 'de' y", 'pt_BR')
        .format(widget.summaryData.selectedDate);
    widget.summaryData.checkOutTime.toString().padLeft(2, '0');
    String dayLabel = (widget.summaryData.checkOutTime >= 0 &&
            widget.summaryData.checkOutTime <= 6)
        ? 'seguinte'
        : formattedDate;

    double? price = double.tryParse(widget.summaryData.spaceModel.preco);
    double totalPrice = hoursDifference * (price ?? 200.00);
    double feePercentage = 3.5 / 100;
    double feeAmount = totalPrice * feePercentage;

    double? finalPrice;
    if (cupomModel != null) {
      finalPrice = (totalPrice + feeAmount) - cupomModel!.valorDesconto;
      setFuckingState();
    } else {
      finalPrice = (totalPrice + feeAmount);
    }

    String formattedTotalPrice =
        NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
            .format(totalPrice);
    String formattedFeeAmount =
        NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(feeAmount);
    String formattedFinalPrice =
        NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
            .format(finalPrice);

    final bottom = MediaQuery.of(context).viewPadding.bottom;
    final hasCupom = cupomModel != null || widget.cupomModel != null;
    final canReserve = widget.assinado && widget.html != null;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + bottom + 88),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Confira os detalhes antes de finalizar',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildSpaceCard(),
                    const SizedBox(height: 14),
                    _buildScheduleCard(hoursDifference, dayLabel),
                    const SizedBox(height: 14),
                    _buildCupomSection(hasCupom),
                    const SizedBox(height: 14),
                    _buildValuesCard(
                      hoursDifference: hoursDifference,
                      formattedTotalPrice: formattedTotalPrice,
                      formattedFeeAmount: formattedFeeAmount,
                      formattedFinalPrice: formattedFinalPrice,
                      finalPrice: finalPrice,
                      hasCupom: hasCupom,
                    ),
                    const SizedBox(height: 14),
                    _buildPaymentCard(),
                    const SizedBox(height: 14),
                    _buildContractCard(
                      hoursDifference: hoursDifference,
                      formattedTotalPrice: formattedTotalPrice,
                      formattedFeeAmount: formattedFeeAmount,
                      formattedFinalPrice: formattedFinalPrice,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(
        bottom: bottom,
        canReserve: canReserve,
        hoursDifference: hoursDifference,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(14),
              child: Ink(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _ink,
                  size: 20,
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
                  'Resumo da reserva',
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
                  'Revise data, valores e pagamento',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
    );
  }

  Widget _cardShell({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSpaceCard() {
    final space = widget.summaryData.spaceModel;
    final images = space.imagesUrl;
    final rating = double.tryParse(space.averageRating) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Seu evento acontecerá em'),
        _cardShell(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: Stack(
                  children: [
                    if (images.isEmpty)
                      AspectRatio(
                        aspectRatio: 16 / 10,
                        child: Container(
                          color: _soft,
                          child: const Center(
                            child: Icon(
                              Icons.image_outlined,
                              color: _accent,
                              size: 36,
                            ),
                          ),
                        ),
                      )
                    else
                      CarouselSlider(
                        items: images
                            .map(
                              (imageUrl) => Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (_, __, ___) => Container(
                                  color: _soft,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    color: _accent,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        options: CarouselOptions(
                          aspectRatio: 16 / 10,
                          viewportFraction: 1,
                          enableInfiniteScroll: images.length > 1,
                          autoPlay: images.length > 1,
                          onPageChanged: (index, reason) {
                            setState(() => _imageIndex = index);
                          },
                        ),
                      ),
                    if (images.length > 1)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(images.length, (index) {
                            final active = _imageIndex == index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: active ? 16 : 7,
                              height: 7,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: active
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.45),
                              ),
                            );
                          }),
                        ),
                      ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _accent.withOpacity(0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          'R\$ ${trocarPontoPorVirgula(space.preco)}/h',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      capitalizeTitle(space.titulo),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'RedHatDisplay',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 15,
                          color: _muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            capitalizeTitle('${space.bairro}, ${space.cidade}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _getColor(rating),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${space.numComments})',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _muted,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _soft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE0D0FF)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                size: 13,
                                color: _accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${space.numLikes}',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _accent,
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleCard(int hoursDifference, String dayLabel) {
    final startDate = DateFormat("d 'de' MMMM 'de' y", 'pt_BR')
        .format(widget.summaryData.selectedDate);
    final checkIn =
        '${widget.summaryData.checkInTime.toString().padLeft(2, '0')}:00';
    final checkOut =
        '${widget.summaryData.checkOutTime.toString().padLeft(2, '0')}:59';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Horário do evento'),
        _cardShell(
          child: Column(
            children: [
              _scheduleRow(
                icon: Icons.login_rounded,
                label: 'Início',
                value: '$checkIn · $startDate',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: _border),
              ),
              _scheduleRow(
                icon: Icons.logout_rounded,
                label: 'Término',
                value: '$checkOut · $dayLabel',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: _border),
              ),
              _scheduleRow(
                icon: Icons.schedule_rounded,
                label: 'Duração',
                value: hoursDifference == 1
                    ? '1 hora'
                    : '$hoursDifference horas',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _scheduleRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _soft,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: const Color(0xFFE0D0FF)),
          ),
          child: Icon(icon, size: 18, color: _accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCupomSection(bool hasCupom) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Cupom'),
        _cardShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE0D0FF)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_offer_rounded,
                            size: 18,
                            color: _accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: cupomController,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: _ink,
                              ),
                              cursorColor: _accent,
                              decoration: const InputDecoration(
                                hintText: 'Digite seu cupom',
                                hintStyle: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: _muted,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: checkCupom,
                      borderRadius: BorderRadius.circular(12),
                      child: Ink(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Aplicar',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (hasCupom) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFFAF3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFB7E4C7)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF22A06B),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          (cupomModel ?? widget.cupomModel!)
                              .codigo
                              .toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final confirmed =
                              await ProfileActionDialog.showConfirm(
                            context: context,
                            title: 'Remover cupom',
                            message:
                                'Tem certeza que quer remover o cupom? Se fizer isso, você terá que refazer a assinatura.',
                            confirmLabel: 'Remover',
                            danger: true,
                          );
                          if (confirmed != true) return;
                          cupomModel = null;
                          widget.cupomModel = null;
                          widget.assinado = false;
                          widget.html = null;
                          setFuckingState();
                        },
                        child: const Text(
                          'Remover',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE5484D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildValuesCard({
    required int hoursDifference,
    required String formattedTotalPrice,
    required String formattedFeeAmount,
    required String formattedFinalPrice,
    required double finalPrice,
    required bool hasCupom,
  }) {
    final totalText = widget.cupomModel != null
        ? NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(
            finalPrice - widget.cupomModel!.valorDesconto,
          )
        : formattedFinalPrice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Resumo de valores'),
        _cardShell(
          child: Column(
            children: [
              _valueRow(
                label: 'Subtotal',
                detail:
                    '$hoursDifference h × R\$ ${trocarPontoPorVirgula(widget.summaryData.spaceModel.preco)}',
                value: formattedTotalPrice,
              ),
              const SizedBox(height: 12),
              _valueRow(
                label: 'Taxa Concierge',
                detail: '3,5% × $formattedTotalPrice',
                value: formattedFeeAmount,
                trailing: GestureDetector(
                  onTapDown: (details) => _handleTap(context, details),
                  child: const Icon(
                    Icons.help_outline_rounded,
                    color: _muted,
                    size: 16,
                  ),
                ),
              ),
              if (hasCupom) ...[
                const SizedBox(height: 12),
                _valueRow(
                  label: 'Cupom',
                  detail: 'Desconto aplicado',
                  value: cupomModel != null
                      ? '- R\$ ${cupomModel!.valorDesconto}'
                      : '- R\$ ${widget.cupomModel!.valorDesconto}',
                  valueColor: const Color(0xFF22A06B),
                ),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: _border),
              ),
              Row(
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    totalText,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _accent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _valueRow({
    required String label,
    required String detail,
    required String value,
    Color? valueColor,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 6),
                    trailing,
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _muted,
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? _ink,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Método de pagamento'),
        _cardShell(
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _soft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0D0FF)),
                ),
                child: Center(
                  child: card != null
                      ? const Icon(
                          Icons.credit_card_rounded,
                          size: 20,
                          color: _accent,
                        )
                      : isPix
                          ? Image.asset(
                              'lib/assets/images/logo_pix.png',
                              height: 14,
                            )
                          : const Icon(
                              Icons.credit_card_rounded,
                              size: 20,
                              color: _accent,
                            ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card != null
                          ? 'Cartão ${card!.cardName}'
                          : isPix
                              ? 'Pix'
                              : 'Nenhum método selecionado',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      card == null && !isPix
                          ? 'Escolha como deseja pagar'
                          : 'Toque para trocar',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    dynamic response = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return const Pagamentos(
                            isReservationFlow: true,
                          );
                        },
                      ),
                    );
                    if (response == null) return;
                    if (response is CardModel) {
                      card = response;
                      isPix = false;
                    } else if (response is bool && response) {
                      isPix = true;
                      card = null;
                    }
                    setFuckingState();
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _soft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE0D0FF)),
                    ),
                    child: Text(
                      card == null && !isPix ? 'Escolher' : 'Trocar',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _accent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContractCard({
    required int hoursDifference,
    required String formattedTotalPrice,
    required String formattedFeeAmount,
    required String formattedFinalPrice,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Contrato'),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              if (widget.html != null) {
                final response = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HtmlPage(
                      html: widget.html!,
                      card: card,
                    ),
                  ),
                );
                if (response == null) return;
                if (response) {
                  replaceMarkers(
                    hoursDifference: hoursDifference.toString(),
                    image: null,
                    valorTotalDasHoras: formattedTotalPrice,
                    valorDaTaxaConcierge: formattedFeeAmount,
                    valorTotalAPagar: formattedFinalPrice,
                    valorDaMultaPorHoraExtrapolada: '',
                    nomeDoCliente: '',
                    cpfDoCliente: '',
                  );
                  return;
                }
                return;
              } else {
                replaceMarkers(
                  hoursDifference: hoursDifference.toString(),
                  image: null,
                  valorTotalDasHoras: formattedTotalPrice,
                  valorDaTaxaConcierge: formattedFeeAmount,
                  valorTotalAPagar: formattedFinalPrice,
                  valorDaMultaPorHoraExtrapolada: '',
                  nomeDoCliente: '',
                  cpfDoCliente: '',
                );
              }
            },
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: widget.assinado
                      ? const Color(0xFFB7E4C7)
                      : _border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.assinado
                          ? const Color(0xFFEFFAF3)
                          : _soft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.assinado
                            ? const Color(0xFFB7E4C7)
                            : const Color(0xFFE0D0FF),
                      ),
                    ),
                    child: Icon(
                      widget.assinado
                          ? Icons.verified_rounded
                          : Icons.description_outlined,
                      size: 18,
                      color: widget.assinado
                          ? const Color(0xFF22A06B)
                          : _accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.assinado
                              ? 'Contrato assinado'
                              : 'Ler e assinar contrato',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: widget.assinado
                                ? const Color(0xFF22A06B)
                                : _ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.assinado
                              ? 'Toque para assinar novamente'
                              : 'Obrigatório para finalizar a reserva',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: widget.assinado
                        ? const Color(0xFF22A06B)
                        : _muted,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!widget.assinado) ...[
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: Color(0xFFE5484D),
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'É necessário assinar o contrato antes de finalizar',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE5484D),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildBottomBar({
    required double bottom,
    required bool canReserve,
    required int hoursDifference,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: _border)),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            if (!isPix && card == null) {
              Messages.showInfo(
                  'Selecione um método de pagamento para continuar', context);
              return;
            }

            if (widget.assinado && widget.html != null && userModel != null) {
              final reservationModel = ReservationModel(
                spaceId: widget.summaryData.spaceModel.spaceId,
                locadorId: widget.summaryData.spaceModel.userId,
                clientId: userModel!.uid,
                checkInTime: widget.summaryData.checkInTime,
                checkOutTime: widget.summaryData.checkOutTime,
                hasReview: false,
                selectedDate:
                    Timestamp.fromDate(widget.summaryData.selectedDate),
                selectedFinalDate:
                    Timestamp.fromDate(widget.summaryData.selectedFinalDate!),
                contratoHtml: widget.html!,
                cardId: card?.id,
              );

              await showLoading();
              if (card != null) {
                await showPaymentLottieDialog();
              } else if (isPix) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PixPage2(),
                  ),
                );
                await ReservaService()
                    .saveReservation(reservationModel: reservationModel);
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);

                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            ReservasAvaliacoesPage(userId: userModel!.uid)));
                Messages.showSuccess('Reserva concluída com sucesso', context);
                return;
              }

              try {
                await ReservaService()
                    .saveReservation(reservationModel: reservationModel);
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          ReservasAvaliacoesPage(userId: userModel!.uid)),
                );
                Messages.showSuccess('Reserva concluída com sucesso', context);
              } on Exception catch (e) {
                dev.log(e.toString());
                Messages.showError(
                    'Não foi possível concluir a reserva', context);
              }
            } else {
              Messages.showInfo('Assine o contrato para alugar', context);
              Messages.showInfo('Complete os dados para continuar', context);
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                colors: canReserve
                    ? const [Color(0xFF9747FF), Color(0xFF6100FF)]
                    : const [Color(0xFFC9B4F5), Color(0xFFA98BE8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: _accent.withOpacity(canReserve ? 0.25 : 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Reservar',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getColor(double averageRating) {
    if (averageRating >= 4) {
      return const Color(0xFF22A06B);
    } else if (averageRating >= 2 && averageRating < 4) {
      return const Color(0xFFE67E22);
    } else {
      return const Color(0xFFE5484D);
    }
  }
}
