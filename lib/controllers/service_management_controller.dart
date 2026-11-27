
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ServiceManagementController {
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
      get _servicesReference {
    return _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('services');
  }

  // READ
  Stream<QuerySnapshot<Map<String, dynamic>>>
      watchServices() {
    return _servicesReference
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // CREATE
  Future<void> addService({
    required String name,
    required String description,
    required double price,
    required int durationMinutes,
  }) async {
    _validateService(
      name,
      description,
      price,
      durationMinutes,
    );

    await _servicesReference.add({
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'durationMinutes': durationMinutes,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE
  Future<void> updateService({
    required String serviceId,
    required String name,
    required String description,
    required double price,
    required int durationMinutes,
  }) async {
    _validateService(
      name,
      description,
      price,
      durationMinutes,
    );

    await _servicesReference.doc(serviceId).update({
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'durationMinutes': durationMinutes,
    });
  }

  // DELETE
  Future<void> deleteService(String serviceId) async {
    await _servicesReference.doc(serviceId).delete();
  }

  void _validateService(
    String name,
    String description,
    double price,
    int durationMinutes,
  ) {
    if (name.trim().isEmpty ||
        name.trim().length > 100) {
      throw Exception(
        'Service name must contain 1 to 100 characters.',
      );
    }

    if (description.trim().length > 500) {
      throw Exception(
        'Description must not exceed 500 characters.',
      );
    }

    if (!price.isFinite ||
        price <= 0 ||
        price > 100000) {
      throw Exception('Enter a valid service price.');
    }

    if (durationMinutes < 5 ||
        durationMinutes > 480) {
      throw Exception(
        'Duration must be between 5 and 480 minutes.',
      );
    }
  }
}
