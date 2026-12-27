import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/app_user.dart';

class SatsAuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _googleInitialized = false;

  AppUser? _currentUser;
  bool _isLoading = false;
  bool _hasAuthError = false;
  bool _forceRoleSelection = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get hasAuthError => _hasAuthError;
  bool get forceRoleSelection => _forceRoleSelection;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _auth.currentUser != null;

  SatsAuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  void clearError() {
    _errorMessage = null;
    _hasAuthError = false;
    notifyListeners();
  }

  void openRoleSelection() {
    _forceRoleSelection = true;
    notifyListeners();
  }

  void closeRoleSelection() {
    _forceRoleSelection = false;
    notifyListeners();
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser = null;
      _forceRoleSelection = false;
      notifyListeners();
      return;
    }

    try {
      final docRef = _db.collection('users').doc(firebaseUser.uid);
      final snap = await docRef.get();

      if (!snap.exists) {
        final newUser = AppUser(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          displayName: firebaseUser.displayName ??
              (firebaseUser.email?.split('@').first ?? 'SATS Member'),
          role: null,
        );
        await docRef.set({
          ...newUser.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        _currentUser = newUser;
      } else {
        _currentUser = AppUser.fromFirestore(snap);
      }
    } catch (e) {
      _errorMessage = 'Failed to load profile: $e';
      _hasAuthError = true;
    }
    notifyListeners();
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _forceRoleSelection = false;
      if (cred.user != null) {
        await _onAuthStateChanged(cred.user);
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _hasAuthError = true;
      _errorMessage = e.message ?? 'Invalid email or password.';
      return false;
    } catch (e) {
      _hasAuthError = true;
      _errorMessage = 'Sign-in error: $e';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        await user.updateDisplayName(fullName.trim());
        final profile = AppUser(
          uid: user.uid,
          email: email.trim(),
          displayName: fullName.trim(),
          role: null,
        );
        await _db.collection('users').doc(user.uid).set({
          ...profile.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        _currentUser = profile;
        _forceRoleSelection = true;
        notifyListeners();
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _hasAuthError = true;
      _errorMessage = e.message ?? 'Could not create account.';
      return false;
    } catch (e) {
      _hasAuthError = true;
      _errorMessage = 'Registration error: $e';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> signInWithGoogle() async {
    _setBusy(true);
    try {
      final googleSignIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await googleSignIn.initialize();
        _googleInitialized = true;
      }

      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      _forceRoleSelection = false;
      if (userCredential.user != null) {
        await _onAuthStateChanged(userCredential.user);
      }
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        _hasAuthError = true;
        _errorMessage = e.description ?? 'Google Sign-In failed.';
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _hasAuthError = true;
      _errorMessage = e.message ?? 'Google Sign-In failed.';
      return false;
    } catch (e) {
      _hasAuthError = true;
      _errorMessage = 'Google Sign-In error: $e';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    if (email.trim().isEmpty || !email.contains('@')) {
      _hasAuthError = true;
      _errorMessage = 'Enter your email first to reset password.';
      notifyListeners();
      return;
    }
    _setBusy(true);
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      _hasAuthError = false;
      _errorMessage = 'Password reset link sent to ${email.trim()}.';
    } on FirebaseAuthException catch (e) {
      _hasAuthError = true;
      _errorMessage = e.message ?? 'Could not send reset email.';
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> confirmRole(SatsRole role) async {
    final uid = _auth.currentUser?.uid ?? _currentUser?.uid;
    if (uid == null) return false;

    _setBusy(true);
    try {
      await _db.collection('users').doc(uid).set(
        {
          'role': role.id,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      if (_currentUser != null) {
        _currentUser = AppUser(
          uid: _currentUser!.uid,
          email: _currentUser!.email,
          displayName: _currentUser!.displayName,
          role: role,
        );
      }
      _forceRoleSelection = false;
      notifyListeners();
      return true;
    } catch (e) {
      _hasAuthError = true;
      _errorMessage = 'Failed to save role: $e';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    _setBusy(true);
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
      await _auth.signOut();
      _currentUser = null;
      _forceRoleSelection = false;
      notifyListeners();
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _isLoading = value;
    if (value) {
      _errorMessage = null;
      _hasAuthError = false;
    }
    notifyListeners();
  }
}