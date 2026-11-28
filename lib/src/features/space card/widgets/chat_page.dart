import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/space%20card/widgets/expandable_message.dart';
import 'package:festou/src/services/chat_services.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:intl/intl.dart';

class ChatPage extends StatefulWidget {
  final String receiverID;
  const ChatPage({
    super.key,
    required this.receiverID,
  });

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const _bg = Color(0xFFFFF9F5);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  final FocusNode messageFocusNode = FocusNode();
  final messageEC = TextEditingController();
  final ChatServices _chatServices = ChatServices();
  Set<String> selectedMessageIds = {};
  final CollectionReference chatRoomsCollection =
      FirebaseFirestore.instance.collection('chat_rooms');
  bool onLongPressSelection = false;
  int counterSelection = 0;
  bool isEmojiVisible = false;
  bool notWait = false;
  String userID = FirebaseAuth.instance.currentUser!.uid;
  bool isTyping = false;
  Timer? _writingTimer;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    messageEC.dispose();
    _writingTimer?.cancel();
    super.dispose();
  }

  Future<void> _markMessagesAsSeen() async {
    await _chatServices.markMessagesAsSeen(widget.receiverID);
  }

  void sendMessage() async {
    if (messageEC.text.isNotEmpty) {
      _chatServices.sendMessage(widget.receiverID, messageEC.text);
      messageEC.clear();
    }
  }

  void selectMessage(String messageId) {
    setState(() {
      notWait = true;
      if (selectedMessageIds.contains(messageId)) {
        selectedMessageIds.remove(messageId);
        counterSelection--;
        if (counterSelection == 0) {
          onLongPressSelection = false;
        }
      } else {
        selectedMessageIds.add(messageId);
        counterSelection++;
      }
    });
  }

  void deselectAllMessages() {
    setState(() {
      selectedMessageIds.clear();
      onLongPressSelection = false;
      counterSelection = 0;
    });
  }

  void copyMessage() {
    if (selectedMessageIds.isNotEmpty) {
      List<Future<Map<String, dynamic>>> messageFutures = selectedMessageIds
          .map((messageId) {
            DocumentReference docRef = chatRoomsCollection
                .doc(getChatRoomId())
                .collection('messages')
                .doc(messageId);
            return docRef.get().then((DocumentSnapshot doc) async {
              if (doc.exists) {
                Map<String, dynamic>? data =
                    doc.data() as Map<String, dynamic>?;
                if (data != null) {
                  String senderID = data['senderID'];
                  String message = data['message'];
                  Timestamp timestamp = data['timestamp'];
                  String formattedDate = formatDate(timestamp.toDate());
                  String formattedTime = formatTime(timestamp.toDate());
                  String senderName;

                  if (senderID == userID) {
                    senderName = "Você";
                  } else {
                    senderName = await getNameById(senderID);
                  }

                  return {
                    'formattedMessage':
                        "$senderName diz em $formattedDate, $formattedTime: $message",
                    'timestamp': timestamp
                  };
                }
              }
              return {'formattedMessage': '', 'timestamp': Timestamp.now()};
            }).catchError((error) {
              return {'formattedMessage': '', 'timestamp': Timestamp.now()};
            });
          })
          .toList()
          .cast<Future<Map<String, dynamic>>>();

      Future.wait(messageFutures).then((List<Map<String, dynamic>> messages) {
        messages.sort((a, b) => a['timestamp'].compareTo(b['timestamp']));
        String combinedMessage =
            messages.map((message) => message['formattedMessage']).join('\n');
        Clipboard.setData(ClipboardData(text: combinedMessage));
        deselectAllMessages();
        Messages.showSuccess2(
            counterSelection > 1 ? 'Mensagens copiadas' : 'Mensagem copiada',
            context);
      });
    }
  }

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  String formatTime(DateTime date) {
    return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}h";
  }

  Future<bool?> _confirmDialog({
    required String title,
    required String message,
  }) {
    return showDialog<bool>(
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
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: _danger,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(false),
                          borderRadius: BorderRadius.circular(14),
                          child: Ink(
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Colors.white,
                              border:
                                  Border.all(color: const Color(0xFFE0D0FF)),
                            ),
                            child: const Center(
                              child: Text(
                                'Cancelar',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: _accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(true),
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
                                'Excluir',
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
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> deleteMessage(
      Set<String> messagesIds, int messagesToDelete) async {
    final chatRoomId = getChatRoomId();
    final messageCollection =
        chatRoomsCollection.doc(chatRoomId).collection('messages');
    final context = this.context;
    final remainingMessages = await messageCollection.get();
    final totalRemainingMessages = remainingMessages.size - messagesToDelete;

    try {
      bool? confirmDeletionMessage = await _confirmDialog(
        title: 'Confirmar exclusão',
        message: messagesToDelete > 1
            ? 'Tem certeza que deseja apagar as mensagens?'
            : 'Tem certeza que deseja apagar a mensagem?',
      );

      if (confirmDeletionMessage != true) {
        deselectAllMessages();
        return;
      }

      for (var messageId in messagesIds) {
        DocumentSnapshot snapshot =
            await messageCollection.doc(messageId).get();
        if (snapshot.exists) {
          Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
          if (data['senderID'] == userID) {
            if (data['deletionRecipient'] == true) {
              await messageCollection.doc(messageId).delete();
            } else {
              await messageCollection
                  .doc(messageId)
                  .update({'deletionSender': true});
            }
          } else {
            if (data['deletionSender'] == true) {
              await messageCollection.doc(messageId).delete();
            } else {
              await messageCollection
                  .doc(messageId)
                  .update({'deletionRecipient': true});
            }
          }
        }
      }

      if (totalRemainingMessages == 0) {
        bool? confirmDeletionChat = await _confirmDialog(
          title: 'Apagar conversa',
          message:
              'Não há mais mensagens no chat, deseja apagar a conversa?',
        );

        if (confirmDeletionChat == true) {
          await chatRoomsCollection.doc(chatRoomId).delete();

          if (mounted) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              '/home2',
              (Route<dynamic> route) => false,
              arguments: 2,
            );
            Messages.showSuccess2('Conversa apagada', context);
          }
        } else {
          deselectAllMessages();
        }
      } else {
        deselectAllMessages();
        setState(() {
          notWait = true;
        });

        Messages.showSuccess2(
            counterSelection > 1 ? 'Mensagens excluídas' : 'Mensagem excluída',
            context);
      }
    } catch (e) {
      Messages.showError('Erro ao excluir mensagem: $e', context);
    }
  }

  String getChatRoomId() {
    List<String> ids = [userID, widget.receiverID];
    ids.sort();
    return ids.join('_');
  }

  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');

  Future<DocumentSnapshot> getUserDocumentById(String userId) async {
    final userDocument =
        await usersCollection.where('uid', isEqualTo: userId).get();

    if (userDocument.docs.isNotEmpty) {
      return userDocument.docs[0];
    }

    throw Exception("Usuário não encontrado");
  }

  Future<String> getNameById(String id) async {
    final userDocument = await getUserDocumentById(id);
    final userData = userDocument.data() as Map<String, dynamic>;
    return userData['name'];
  }

  Future<String> getAvatarById(String id) async {
    final userDocument = await getUserDocumentById(id);
    final userData = userDocument.data() as Map<String, dynamic>;
    return userData['avatar_url'];
  }

  Widget _headerActionButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? background,
    Color? iconColor,
    Color? borderColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: background ?? Colors.white,
            border: Border.all(color: borderColor ?? const Color(0xFFE8DFF8)),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.07),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: iconColor ?? _ink,
            size: 20,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _chatServices.getChatRoomId(userID, widget.receiverID);
    final selecting = selectedMessageIds.isNotEmpty;

    return Scaffold(
      backgroundColor: _bg,
      body: Container(
        decoration: const BoxDecoration(
          color: _bg,
          image: DecorationImage(
            image: AssetImage('lib/assets/images/background_confete.png'),
            fit: BoxFit.contain,
            repeat: ImageRepeat.repeat,
            opacity: 0.35,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  children: [
                    _headerActionButton(
                      icon: selecting
                          ? Icons.close_rounded
                          : Icons.arrow_back_rounded,
                      onTap: () => selecting
                          ? deselectAllMessages()
                          : Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: selecting
                          ? Text(
                              '$counterSelection selecionada${counterSelection == 1 ? '' : 's'}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: _ink,
                              ),
                            )
                          : FutureBuilder<String>(
                              future: getNameById(widget.receiverID),
                              builder: (context, snapshot) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      snapshot.data ?? 'Usuário',
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 18,
                                        letterSpacing: -0.2,
                                        color: _ink,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Conversa',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w500,
                                        fontSize: 12,
                                        color: _muted,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                    if (selecting) ...[
                      _headerActionButton(
                        icon: Icons.copy_rounded,
                        onTap: copyMessage,
                        background: const Color(0xFFF7F1FF),
                        borderColor: const Color(0xFFE0D0FF),
                        iconColor: _accent,
                      ),
                      const SizedBox(width: 8),
                      _headerActionButton(
                        icon: Icons.delete_outline_rounded,
                        onTap: () {
                          deleteMessage(
                              selectedMessageIds, selectedMessageIds.length);
                        },
                        background: const Color(0xFFFFF0F3),
                        borderColor: const Color(0xFFFFD0D9),
                        iconColor: _danger,
                      ),
                    ] else
                      FutureBuilder<String>(
                        future: getAvatarById(widget.receiverID),
                        builder: (context, snapshotPhoto) {
                          final avatarUrl = snapshotPhoto.data ?? '';
                          if (avatarUrl.isEmpty) {
                            return Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F1FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: const Color(0xFFE8DFF8)),
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                color: _accent,
                              ),
                            );
                          }

                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (BuildContext context) {
                                  return FutureBuilder<String>(
                                    future: getNameById(widget.receiverID),
                                    builder: (context, snapshotName) {
                                      return Scaffold(
                                        appBar: AppBar(
                                          title: Text(
                                            snapshotName.data ?? '',
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          foregroundColor: Colors.white,
                                          backgroundColor: Colors.transparent,
                                          elevation: 0,
                                        ),
                                        backgroundColor: Colors.black,
                                        body: AlertDialog(
                                          contentPadding:
                                              EdgeInsetsDirectional.zero,
                                          content: Hero(
                                            tag: 'x',
                                            child: Image.network(
                                              avatarUrl,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: const Color(0xFFE8DFF8)),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Hero(
                                tag: 'x',
                                child: Image.network(
                                  avatarUrl,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder(
                  stream:
                      _chatServices.getMessages(userID, widget.receiverID),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Erro ao carregar mensagens',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: _muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !notWait) {
                      return const SizedBox.shrink();
                    }
                    notWait = false;

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _markMessagesAsSeen();
                    });

                    List<DocumentSnapshot> filteredDocs =
                        snapshot.data!.docs.where((doc) {
                      Map<String, dynamic> data =
                          doc.data() as Map<String, dynamic>;
                      return !((data['receiverID'] == userID &&
                              data['deletionRecipient'] == true) ||
                          (data['senderID'] == userID &&
                              data['deletionSender'] == true));
                    }).toList();

                    return ListView.builder(
                      reverse: true,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 8, top: 8),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        DocumentSnapshot? nextDoc =
                            index > 0 ? filteredDocs[index - 1] : null;
                        DocumentSnapshot? previousDoc =
                            index < filteredDocs.length - 1
                                ? filteredDocs[index + 1]
                                : null;
                        return _buildMessageItem(
                          filteredDocs[index],
                          nextDoc,
                          previousDoc,
                        );
                      },
                    );
                  },
                ),
              ),
              _buildUserInput(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageItem(
    DocumentSnapshot doc,
    DocumentSnapshot? nextDoc,
    DocumentSnapshot? previousDoc,
  ) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    Map<String, dynamic>? nextData = nextDoc?.data() as Map<String, dynamic>?;
    Map<String, dynamic>? previousData =
        previousDoc?.data() as Map<String, dynamic>?;

    final user = FirebaseAuth.instance.currentUser!;
    bool isCurrentUser = data['senderID'] == user.uid;
    bool isSameUserAsNext =
        nextData != null && data['senderID'] == nextData['senderID'];
    String messageId = doc.id;

    bool isSelected = selectedMessageIds.contains(messageId);

    double marginBottom = isSameUserAsNext ? 2 : 16;

    Timestamp timestamp;
    if (data.containsKey('timestamp') && data['timestamp'] != null) {
      timestamp = data['timestamp'] as Timestamp;
    } else {
      timestamp = Timestamp.now();
    }
    bool isSeen = data['isSeen'] ?? false;

    final messageDate = timestamp.toDate();
    final showDateTag = previousData == null ||
        !_isSameCalendarDay(
          messageDate,
          (previousData['timestamp'] as Timestamp? ?? Timestamp.now()).toDate(),
        );

    return Column(
      children: [
        if (showDateTag) _ChatDayTag(label: _chatDayLabel(messageDate)),
        GestureDetector(
          onLongPress: () {
            if (!onLongPressSelection) {
              selectMessage(messageId);
              onLongPressSelection = true;
            }
          },
          onTap: () {
            if (onLongPressSelection) {
              selectMessage(messageId);
            }
          },
          child: Container(
            margin: EdgeInsets.only(bottom: marginBottom),
            child: ExpandableMessage(
              message: data['message'],
              isCurrentUser: isCurrentUser,
              isSelected: isSelected,
              timestamp: formatTimestamp(timestamp),
              isSeen: isSeen,
            ),
          ),
        ),
      ],
    );
  }

  bool _isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _startOfCurrentWeek(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final daysFromSunday = today.weekday % 7;
    return today.subtract(Duration(days: daysFromSunday));
  }

  bool _isInCurrentWeek(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = _startOfCurrentWeek(DateTime.now());
    final end = start.add(const Duration(days: 6));
    return !day.isBefore(start) && !day.isAfter(end);
  }

  String _chatDayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (day == today) return 'Hoje';
    if (day == yesterday) return 'Ontem';

    if (_isInCurrentWeek(date)) {
      final weekday = DateFormat('EEEE', 'pt_BR').format(date);
      return weekday[0].toUpperCase() + weekday.substring(1);
    }
    return DateFormat("d 'de' MMM yyyy", 'pt_BR').format(date);
  }

  String formatTimestamp(Timestamp timestamp) {
    final DateTime dateTime = timestamp.toDate();
    return "${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  Widget _buildUserInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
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
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: const Color(0xFFFAF7FC),
                      border: Border.all(color: const Color(0xFFE8DFF8)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Image.asset(
                            isEmojiVisible
                                ? 'lib/assets/images/icon_teclado.png'
                                : 'lib/assets/images/icon_emoji.png',
                            width: 24,
                          ),
                          onPressed: () {
                            setState(() {
                              if (isEmojiVisible) {
                                isEmojiVisible = false;
                                notWait = true;
                                FocusScope.of(context)
                                    .requestFocus(messageFocusNode);
                              } else {
                                isEmojiVisible = true;
                                notWait = true;
                                FocusScope.of(context).unfocus();
                              }
                            });
                          },
                        ),
                        Expanded(
                          child: TextField(
                            focusNode: messageFocusNode,
                            controller: messageEC,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _ink,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Mensagem',
                              hintStyle: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: _muted,
                              ),
                            ),
                            onTap: () {
                              if (isEmojiVisible) {
                                setState(() {
                                  isEmojiVisible = false;
                                });
                              }
                            },
                            minLines: 1,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: sendMessage,
                    borderRadius: BorderRadius.circular(16),
                    child: Ink(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _accent.withOpacity(0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Offstage(
            offstage: !isEmojiVisible,
            child: SizedBox(
              height: 250,
              child: EmojiPicker(
                onEmojiSelected: (category, emoji) {
                  setState(() {
                    messageEC.text += emoji.emoji;
                    notWait = true;
                  });
                },
                config: Config(
                  emojiViewConfig: const EmojiViewConfig(
                    columns: 8,
                    emojiSizeMax: 32.0,
                    verticalSpacing: 0,
                    horizontalSpacing: 0,
                    gridPadding: EdgeInsets.zero,
                    recentsLimit: 32,
                    replaceEmojiOnLimitExceed: false,
                    noRecents: DefaultNoRecentsWidget,
                    buttonMode: ButtonMode.MATERIAL,
                  ),
                  bottomActionBarConfig: BottomActionBarConfig(
                    showBackspaceButton: true,
                    customBottomActionBar: (config, state, showSearchView) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.search,
                                color: Color(0xFF9747FF)),
                            onPressed: showSearchView,
                          ),
                          IconButton(
                            icon: const Icon(Icons.backspace,
                                color: Color(0xFF9747FF)),
                            onPressed: () {
                              setState(() {
                                if (messageEC.text.isNotEmpty) {
                                  notWait = true;
                                  messageEC.text = messageEC.text.characters
                                      .skipLast(1)
                                      .toString();
                                }
                              });
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatDayTag extends StatelessWidget {
  final String label;

  const _ChatDayTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F0F6),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: const Color(0xFFE6E1EC)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Color(0xFF8A8096),
            ),
          ),
        ),
      ),
    );
  }
}
