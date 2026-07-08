import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart' as gsi;

class FirebaseAuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  // ── Auth state ─────────────────────────────────────────────────────────────

  Stream<fb.User?> get authStateChanges => _auth.authStateChanges();

  fb.User? get currentUser => _auth.currentUser;

  String? get currentUid => _auth.currentUser?.uid;

  // ── Email / Password ───────────────────────────────────────────────────────

  /// Creates a new user with [email] and [password].
  Future<fb.UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Signs in an existing user with [email] and [password].
  Future<fb.UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Sends a password-reset email to [email].
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ── Google Sign-In ─────────────────────────────────────────────────────────

  /// Signs in with Google. Returns the [UserCredential] on success.
  Future<fb.UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      // On Web, use Firebase's native popup provider to avoid google_sign_in_web's
      // renderButton restriction.
      final provider = fb.GoogleAuthProvider();
      return _auth.signInWithPopup(provider);
    } else {
      // On mobile, use the google_sign_in package.
      await gsi.GoogleSignIn.instance.initialize();
      
      final googleUser = await gsi.GoogleSignIn.instance.authenticate();
      if (googleUser == null) {
        throw fb.FirebaseAuthException(
          code: 'sign-in-cancelled',
          message: 'Google sign-in was cancelled.',
        );
      }
      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      return _auth.signInWithCredential(credential);
    }
  }

  // ── Sign out ───────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    if (!kIsWeb) {
      await gsi.GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }

  // ── Token ──────────────────────────────────────────────────────────────────

  /// Returns a fresh Firebase ID token (auto-refreshes if needed).
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return currentUser?.getIdToken(forceRefresh);
  }
}
