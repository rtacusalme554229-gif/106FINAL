import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ServicePhotoController {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _services(String shopId) {
    return _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('services');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchServices(String shopId) {
    return _services(shopId).orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateServicePhoto({
    required String shopId,
    required String serviceId,
    required String imageUrl,
  }) async {
    if (_auth.currentUser == null) {
      throw Exception('Please log in first.');
    }

    final url = imageUrl.trim();

    final validUrl = RegExp(
      r'^https://res\.cloudinary\.com/ragk2jmx/image/upload/[A-Za-z0-9_./-]+$',
    );

    if (url.length > 2048 || (url.isNotEmpty && !validUrl.hasMatch(url))) {
      throw Exception('Invalid service photo URL.');
    }

    await _services(shopId).doc(serviceId).update({'imageUrl': url});
  }
}
