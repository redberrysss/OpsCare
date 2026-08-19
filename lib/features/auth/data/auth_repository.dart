import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opscare/core/services/firebase_bootstrap.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);

class AuthRepository {
  FirebaseAuth? get _auth =>
      FirebaseBootstrap.isConfigured ? FirebaseAuth.instance : null;

  Stream<User?> authStateChanges() =>
      _auth?.authStateChanges() ?? Stream<User?>.value(null);

  Future<void> signIn(String email, String password) async {
    final auth = _auth;
    if (auth == null) throw const FirebaseUnavailableException();
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    final auth = _auth;
    if (auth == null) throw const FirebaseUnavailableException();
    final result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user?.sendEmailVerification();
  }

  Future<void> resetPassword(String email) async {
    final auth = _auth;
    if (auth == null) throw const FirebaseUnavailableException();
    await auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async => _auth?.signOut();
}

class FirebaseUnavailableException implements Exception {
  const FirebaseUnavailableException();
  @override
  String toString() => 'Firebase is not configured for this build.';
}
