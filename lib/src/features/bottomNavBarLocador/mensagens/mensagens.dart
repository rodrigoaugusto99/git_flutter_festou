import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/space%20card/widgets/chat_page.dart';
import 'package:festou/src/models/user_model.dart';
import 'package:lottie/lottie.dart';
import 'package:rxdart/rxdart.dart';

class Mensagens extends StatefulWidget {
  const Mensagens({super.key});

  @override
  _MensagensState createState() => _MensagensState();

  Stream<int> getTotalUnreadMessagesCount() {
    return _MensagensState().getTotalUnreadMessagesCount();
  }
}

class _MensagensState extends State<Mensagens> {
  static const _bg = Color(0xFFFFF9F5);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);
  static const _danger = Color(0xFFFF4D6D);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference chatRoomsCollection =
      FirebaseFirestore.instance.collection('chat_rooms');
  final CollectionReference usersCollection =
      FirebaseFirestore.instance.collection('users');
  Map<String, StreamSubscription> messageListeners = {};
  late Stream<QuerySnapshot> chatsStream;
  Set<String> selectedChatRoomIds = {};
  bool onLongPressSelection = false;
  int counterSelection = 0;

  @override
  void initState() {
    super.initState();
    chatsStream = getChatRooms();
  }

  @override
  void dispose() {
    _cancelAllMessageListeners();
    super.dispose();
  }

  void _cancelAllMessageListeners() {
    for (var listener in messageListeners.values) {
      listener.cancel();
    }
    messageListeners.clear();
  }

  Stream<QuerySnapshot> getChatRooms() {
    final currentUserID = _auth.currentUser!.uid;
    return _firestore
        .collection('chat_rooms')
        .where('chatRoomIDs', arrayContains: currentUserID)
        .snapshots();
  }

  void listenForNewMessages(String chatRoomID) {
    final currentUserID = _auth.currentUser!.uid;

    if (messageListeners.containsKey(chatRoomID)) {
      messageListeners[chatRoomID]?.cancel();
    }

    final subscription = _firestore
        .collection('chat_rooms')
        .doc(chatRoomID)
        .collection('messages')
        .where('receiverID', isEqualTo: currentUserID)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        _firestore.collection('chat_rooms').doc(chatRoomID).update({
          'deletionID$currentUserID': false,
        });
      }
    });

    messageListeners[chatRoomID] = subscription;
  }

  Stream<Map<String, dynamic>> getLastMessageAndUnreadCount(String chatRoomID) {
    final currentUserID = _auth.currentUser!.uid;
    return Rx.combineLatest2(
      _firestore
          .collection('chat_rooms')
          .doc(chatRoomID)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
        final messages = snapshot.docs.where((doc) {
          final data = doc.data();
          if (data['senderID'] == currentUserID &&
              data['deletionSender'] == true) {
            return false;
          }
          if (data['receiverID'] == currentUserID &&
              data['deletionRecipient'] == true) {
            return false;
          }
          return true;
        }).toList();
        return messages;
      }),
      _firestore
          .collection('chat_rooms')
          .doc(chatRoomID)
          .collection('messages')
          .where('isSeen', isEqualTo: false)
          .where('receiverID', isEqualTo: currentUserID)
          .snapshots()
          .map((snapshot) {
        int totalUnreadCount = 0;
        for (var messageDoc in snapshot.docs) {
          var data = messageDoc.data();
          if ((data['senderID'] == currentUserID &&
                  data['deletionSender'] == true) ||
              (data['receiverID'] == currentUserID &&
                  data['deletionRecipient'] == true)) {
            continue;
          }
          totalUnreadCount++;
        }
        return totalUnreadCount;
      }),
      (messages, unreadCount) {
        return {'messages': messages, 'unreadCount': unreadCount};
      },
    );
  }

  Future<DocumentSnapshot> getUserDocumentById(String userId) async {
    final userDocument =
        await usersCollection.where('uid', isEqualTo: userId).get();

    if (userDocument.docs.isNotEmpty) {
      return userDocument.docs[0];
    }

    throw Exception("Usuário não encontrado");
  }

  Stream<int> getTotalUnreadMessagesCount() {
    final currentUserID = _auth.currentUser!.uid;
    return _firestore
        .collection('chat_rooms')
        .where('chatRoomIDs', arrayContains: currentUserID)
        .snapshots()
        .asyncMap((snapshot) async {
      int totalUnreadCount = 0;
      for (var doc in snapshot.docs) {
        var unreadMessagesCount = await doc.reference
            .collection('messages')
            .where('isSeen', isEqualTo: false)
            .where('receiverID', isEqualTo: currentUserID)
            .get();

        for (var messageDoc in unreadMessagesCount.docs) {
          var data = messageDoc.data();
          if ((data['senderID'] == currentUserID &&
                  data['deletionSender'] == true) ||
              (data['receiverID'] == currentUserID &&
                  data['deletionRecipient'] == true)) {
            continue;
          }
          totalUnreadCount++;
        }
      }
      return totalUnreadCount;
    });
  }

  Future<UserModel> getUserById(String id) async {
    final userDocument = await getUserDocumentById(id);
    final userData = userDocument.data() as Map<String, dynamic>;
    return UserModel.fromMap(userData);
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

  void selectChatRoom(String chatRoomId) {
    setState(() {
      if (selectedChatRoomIds.contains(chatRoomId)) {
        selectedChatRoomIds.remove(chatRoomId);
        counterSelection--;
        if (counterSelection == 0) {
          onLongPressSelection = false;
        }
      } else {
        selectedChatRoomIds.add(chatRoomId);
        counterSelection++;
      }
    });
  }

  void deselectAllChatRooms() {
    setState(() {
      selectedChatRoomIds.clear();
      onLongPressSelection = false;
      counterSelection = 0;
    });
  }

  Future<void> deleteSelectedChatRooms() async {
    final currentUserID = _auth.currentUser!.uid;

    WriteBatch batch = _firestore.batch();

    for (var chatRoomId in selectedChatRoomIds) {
      var ids = chatRoomId.split('_');

      final messageCollection =
          chatRoomsCollection.doc(chatRoomId).collection('messages');

      QuerySnapshot allMessagesSnapshot = await messageCollection.get();

      for (var doc in allMessagesSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        if (data['senderID'] == currentUserID) {
          if (data['deletionRecipient'] == true) {
            batch.delete(messageCollection.doc(doc.id));
          } else {
            batch.update(
                messageCollection.doc(doc.id), {'deletionSender': true});
          }
        }
        if (data['receiverID'] == currentUserID) {
          if (data['deletionSender'] == true) {
            batch.delete(messageCollection.doc(doc.id));
          } else {
            batch.update(
                messageCollection.doc(doc.id), {'deletionRecipient': true});
          }
        }
      }

      DocumentReference<Map<String, dynamic>> chatRoomDocRef =
          _firestore.collection('chat_rooms').doc(chatRoomId);

      String otherUserID;

      if (ids[0] == ids[1]) {
        otherUserID = ids[0];
      } else {
        otherUserID = ids.firstWhere((id) => id != currentUserID);
      }

      DocumentSnapshot<Map<String, dynamic>> chatRoomDoc =
          await chatRoomDocRef.get();

      Map<String, dynamic>? chatRoomData = chatRoomDoc.data();

      if (chatRoomData != null &&
          chatRoomData['deletionID$otherUserID'] == true) {
        batch.delete(chatRoomDocRef);
      } else if (chatRoomData != null) {
        batch.update(chatRoomDocRef, {'deletionID$currentUserID': true});
      }
    }

    await batch.commit();

    deselectAllChatRooms();
    setState(() {
      chatsStream = getChatRooms();
    });
  }

  String formatMessageDate(DateTime dateTime) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime yesterday = today.subtract(const Duration(days: 1));

    if (dateTime.isAfter(today)) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (dateTime.isAfter(yesterday)) {
      return 'Ontem';
    } else {
      return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
    }
  }

  Future<bool?> _showDeleteDialog() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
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
              children: [
                Lottie.asset(
                  'lib/assets/animations/warning.json',
                  width: 80,
                  height: 80,
                  repeat: false,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Excluir conversas',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tem certeza que deseja apagar as conversas selecionadas?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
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

  Widget _buildHeader({required bool showBack}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          if (showBack || onLongPressSelection)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onLongPressSelection
                    ? deselectAllChatRooms()
                    : Navigator.of(context).pop(),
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
                  child: Icon(
                    onLongPressSelection
                        ? Icons.close_rounded
                        : Icons.arrow_back_rounded,
                    color: _ink,
                    size: 22,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  onLongPressSelection
                      ? '$counterSelection selecionada${counterSelection == 1 ? '' : 's'}'
                      : 'Mensagens',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  onLongPressSelection
                      ? 'Toque para selecionar conversas'
                      : 'Suas conversas recentes',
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
          if (onLongPressSelection)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  final confirmDeletion = await _showDeleteDialog();
                  if (confirmDeletion == true) {
                    await deleteSelectedChatRooms();
                  }
                },
                child: Ink(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F3),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFFD0D9)),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: _danger,
                    size: 22,
                  ),
                ),
              ),
            )
          else
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F1FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: _accent,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'lib/assets/animations/no_messages.json',
            width: 110,
            height: 110,
            repeat: true,
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhuma conversa disponível',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Assim que alguém entrar em contato, sua conversa aparecerá aqui.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _muted,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserID = _auth.currentUser!.uid;
    return FutureBuilder<UserModel>(
      future: getUserById(currentUserID),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: _bg,
            body: Center(
              child: Text(
                'Erro ao carregar o usuário',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: _muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        } else if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: _bg,
            body: CustomLoadingIndicator(),
          );
        } else {
          UserModel user = snapshot.data!;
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
                    _buildHeader(showBack: !user.locador),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: chatsStream,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                            child: Text(
                              'Erro ao carregar os dados',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: _muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        } else if (!snapshot.hasData) {
                          return const SizedBox.shrink();
                        } else {
                          final filteredDocs = snapshot.data!.docs.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return data['deletionID$currentUserID'] != true;
                          }).toList();

                          Future<bool> hasMessages() async {
                            for (var doc in filteredDocs) {
                              final subCollection = await doc.reference
                                  .collection('messages')
                                  .get();
                              if (subCollection.docs.isNotEmpty) {
                                return true;
                              }
                            }
                            return false;
                          }

                          return FutureBuilder<bool>(
                            future: hasMessages(),
                            builder: (context, snapshotMessage) {
                              if (!snapshotMessage.hasData) {
                                return const CustomLoadingIndicator();
                              } else if (filteredDocs.isEmpty ||
                                  !snapshotMessage.data!) {
                                return _emptyState();
                              }

                              return buildChatRoomList(snapshot.data!);
                            },
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            ),
          );
        }
      },
    );
  }

  Widget buildChatRoomList(QuerySnapshot chats) {
    List<DocumentSnapshot> chatRooms = chats.docs;
    chatRooms.sort((a, b) {
      Timestamp aTimestamp =
          (a.data() as Map<String, dynamic>)['lastMessageTimestamp'];
      Timestamp bTimestamp =
          (b.data() as Map<String, dynamic>)['lastMessageTimestamp'];
      return bTimestamp.compareTo(aTimestamp);
    });

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: chatRooms.length,
      itemBuilder: (context, index) {
        final chatRoom = chatRooms[index];
        final chatRoomData = chatRoom.data() as Map<String, dynamic>;
        final chatRoomIDs = chatRoomData['chatRoomIDs'] as List<dynamic>;
        final currentUserID = _auth.currentUser!.uid;

        bool idsIguais =
            chatRoomIDs.every((element) => element == chatRoomIDs[0]);

        Future<String>? otherNameFuture;
        Future<String>? otherAvatarFuture;
        String name = '';
        String otherUserID = '';

        if (!idsIguais) {
          otherUserID = chatRoomIDs.firstWhere((id) => id != currentUserID);
          otherNameFuture = getNameById(otherUserID);
          otherAvatarFuture = getAvatarById(otherUserID);
        } else {
          name = 'Você';
          otherUserID = currentUserID;
          otherAvatarFuture = getAvatarById(currentUserID);
        }

        return FutureBuilder<String>(
          future: otherNameFuture,
          builder: (context, snapshot) {
            if (idsIguais) {
              name = 'Você';
            } else {
              name = snapshot.data ?? '';
            }

            return FutureBuilder<String>(
              future: otherAvatarFuture,
              builder: (context, avatarSnapshot) {
                String avatarUrl = avatarSnapshot.data ?? '';

                return StreamBuilder<Map<String, dynamic>>(
                  stream: getLastMessageAndUnreadCount(chatRoom.id),
                  builder: (context, combinedSnapshot) {
                    if (combinedSnapshot.hasError) {
                      return const Text('Erro ao carregar a mensagem');
                    } else if (!combinedSnapshot.hasData) {
                      return const SizedBox.shrink();
                    } else {
                      final messages = combinedSnapshot.data!['messages']
                          as List<QueryDocumentSnapshot<Map<String, dynamic>>>;
                      final unreadCount =
                          combinedSnapshot.data!['unreadCount'] as int;

                      if (messages.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      String lastMessage = '';
                      DateTime? lastMessageTime;
                      for (var chat in messages) {
                        final lastMessageData = chat.data();
                        if (lastMessageData['senderID'] == currentUserID &&
                            (lastMessageData['deletionSender'] ?? false)) {
                          continue;
                        } else if (lastMessageData['receiverID'] ==
                                currentUserID &&
                            (lastMessageData['deletionRecipient'] ?? false)) {
                          continue;
                        } else {
                          lastMessage = lastMessageData['message']
                              .replaceAll('\n', ' ') as String;

                          if (lastMessageData['timestamp'] != null) {
                            lastMessageTime =
                                (lastMessageData['timestamp'] as Timestamp)
                                    .toDate();
                          } else {
                            lastMessageTime = DateTime.now();
                          }
                          break;
                        }
                      }

                      final isSelected =
                          selectedChatRoomIds.contains(chatRoom.id);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onLongPress: () {
                              if (!onLongPressSelection) {
                                selectChatRoom(chatRoom.id);
                                onLongPressSelection = true;
                              }
                            },
                            onTap: () {
                              if (onLongPressSelection) {
                                selectChatRoom(chatRoom.id);
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ChatPage(
                                      receiverID: otherUserID,
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Ink(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFF7F1FF)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFD8C4FF)
                                      : const Color(0xFFE8DFF8),
                                ),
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
                                  Stack(
                                    children: [
                                      Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF7F1FF),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: avatarUrl.isNotEmpty
                                            ? Image.network(
                                                avatarUrl,
                                                fit: BoxFit.cover,
                                              )
                                            : Center(
                                                child: Text(
                                                  name.isNotEmpty
                                                      ? name[0].toUpperCase()
                                                      : '?',
                                                  style: const TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                    color: _accent,
                                                  ),
                                                ),
                                              ),
                                      ),
                                      if (isSelected)
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              color: _accent,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 2,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.check_rounded,
                                              size: 12,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                name,
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: _ink,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (lastMessageTime != null)
                                              Text(
                                                formatMessageDate(
                                                    lastMessageTime),
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 11,
                                                  fontWeight: unreadCount > 0
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  color: unreadCount > 0
                                                      ? _accent
                                                      : _muted,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                lastMessage,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 12,
                                                  fontWeight: unreadCount > 0
                                                      ? FontWeight.w600
                                                      : FontWeight.w500,
                                                  color: unreadCount > 0
                                                      ? _ink
                                                      : _muted,
                                                ),
                                              ),
                                            ),
                                            if (unreadCount > 0) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                constraints:
                                                    const BoxConstraints(
                                                  minWidth: 22,
                                                  minHeight: 22,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6),
                                                decoration: BoxDecoration(
                                                  color: _accent,
                                                  borderRadius:
                                                      BorderRadius.circular(11),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  unreadCount.toString(),
                                                  style: const TextStyle(
                                                    fontFamily: 'Inter',
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
