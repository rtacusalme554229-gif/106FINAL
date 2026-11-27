
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // Listen for changes to the logged-in customer's profile.
  Stream<DocumentSnapshot<Map<String, dynamic>>>
      getCustomerProfile() {
    final user = _auth.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots();
  }

  // Save the customer's updated name to Firestore.
  Future<void> updateProfile({
    required String fullName,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You are not logged in.');
    }

    final cleanName = fullName.trim();

    if (cleanName.isEmpty) {
      throw Exception('Please enter your full name.');
    }

    if (cleanName.length > 100) {
      throw Exception('Name must be 100 characters or less.');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'fullName': cleanName,
    });

    // Also update the Firebase Authentication display name.
    // Firestore remains the main source for our profile UI.
    try {
      await user.updateDisplayName(cleanName);
    } catch (_) {
      // Firestore was successfully updated.
      // The profile screen reads the saved Firestore value.
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
