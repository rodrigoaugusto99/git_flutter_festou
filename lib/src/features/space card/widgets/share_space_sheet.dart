import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/services/chat_services.dart';
import 'package:social_share/social_share.dart';

Future<void> showShareSpaceSheet({
  required BuildContext context,
  required String spaceId,
  required String spaceTitle,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ShareSpaceSheet(
      spaceId: spaceId,
      spaceTitle: spaceTitle,
    ),
  );
}

String generateSpaceLink(String spaceId) {
  return 'https://flutterfestou.web.app/espaco/$spaceId';
}

class _ChatContact {
  final String userId;
  final String name;
  final String avatarUrl;
  final DateTime lastMessageAt;

  const _ChatContact({
    required this.userId,
    required this.name,
    required this.avatarUrl,
    required this.lastMessageAt,
  });
}

class _ShareSpaceSheet extends StatefulWidget {
  final String spaceId;
  final String spaceTitle;

  const _ShareSpaceSheet({
    required this.spaceId,
    required this.spaceTitle,
  });

  @override
  State<_ShareSpaceSheet> createState() => _ShareSpaceSheetState();
}

class _ShareSpaceSheetState extends State<_ShareSpaceSheet> {
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  late Future<List<_ChatContact>> _contactsFuture;

  @override
  void initState() {
    super.initState();
    _contactsFuture = _loadContacts();
  }

  String get _spaceLink => generateSpaceLink(widget.spaceId);

  String get _shareMessage =>
      'Confira este espaço: ${widget.spaceTitle}\n$_spaceLink';

  Future<List<_ChatContact>> _loadContacts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final snapshot = await FirebaseFirestore.instance
        .collection('chat_rooms')
        .where('chatRoomIDs', arrayContains: uid)
        .get();

    final contacts = <_ChatContact>[];
    final seen = <String>{};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (data['deletionID$uid'] == true) continue;

      final ids = List<String>.from(data['chatRoomIDs'] ?? const []);
      final otherId = ids.firstWhere((id) => id != uid, orElse: () => '');
      if (otherId.isEmpty || otherId == uid || seen.contains(otherId)) {
        continue;
      }

      try {
        final userSnap = await FirebaseFirestore.instance
            .collection('users')
            .where('uid', isEqualTo: otherId)
            .limit(1)
            .get();
        if (userSnap.docs.isEmpty) continue;

        final userData = userSnap.docs.first.data();
        final lastTs = data['lastMessageTimestamp'];
        final lastMessageAt = lastTs is Timestamp
            ? lastTs.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);

        seen.add(otherId);
        contacts.add(
          _ChatContact(
            userId: otherId,
            name: (userData['name'] as String?)?.trim().isNotEmpty == true
                ? userData['name'] as String
                : 'Usuário',
            avatarUrl: (userData['avatar_url'] as String?) ?? '',
            lastMessageAt: lastMessageAt,
          ),
        );
      } catch (_) {
        continue;
      }
    }

    contacts.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return contacts;
  }

  Future<void> _shareExternally() async {
    Navigator.of(context).pop();
    await SocialShare.shareOptions(_shareMessage);
  }

  Future<void> _shareWithContact(_ChatContact contact) async {
    try {
      await ChatServices().sendMessage(contact.userId, _shareMessage);
      if (!mounted) return;
      Navigator.of(context).pop();
      Messages.showSuccess(
        'Espaço enviado para ${contact.name}',
        context,
      );
    } catch (_) {
      if (!mounted) return;
      Messages.showError('Não foi possível enviar a mensagem', context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.72,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFFAF7FC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD9CFF0),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compartilhar espaço',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Envie pelo chat ou por outros apps',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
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
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(12),
                    child: Ink(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE8DFF8)),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: _ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _shareExternally,
                borderRadius: BorderRadius.circular(16),
                child: Ink(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8DFF8)),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF7F1FF), Color(0xFFEFE4FF)],
                          ),
                          border: Border.all(color: const Color(0xFFE0D0FF)),
                        ),
                        child: const Icon(
                          Icons.ios_share_rounded,
                          color: _accent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Compartilhar externamente',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'WhatsApp, Instagram e outros apps',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFB5A9C5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Enviar nas mensagens',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ),
          ),
          Flexible(
            child: FutureBuilder<List<_ChatContact>>(
              future: _contactsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: _accent,
                        ),
                      ),
                    ),
                  );
                }

                final contacts = snapshot.data ?? const [];
                if (contacts.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottom),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE8DFF8)),
                      ),
                      child: const Text(
                        'Você ainda não tem conversas para compartilhar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _muted,
                        ),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
                  itemCount: contacts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _shareWithContact(contact),
                        borderRadius: BorderRadius.circular(16),
                        child: Ink(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: const Color(0xFFE8DFF8)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFFF3EBFF),
                                backgroundImage: contact.avatarUrl.isNotEmpty
                                    ? NetworkImage(contact.avatarUrl)
                                    : null,
                                child: contact.avatarUrl.isEmpty
                                    ? Text(
                                        contact.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w700,
                                          color: _accent,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  contact.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: _ink,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7F1FF),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: const Color(0xFFE0D0FF),
                                  ),
                                ),
                                child: const Text(
                                  'Enviar',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
