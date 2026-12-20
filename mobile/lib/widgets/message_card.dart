import 'package:flutter/material.dart';

import '../config/profile_colors.dart';
import '../models/message.dart';

/// Carte d'un message. [isInbox] = true : vue développeur (expéditeur,
/// bouton "Marquer comme lu"). false : vue organisation (destinataire).
class MessageCard extends StatelessWidget {
  const MessageCard({
    required this.message,
    required this.isInbox,
    this.onMarkAsRead,
    super.key,
  });

  final Message message;
  final bool isInbox;
  final VoidCallback? onMarkAsRead;

  @override
  Widget build(BuildContext context) {
    final isUnread = isInbox && !message.read;
    final correspondent = isInbox
        ? message.senderName
        : 'À : ${message.recipientName}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ProfileColors.white,
        border: Border.all(
          color: isUnread ? const Color(0xFFB9DEC8) : ProfileColors.cardBorder,
          width: isUnread ? 1.6 : 1,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF134A33).withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  correspondent,
                  style: const TextStyle(
                    color: ProfileColors.heading,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isUnread)
                const _StatusChip(
                  label: 'Nouveau',
                  background: Color(0xFFEDF7F1),
                  foreground: ProfileColors.green,
                ),
            ],
          ),
          if (message.formattedDate.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              message.formattedDate,
              style: const TextStyle(color: ProfileColors.muted, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            message.content,
            style: const TextStyle(
              color: ProfileColors.text,
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: ProfileColors.cardBorder),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isInbox)
                Text(
                  message.read ? 'Lu' : 'Non lu',
                  style: const TextStyle(
                    color: ProfileColors.muted,
                    fontSize: 13,
                  ),
                )
              else
                Text(
                  message.read ? 'Lu par le développeur' : 'Non lu',
                  style: const TextStyle(
                    color: ProfileColors.muted,
                    fontSize: 13,
                  ),
                ),
              if (isUnread && onMarkAsRead != null)
                OutlinedButton(
                  onPressed: onMarkAsRead,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ProfileColors.green,
                    side: const BorderSide(color: ProfileColors.green),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Marquer comme lu',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
