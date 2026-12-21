import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
  });

  factory Message.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Message(
      id: d.id,
      senderId: m['senderId'] ?? '',
      senderName: m['senderName'] ?? '',
      text: m['text'] ?? '',
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

/// Conversation privée 1-to-1.
class Chat {
  final String id;
  final List<String> participants;
  final Map<String, String> names;
  final Map<String, String> photos;
  final String lastMessage;
  final DateTime updatedAt;

  const Chat({
    required this.id,
    required this.participants,
    required this.names,
    required this.photos,
    required this.lastMessage,
    required this.updatedAt,
  });

  String otherId(String me) => participants.firstWhere((p) => p != me, orElse: () => me);
  String otherName(String me) => names[otherId(me)] ?? 'Collègue';
  String otherPhoto(String me) => photos[otherId(me)] ?? '';

  factory Chat.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Chat(
      id: d.id,
      participants: List<String>.from(m['participants'] ?? const []),
      names: Map<String, String>.from(m['names'] ?? const {}),
      photos: Map<String, String>.from(m['photos'] ?? const {}),
      lastMessage: m['lastMessage'] ?? '',
      updatedAt: (m['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class AppNotification {
  final String id;
  final String type; // like | comment | message
  final String text;
  final String refId; // id du post concerné (si applicable)
  final bool read;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.text,
    this.refId = '',
    this.read = false,
    required this.createdAt,
  });

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return AppNotification(
      id: d.id,
      type: m['type'] ?? '',
      text: m['text'] ?? '',
      refId: m['refId'] ?? '',
      read: m['read'] ?? false,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
