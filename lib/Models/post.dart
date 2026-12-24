import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Attachment {
  final String url;
  final String name;
  final String type; // 'image' | 'file'

  const Attachment({required this.url, required this.name, required this.type});

  bool get isImage => type == 'image';

  factory Attachment.fromMap(Map<String, dynamic> m) => Attachment(
        url: m['url'] ?? '',
        name: m['name'] ?? 'fichier',
        type: m['type'] ?? 'file',
      );

  Map<String, dynamic> toMap() => {'url': url, 'name': name, 'type': type};
}

class Post {
  static const publicScope = 'public';

  final String id;
  final String authorId;
  final String authorName;
  final String authorPhoto;
  final String text;
  final List<Attachment> attachments;
  final String groupId; // 'public' si hors groupe
  final List<String> likes;
  final int commentCount;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorPhoto = '',
    required this.text,
    this.attachments = const [],
    this.groupId = publicScope,
    this.likes = const [],
    this.commentCount = 0,
    required this.createdAt,
  });

  int get likeCount => likes.length;

  Post copyWith({String? text, List<String>? likes, int? commentCount}) => Post(
        id: id,
        authorId: authorId,
        authorName: authorName,
        authorPhoto: authorPhoto,
        text: text ?? this.text,
        attachments: attachments,
        groupId: groupId,
        likes: likes ?? this.likes,
        commentCount: commentCount ?? this.commentCount,
        createdAt: createdAt,
      );

  factory Post.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Post(
      id: d.id,
      authorId: m['authorId'] ?? '',
      authorName: m['authorName'] ?? '',
      authorPhoto: m['authorPhoto'] ?? '',
      text: m['text'] ?? '',
      attachments: [
        for (final a in (m['attachments'] as List? ?? []))
          Attachment.fromMap(Map<String, dynamic>.from(a as Map))
      ],
      groupId: m['groupId'] ?? publicScope,
      likes: List<String>.from(m['likes'] ?? const []),
      commentCount: (m['commentCount'] ?? 0) as int,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

/// Fichier choisi par l'utilisateur (compatible mobile et web).
class UploadFile {
  final String name;
  final Uint8List bytes;
  const UploadFile(this.name, this.bytes);
}

String timeAgo(DateTime d, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(d);
  if (diff.inMinutes < 1) return 'à l\'instant';
  if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'il y a ${diff.inHours} h';
  return DateFormat('dd/MM/yyyy HH:mm').format(d);
}
