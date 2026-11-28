import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:festou/src/helpers/helpers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/central/perguntas_frequentes.dart';
import 'package:festou/src/features/bottomNavBar/profile/pages/central/widget/question.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/widgets/custom_textformfield.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:intl/intl.dart';

class CentralDeAjuda extends StatefulWidget {
  const CentralDeAjuda({super.key});

  @override
  State<CentralDeAjuda> createState() => _CentralDeAjudaState();
}

class _CentralDeAjudaState extends State<CentralDeAjuda>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  final duvidaEC = TextEditingController();
  final mensagemEC = TextEditingController();
  final searchEC = TextEditingController();
  bool isExpanded = false;
  int ticketsToShow = 3;
  late Future<List<Map<String, dynamic>>> _questionsFuture;
  List<Map<String, dynamic>> allQuestions = [];
  List<Map<String, dynamic>> filteredQuestions = [];

  List<bool> selectedRows = [false, false, false];
  late AnimationController _animationController;
  late Animation<double> _iconRotationAnimation;
  List<File> _images = [];
  int? _selectedImageIndex;
  late LayerLink _layerLink;

  @override
  void initState() {
    super.initState();
    _layerLink = LayerLink();
    _questionsFuture = fetchQuestions().then((questions) {
      setState(() {
        allQuestions = questions;
      });
      return allQuestions;
    });

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _iconRotationAnimation =
        Tween<double>(begin: 0, end: 0.5).animate(_animationController);

    searchEC.addListener(() {
      filterQuestions(searchEC.text);
    });

    filteredQuestions = [];
  }

  FocusNode focusNode = FocusNode();

  Widget _buildSearchBox(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextFormField(
        focusNode: focusNode,
        onTapOutside: (v) {
          focusNode.unfocus();
          Future.delayed(const Duration(milliseconds: 300), () {
            filteredQuestions.clear();
            setState(() {});
          });
        },
        controller: searchEC,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _ink,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquise sua dúvida',
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _muted,
          ),
          prefixIcon: const Icon(Icons.search_rounded, color: _accent),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE8DFF8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFD8C4FF)),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: _ink,
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback onTap,
    double height = 48,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
            ),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 5),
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

  Future<List<Map<String, dynamic>>> fetchQuestions() async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('questions')
        .orderBy('order')
        .get();

    final questions = querySnapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'question': data['question'] ?? '',
        'response': data['response'] ?? '',
      };
    }).toList();

    setState(() {
      allQuestions = questions; // Armazena todas as perguntas carregadas
    });

    return questions;
  }

  Future<List<Map<String, dynamic>>> fetchUserTickets() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuário não autenticado.')),
      );
      return [];
    }

    final querySnapshot = await FirebaseFirestore.instance
        .collection('tickets')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': data['id'],
        'title': data['title'] ?? 'Sem título',
        'message': data['message'] ?? 'Sem mensagem',
        'images': data['images'] ?? [],
        'status': data['status'] ?? 'Aberto',
        'createdAt': data['createdAt'],
        'response': data['response'] ?? '',
        'cancelReason': data['cancelReason'] ?? '',
      };
    }).toList();
  }

  Future<void> _pickImages() async {
    final pickedFiles = await ImagePicker().pickMultiImage();
    if ((_images.length + pickedFiles.length) > 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione no máximo 3 imagens.')),
      );
    } else {
      setState(() {
        _images.addAll(pickedFiles.map((file) => File(file.path)));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
      _selectedImageIndex = null;
    });
  }

  Future<void> _submitTicket() async {
    if (duvidaEC.text.isEmpty || mensagemEC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos.')),
      );
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuário não autenticado.')),
        );
        return;
      }
      await showLoading(context);

      // Obtém o próximo ID do ticket
      String ticketId = await _generateTicketId();

      List<String> imageUrls = [];

      for (var image in _images) {
        final ref = FirebaseStorage.instance.ref().child(
            'tickets/${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}');
        await ref.putFile(image);
        final url = await ref.getDownloadURL();
        imageUrls.add(url);
      }

      await FirebaseFirestore.instance.collection('tickets').add({
        'id': ticketId,
        'title': duvidaEC.text,
        'message': mensagemEC.text,
        'userId': user.uid,
        'status': 'Opened',
        'createdAt': FieldValue.serverTimestamp(),
        'images': imageUrls,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Seu ticket foi aberto! Aguarde a resposta em até 3 dias úteis via e-mail. Ticket ID $ticketId',
          ),
        ),
      );

      duvidaEC.clear();
      mensagemEC.clear();
      setState(() {
        _images = [];
      });
    } catch (e) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar chamado: $e')),
      );
    } finally {
      dismissLoading(context);
    }
  }

  void _showQuestionDialog(
      BuildContext context, String question, String answer) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                answer,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              _primaryButton(
                label: 'Ok',
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String> _generateTicketId() async {
    final firestore = FirebaseFirestore.instance;
    final counterRef = firestore.collection('ticket_counters').doc('counter');

    return await firestore.runTransaction((transaction) async {
      final counterSnapshot = await transaction.get(counterRef);

      int lastId;
      if (counterSnapshot.exists) {
        lastId = counterSnapshot['lastId'] as int;
      } else {
        lastId = 100100; // Valor inicial
      }

      int newId = lastId + 1;

      transaction.set(counterRef, {'lastId': newId});

      return '#$newId';
    });
  }

  void filterQuestions(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredQuestions = [];
      } else {
        filteredQuestions = allQuestions.where((question) {
          return question['question']
              .toLowerCase()
              .contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'inprogress':
        return const Color(0xFF00A355);
      case 'onhold':
        return const Color(0xFFFF9F1C);
      case 'completed':
        return _accent;
      case 'cancelled':
        return _danger;
      case 'opened':
      default:
        return const Color(0xFF9A91A8);
    }
  }

  // Função para converter status em texto amigável
  String getStatus(String status) {
    switch (status.toLowerCase()) {
      case 'inprogress':
        return 'Em análise';
      case 'onhold':
        return 'Em espera';
      case 'completed':
        return 'Concluído';
      case 'cancelled':
        return 'Cancelado';
      case 'opened':
      default:
        return 'Aberto';
    }
  }

  Widget _statusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: getStatusColor(status),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        getStatus(status).toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  void _showTicketDetails(BuildContext context, Map<String, dynamic> ticket) {
    final canCancel = ticket['status'].toLowerCase() != 'completed' &&
        ticket['status'].toLowerCase() != 'cancelled';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ticket ${ticket['id']}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ticket['title'],
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Aberto em:\n${DateFormat('dd/MM/yyyy HH:mm').format(ticket['createdAt'].toDate())}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _muted,
                          ),
                        ),
                      ),
                      _statusChip(ticket['status']),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Descrição',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ticket['message'],
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _muted,
                      height: 1.4,
                    ),
                  ),
                  if (ticket['images'] != null &&
                      ticket['images'].isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Imagens anexadas',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          List.generate(ticket['images'].length, (index) {
                        final imageUrl = ticket['images'][index];
                        return GestureDetector(
                          onTap: () {
                            final imageUrls =
                                List<String>.from(ticket['images']);
                            _showImageGallery(context, imageUrls, index);
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              imageUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                  if (ticket['status'].toLowerCase() == 'completed' ||
                      ticket['status'].toLowerCase() == 'onhold') ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Resposta',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket['response'] == ''
                          ? 'Ainda não foi respondido.'
                          : ticket['response'],
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (ticket['status'].toLowerCase() == 'cancelled') ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Motivo de cancelamento',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket['cancelReason'],
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (canCancel) ...[
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () =>
                                  _showCancelTicketPopup(context, ticket['id']),
                              borderRadius: BorderRadius.circular(14),
                              child: Ink(
                                height: 46,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: const Color(0xFFFFF0F3),
                                  border: Border.all(
                                      color: const Color(0xFFFFD0D9)),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Cancelar',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: _danger,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: _primaryButton(
                          label: 'Fechar',
                          height: 46,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showCancelTicketPopup(BuildContext context, String ticketId) {
    final motivoCancelamentoEC = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Cancelar ticket',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: _muted),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8DFF8)),
                  ),
                  child: TextField(
                    controller: motivoCancelamentoEC,
                    maxLines: 4,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _ink,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Informe o motivo do cancelamento',
                      hintStyle: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      if (motivoCancelamentoEC.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Por favor, informe um motivo para cancelamento.'),
                          ),
                        );
                        return;
                      }
                      _cancelTicket(
                          context, ticketId, motivoCancelamentoEC.text);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Ink(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: _danger,
                        boxShadow: [
                          BoxShadow(
                            color: _danger.withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Confirmar cancelamento',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _cancelTicket(
      BuildContext context, String ticketId, String motivo) async {
    try {
      // Consulta para encontrar o documento pelo campo "id"
      var querySnapshot = await FirebaseFirestore.instance
          .collection('tickets')
          .where('id', isEqualTo: ticketId)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Obtém o ID do documento real no Firestore
        String documentId = querySnapshot.docs.first.id;

        // Atualiza o documento encontrado
        await FirebaseFirestore.instance
            .collection('tickets')
            .doc(documentId)
            .update({
          'status': 'cancelled',
          'cancelReason': motivo,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket cancelado com sucesso.')),
        );

        // Fecha os dois diálogos
        Navigator.of(context).pop();
        Navigator.of(context).pop();

        setState(() {
          // Refetch os tickets para refletir as alterações na UI
          fetchUserTickets();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket não encontrado.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao cancelar o ticket: $e')),
      );
    }
  }

  void _showImageGallery(
      BuildContext context, List<String> images, int initialIndex) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        barrierColor: Colors.black,
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: Scaffold(
              backgroundColor: Colors.black,
              body: SafeArea(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PhotoViewGallery.builder(
                      itemCount: images.length,
                      pageController:
                          PageController(initialPage: initialIndex),
                      backgroundDecoration: const BoxDecoration(
                        color: Colors.black,
                      ),
                      builder: (context, index) {
                        return PhotoViewGalleryPageOptions(
                          imageProvider: NetworkImage(images[index]),
                          minScale: PhotoViewComputedScale.contained,
                          maxScale: PhotoViewComputedScale.covered * 2,
                          heroAttributes: PhotoViewHeroAttributes(
                            tag: images[index],
                          ),
                        );
                      },
                      scrollPhysics: const BouncingScrollPhysics(),
                    ),
                    Positioned(
                      top: 8,
                      left: 12,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.of(context).pop(),
                          child: Ink(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    searchEC.dispose();
    super.dispose();
  }

  Widget _buildHeader() {
    return Padding(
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
                  'Central de ajuda',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Dúvidas, suporte e tickets',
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
              Icons.support_agent_rounded,
              color: _accent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_selectedImageIndex != null) {
          setState(() => _selectedImageIndex = null);
        }
      },
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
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
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Como podemos ajudar?',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    height: 44,
                                    child: _buildSearchBox(context),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Image.asset(
                              'lib/assets/images/logo_festou.png',
                              width: 72,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _sectionTitle('Perguntas frequentes'),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _questionsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CustomLoadingIndicator();
                        } else if (snapshot.hasError) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'Erro ao carregar as perguntas.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: _muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'Nenhuma pergunta encontrada.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: _muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }

                        final limitedQuestions = snapshot.data!.length > 3
                            ? snapshot.data!.sublist(0, 3)
                            : snapshot.data!;

                        return SizedBox(
                          height: 128,
                          child: ListView.builder(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            clipBehavior: Clip.none,
                            scrollDirection: Axis.horizontal,
                            itemCount: limitedQuestions.length + 1,
                            itemBuilder: (context, index) {
                              if (index < limitedQuestions.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: QuestionWidget(
                                    text: limitedQuestions[index]['question'],
                                    response:
                                        limitedQuestions[index]['response'],
                                  ),
                                );
                              }

                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PerguntasFrequentes(
                                        perguntas: snapshot.data!,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 110,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF7F1FF),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                        color: const Color(0xFFE0D0FF)),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        color: _accent,
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        'Ver todos',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                          color: _accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('Suporte'),
                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Ainda precisa de ajuda? Abra um chamado para o suporte Festou.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _muted,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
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
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  setState(() {
                                    isExpanded = !isExpanded;
                                    if (isExpanded) {
                                      _animationController.forward();
                                    } else {
                                      _animationController.reverse();
                                    }
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 14),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF7F1FF),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.headset_mic_rounded,
                                          color: _accent,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Expanded(
                                        child: Text(
                                          'Iniciar um chamado',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: _ink,
                                          ),
                                        ),
                                      ),
                                      RotationTransition(
                                        turns: _iconRotationAnimation,
                                        child: const Icon(
                                          Icons.expand_more_rounded,
                                          color: _accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (isExpanded)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    14, 0, 14, 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomTextformfield(
                                      label: 'Título',
                                      controller: duvidaEC,
                                      fillColor: const Color(0xFFFAF7FC),
                                    ),
                                    const SizedBox(height: 12),
                                    CustomTextformfield(
                                      label: 'Mensagem',
                                      controller: mensagemEC,
                                      isBig: true,
                                      fillColor: const Color(0xFFFAF7FC),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'Upload de imagens (máx. 3)',
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: _ink,
                                            ),
                                          ),
                                        ),
                                        Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: _pickImages,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Ink(
                                              width: 40,
                                              height: 36,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFF9747FF),
                                                    Color(0xFF6100FF),
                                                  ],
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.add_photo_alternate_outlined,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    if (_images.isNotEmpty)
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: List.generate(_images.length,
                                            (index) {
                                          return GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _selectedImageIndex = index;
                                              });
                                            },
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  child: ColorFiltered(
                                                    colorFilter:
                                                        _selectedImageIndex ==
                                                                index
                                                            ? ColorFilter.mode(
                                                                Colors.black
                                                                    .withOpacity(
                                                                        0.45),
                                                                BlendMode
                                                                    .srcATop)
                                                            : const ColorFilter
                                                                .mode(
                                                                Colors
                                                                    .transparent,
                                                                BlendMode.dst),
                                                    child: Image.file(
                                                      _images[index],
                                                      width: 72,
                                                      height: 72,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                                if (_selectedImageIndex ==
                                                    index)
                                                  GestureDetector(
                                                    onTap: () =>
                                                        _removeImage(index),
                                                    child: Container(
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: _danger,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      padding:
                                                          const EdgeInsets.all(
                                                              6),
                                                      child: const Icon(
                                                        Icons
                                                            .delete_outline_rounded,
                                                        color: Colors.white,
                                                        size: 18,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          );
                                        }),
                                      )
                                    else
                                      const Text(
                                        'Se necessário, selecione até 3 imagens',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: _muted,
                                        ),
                                      ),
                                    const SizedBox(height: 16),
                                    _primaryButton(
                                      label: 'Abrir ticket',
                                      onTap: _submitTicket,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('Meus tickets'),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: fetchUserTickets(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'Erro ao carregar os tickets.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: _muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(
                                  16, 22, 16, 22),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                    color: const Color(0xFFE8DFF8)),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 34,
                                    color: _accent,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Nenhum ticket encontrado',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Você ainda não abriu nenhum ticket.\nAbra o seu em "Iniciar um chamado".',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: _muted,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final tickets = snapshot.data!;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount:
                                    ticketsToShow.clamp(0, tickets.length),
                                itemBuilder: (context, index) {
                                  final ticket = tickets[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadius.circular(18),
                                        onTap: () => _showTicketDetails(
                                            context, ticket),
                                        child: Ink(
                                          padding: const EdgeInsets.fromLTRB(
                                              16, 14, 16, 14),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            border: Border.all(
                                                color:
                                                    const Color(0xFFE8DFF8)),
                                            boxShadow: [
                                              BoxShadow(
                                                color:
                                                    _accent.withOpacity(0.05),
                                                blurRadius: 14,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      ticket['title'],
                                                      maxLines: 1,
                                                      overflow: TextOverflow
                                                          .ellipsis,
                                                      style: const TextStyle(
                                                        fontFamily: 'Inter',
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: _ink,
                                                      ),
                                                    ),
                                                  ),
                                                  _statusChip(
                                                      ticket['status']),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                ticket['message'],
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: _muted,
                                                  height: 1.35,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'ID: ${ticket['id']}',
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: _ink,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Criado em: ${DateFormat('dd/MM/yyyy').format(ticket['createdAt'].toDate())} às ${DateFormat('HH:mm').format(ticket['createdAt'].toDate())}h',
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
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (ticketsToShow < tickets.length)
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      ticketsToShow += 3;
                                    });
                                  },
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Ver mais',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w700,
                                          color: _accent,
                                        ),
                                      ),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: _accent,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (filteredQuestions.isNotEmpty && searchEC.text.isNotEmpty)
                Positioned(
                  width: MediaQuery.of(context).size.width - 72,
                  child: CompositedTransformFollower(
                    link: _layerLink,
                    showWhenUnlinked: false,
                    offset: const Offset(0, 48),
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white,
                      child: Container(
                        constraints: const BoxConstraints(maxHeight: 220),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE8DFF8)),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: filteredQuestions.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: Color(0xFFE8DFF8),
                          ),
                          itemBuilder: (context, index) {
                            return ListTile(
                              title: Text(
                                filteredQuestions[index]['question'],
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                              ),
                              onTap: () {
                                _showQuestionDialog(
                                  context,
                                  filteredQuestions[index]['question'],
                                  filteredQuestions[index]['response'],
                                );
                                searchEC.clear();
                                setState(() {
                                  filteredQuestions = [];
                                });
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
