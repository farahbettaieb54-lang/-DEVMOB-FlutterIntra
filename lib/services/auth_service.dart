import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/post.dart';
import '../models/user.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');
  final _storage = FirebaseStorage.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();

  Stream<AppUser?> profileStream(String uid) =>
      _users.doc(uid).snapshots().map((d) => d.exists ? AppUser.fromDoc(d) : null);

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  /// Tout nouveau compte est « employee ». Seul un administrateur peut promouvoir.
  Future<void> signUp({
    required String name,
    String jobTitle = '',
    required String email,
    required String password,
    bool requestAdmin = false,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    final user = AppUser(
      id: cred.user!.uid,
      name: name.trim(),
      email: email.trim(),
      jobTitle: jobTitle.trim(),
      adminRequested: requestAdmin,
    );
    await _users.doc(user.id).set({...user.toMap(), 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> signOut() => _auth.signOut();

  // ---------- Annuaire & profils ----------
  Stream<List<AppUser>> allUsers() =>
      _users.orderBy('name').snapshots().map((s) => s.docs.map(AppUser.fromDoc).toList());

  Future<void> updateProfile(String uid,
      {required String name, required String jobTitle, required String bio, UploadFile? photo}) async {
    final data = <String, dynamic>{'name': name.trim(), 'jobTitle': jobTitle.trim(), 'bio': bio.trim()};
    if (photo != null) {
      final ref = _storage.ref('avatars/$uid.jpg');
      await ref.putData(photo.bytes);
      data['photoUrl'] = await ref.getDownloadURL();
    }
    await _users.doc(uid).update(data);
  }

  Future<int> groupCount(String uid) async {
    final agg = await FirebaseFirestore.instance
        .collection('groups')
        .where('members', arrayContains: uid)
        .count()
        .get();
    return agg.count ?? 0;
  }

  Future<void> setRole(String uid, String role) =>
      _users.doc(uid).update({'role': role, 'adminRequested': false});

  Future<int> postCount(String uid) async {
    final agg = await FirebaseFirestore.instance
        .collection('posts')
        .where('authorId', isEqualTo: uid)
        .count()
        .get();
    return agg.count ?? 0;
  }

  static String message(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Adresse e-mail invalide.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'E-mail ou mot de passe incorrect.';
        case 'email-already-in-use':
          return 'Un compte existe déjà avec cet e-mail.';
        case 'weak-password':
          return 'Mot de passe trop court (6 caractères minimum).';
        case 'network-request-failed':
          return 'Pas de connexion réseau.';
      }
      return e.message ?? 'Erreur d\'authentification.';
    }
    return 'Une erreur est survenue : $e';
  }
}
