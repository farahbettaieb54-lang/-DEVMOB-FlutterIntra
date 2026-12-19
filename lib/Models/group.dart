import 'package:cloud_firestore/cloud_firestore.dart';

class Group {
  final String id;
  final String name;
  final String description;
  final bool isPrivate;
  final String ownerId;
  final List<String> members;

  const Group({
    required this.id,
    required this.name,
    this.description = '',
    this.isPrivate = false,
    required this.ownerId,
    this.members = const [],
  });

  bool hasMember(String uid) => members.contains(uid);

  factory Group.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Group(
      id: d.id,
      name: m['name'] ?? '',
      description: m['description'] ?? '',
      isPrivate: m['isPrivate'] ?? false,
      ownerId: m['ownerId'] ?? '',
      members: List<String>.from(m['members'] ?? const []),
    );
  }
}
