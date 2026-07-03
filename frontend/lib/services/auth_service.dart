import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? user;
  bool isLoading = false;
  String? errorMessage;

  bool get isLoggedIn => user != null;

  AuthService() {
    _auth.authStateChanges().listen((currentUser) {
      user = currentUser;
      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      errorMessage = null;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? 'Terjadi kesalahan saat login';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      errorMessage = null;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? 'Terjadi kesalahan saat registrasi';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}
