/// Message échangé entre une organisation et un développeur (US-35).
/// Réponse JSON de /api/organisation/messages et /api/developpeur/messages.
class Message {
  const Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.recipientId,
    required this.recipientName,
    required this.content,
    required this.sentAt,
    required this.read,
  });

  final int id;
  final int senderId;
  final String senderName;
  final int recipientId;
  final String recipientName;
  final String content;
  final DateTime? sentAt;
  final bool read;

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: _readInt(json['id']) ?? 0,
      senderId: _readInt(json['senderId']) ?? 0,
      senderName: _readString(json['senderName']),
      recipientId: _readInt(json['recipientId']) ?? 0,
      recipientName: _readString(json['recipientName']),
      content: _readString(json['content']),
      sentAt: DateTime.tryParse(_readString(json['sentAt'])),
      read: json['read'] == true,
    );
  }

  Message copyWith({bool? read}) {
    return Message(
      id: id,
      senderId: senderId,
      senderName: senderName,
      recipientId: recipientId,
      recipientName: recipientName,
      content: content,
      sentAt: sentAt,
      read: read ?? this.read,
    );
  }

  /// "19/12/2026 14:05" (vide si la date est illisible).
  String get formattedDate {
    final date = sentAt;
    if (date == null) return '';
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  static String _readString(Object? value) => value is String ? value : '';

  static int? _readInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }
}
