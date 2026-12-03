import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BarberPhotoController {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _barbers(String shopId) {
    return _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('barbers');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchBarbers(String shopId) {
    return _barbers(shopId).orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateBarberPhoto({
    required String shopId,
    required String barberId,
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
      throw Exception('Invalid photo URL.');
    }

    await _barbers(shopId).doc(barberId).update({'imageUrl': url});
  }
}
