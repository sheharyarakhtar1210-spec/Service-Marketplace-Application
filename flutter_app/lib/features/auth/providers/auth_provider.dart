import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/user_model.dart';
import 'package:service_marketplace/core/services/firebase_auth_service.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';
import 'package:service_marketplace/core/utils/storage_helper.dart';

// ── Collection name constant ──────────────────────────────────────────────────
const _kUsers = 'users';

// ── Provider ──────────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// ── Notifier ──────────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestore = FirestoreService();

  AuthNotifier() : super(const AuthState.initial()) {
    _listenToAuthChanges();
  }

  // ── Internal ───────────────────────────────────────────────────────────────

  void _listenToAuthChanges() {
    _authService.authStateChanges.listen((fbUser) async {
      if (fbUser == null) {
        state = const AuthState.initial();
        return;
      }
      // Fetch the Firestore user profile.
      final profile = await _firestore.getDoc(_kUsers, fbUser.uid);
      if (profile != null) {
        final user = User.fromFirestore(profile);
        await StorageHelper.saveUserId(user.id);
        await StorageHelper.saveUserRole(user.role);
        state = AuthState.authenticated(user: user);
      } else {
        // Firebase account exists but no Firestore profile yet
        // (first-time signup completes profile creation separately).
        state = const AuthState.initial();
      }
    });
  }

  // ── Email / Password ──────────────────────────────────────────────────────

  /// Sign in with email and password.
  Future<void> signInWithEmail(String email, String password) async {
    state = const AuthState.loading();
    try {
      await _authService.signInWithEmail(email: email, password: password);
      // _listenToAuthChanges will fire and update state to AuthAuthenticated.
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState.error(_mapFirebaseError(e));
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  /// Create a new account with email, password, and profile info.
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    String role = 'client',
  }) async {
    state = const AuthState.loading();
    try {
      final cred = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );
      final fbUser = cred.user;
      if (fbUser == null) {
        state = const AuthState.error('Account creation failed.');
        return;
      }
      // Create Firestore profile.
      final now = DateTime.now().toIso8601String();
      final userData = {
        'id': fbUser.uid,
        'email': email,
        'name': name,
        'role': role,
        'isVerified': true,
        'createdAt': now,
        'updatedAt': now,
      };
      await _firestore.setDoc(_kUsers, fbUser.uid, userData);

      final user = User.fromFirestore(userData);
      await StorageHelper.saveUserId(user.id);
      await StorageHelper.saveUserRole(user.role);
      state = AuthState.authenticated(user: user);
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState.error(_mapFirebaseError(e));
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────

  /// Sign in (or sign up) with Google.
  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();
    try {
      final cred = await _authService.signInWithGoogle();
      final fbUser = cred.user;
      if (fbUser == null) {
        state = const AuthState.error('Google sign-in failed.');
        return;
      }
      // Check if Firestore profile exists; create one if first time.
      final existing = await _firestore.getDoc(_kUsers, fbUser.uid);
      if (existing == null) {
        final now = DateTime.now().toIso8601String();
        final userData = {
          'id': fbUser.uid,
          'email': fbUser.email ?? '',
          'name': fbUser.displayName ?? '',
          'role': 'client', // Default role for Google sign-in
          'isVerified': true,
          'createdAt': now,
          'updatedAt': now,
        };
        await _firestore.setDoc(_kUsers, fbUser.uid, userData);
      }
      // _listenToAuthChanges will fire and update state.
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState.error(_mapFirebaseError(e));
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  // ── Password Reset ────────────────────────────────────────────────────────

  Future<void> sendPasswordResetEmail(String email) async {
    state = const AuthState.loading();
    try {
      await _authService.sendPasswordResetEmail(email);
      state = const AuthState.initial();
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState.error(_mapFirebaseError(e));
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _authService.signOut();
    await StorageHelper.clearToken();
    state = const AuthState.initial();
  }

  void clearError() {
    if (state is AuthError) state = const AuthState.initial();
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  String _mapFirebaseError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      case 'sign-in-cancelled':
        return 'Sign-in was cancelled.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}

// ── States ────────────────────────────────────────────────────────────────────

class AuthState {
  const AuthState._();

  const factory AuthState.initial() = AuthInitial;
  const factory AuthState.loading() = AuthLoading;
  const factory AuthState.authenticated({required User user}) =
      AuthAuthenticated;
  const factory AuthState.error(String message) = AuthError;
}

class AuthInitial extends AuthState {
  const AuthInitial() : super._();
}

class AuthLoading extends AuthState {
  const AuthLoading() : super._();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user}) : super._();
  final User user;
}

class AuthError extends AuthState {
  const AuthError(this.message) : super._();
  final String message;
}
