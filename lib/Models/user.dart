import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String role; // 'employee' | 'admin'
  final String photoUrl;
  final String jobTitle;
  final String bio;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'employee',
    this.photoUrl = '',
    this.jobTitle = '',
    this.bio = '',
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return AppUser(
      id: d.id,
      name: m['name'] ?? '',
      email: m['email'] ?? '',
      role: m['role'] ?? 'employee',
      photoUrl: m['photoUrl'] ?? '',
      jobTitle: m['jobTitle'] ?? '',
      bio: m['bio'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role,
        'photoUrl': photoUrl,
        'jobTitle': jobTitle,
        'bio': bio,
      };
}
