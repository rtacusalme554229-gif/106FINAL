
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BarberManagementController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get shopId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>>
      get _barbersReference {
    return _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('barbers');
  }

  // READ: Listen to the shop's barbers.
  Stream<QuerySnapshot<Map<String, dynamic>>>
      watchBarbers() {
    return _barbersReference
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // CREATE: Add a new barber.
  Future<void> addBarber({
    required String name,
    required String specialization,
  }) async {
    _validateBarber(name, specialization);

    await _barbersReference.add({
      'name': name.trim(),
      'specialization': specialization.trim(),
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE: Edit barber information.
  Future<void> updateBarber({
    required String barberId,
    required String name,
    required String specialization,
  }) async {
    _validateBarber(name, specialization);

    await _barbersReference.doc(barberId).update({
      'name': name.trim(),
      'specialization': specialization.trim(),
    });
  }

  // UPDATE: Activate or deactivate barber.
  Future<void> setBarberActive({
    required String barberId,
    required bool isActive,
  }) async {
    await _barbersReference.doc(barberId).update({
      'isActive': isActive,
    });
  }

  // DELETE: Remove a barber.
  Future<void> deleteBarber(String barberId) async {
    await _barbersReference.doc(barberId).delete();
  }

  void _validateBarber(
    String name,
    String specialization,
  ) {
    if (name.trim().isEmpty ||
        name.trim().length > 100) {
      throw Exception(
        'Barber name must contain 1 to 100 characters.',
      );
    }

    if (specialization.trim().length > 150) {
      throw Exception(
        'Specialization must not exceed 150 characters.',
      );
    }
  }
}
