import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ShopPhotoController {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> updateShopPhoto({
    required String shopId,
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

    await _firestore.collection('barbershops').doc(shopId).update({
      'imageUrl': url,
    });
  }
}
