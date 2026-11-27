
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  Future<UserCredential> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty || cleanName.length > 100) {
      throw Exception('Please enter a valid full name.');
    }

    if (role != 'customer' && role != 'owner') {
      throw Exception('Invalid account type.');
    }

    final credential =
        await _auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Account creation failed.');
    }

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'fullName': cleanName,
        'email': cleanEmail,
        'role': role,
        'approvalStatus':
            role == 'owner' ? 'pending' : 'not_required',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await user.updateDisplayName(cleanName);
    } catch (error) {
      // Authentication may have succeeded even if Firestore
      // failed. Keep the user signed in so the failure
      // can be diagnosed rather than silently retrying.
      throw Exception(
        'Account created, but profile setup failed: $error',
      );
    }

    return credential;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final document =
        await _firestore.collection('users').doc(user.uid).get();

    return document.data();
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Please use a stronger password.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'network-request-failed':
          return 'Check your internet connection.';
        default:
          return error.message ?? 'Authentication failed.';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}
