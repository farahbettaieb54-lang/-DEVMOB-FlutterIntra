import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _profileSub;

  String? uid;
  AppUser? profile;
  bool initializing = true;

  AuthProvider(this._service) {
    _authSub = _service.authChanges.listen(_onAuth);
  }

  bool get isLoggedIn => uid != null;

  void _onAuth(User? u) {
    uid = u?.uid;
    _profileSub?.cancel();
    profile = null;
    if (u == null) {
      initializing = false;
      notifyListeners();
      return;
    }
    _profileSub = _service.profileStream(u.uid).listen((p) {
      profile = p;
      initializing = false;
      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) => _service.signIn(email, password);

  Future<void> signUp(
          {required String name,
          String jobTitle = '',
          required String email,
          required String password,
          bool requestAdmin = false}) =>
      _service.signUp(
          name: name, jobTitle: jobTitle, email: email, password: password, requestAdmin: requestAdmin);

  Future<void> signOut() => _service.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}

/// Préférences d'affichage persistées avec Hive (module « Hive » du cours).
class ThemeProvider extends ChangeNotifier {
  static const boxName = 'settings';
  final Box _box = Hive.box(boxName);

  ThemeMode get mode => (_box.get('dark', defaultValue: false) as bool) ? ThemeMode.dark : ThemeMode.light;
  bool get isDark => mode == ThemeMode.dark;

  Future<void> toggle(bool dark) async {
    await _box.put('dark', dark);
    notifyListeners();
  }
}
