import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final Widget message;
  final bool isCurrentUser;
  final bool isSelected;
  final String timestamp;
  final bool isSeen;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    required this.isSelected,
    required this.timestamp,
    required this.isSeen,
  });

  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isSelected ? const Color(0xFFF7F1FF) : Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Align(
        alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          decoration: BoxDecoration(
            gradient: isCurrentUser
                ? const LinearGradient(
                    colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isCurrentUser ? null : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isCurrentUser ? 18 : 6),
              bottomRight: Radius.circular(isCurrentUser ? 6 : 18),
            ),
            border: isCurrentUser
                ? null
                : Border.all(color: const Color(0xFFE8DFF8)),
            boxShadow: [
              BoxShadow(
                color: (isCurrentUser ? _accent : Colors.black)
                    .withOpacity(isCurrentUser ? 0.18 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          margin: EdgeInsets.only(
            left: isCurrentUser ? 48 : 16,
            right: isCurrentUser ? 16 : 48,
            top: 2,
            bottom: 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              message,
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timestamp,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: isCurrentUser
                          ? Colors.white.withOpacity(0.75)
                          : _muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isCurrentUser) ...[
                    const SizedBox(width: 4),
                    Image.asset(
                      isSeen
                          ? 'lib/assets/images/icon_double_check.png'
                          : 'lib/assets/images/icon_check.png',
                      width: 14,
                      height: 14,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
