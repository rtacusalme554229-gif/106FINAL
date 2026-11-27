
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ShopRegistrationController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentOwnerId => _auth.currentUser?.uid;

  // Listen to the current owner's registered shop.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMyShops() {
    final user = _auth.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('barbershops')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots();
  }

  Future<void> registerShop({
    required String shopName,
    required String location,
    required String description,
    required String contactNumber,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final name = shopName.trim();
    final address = location.trim();
    final details = description.trim();
    final phone = contactNumber.trim();

    if (name.length < 3 || name.length > 100) {
      throw Exception(
        'Shop name must contain 3 to 100 characters.',
      );
    }

    if (address.length < 5 || address.length > 200) {
      throw Exception(
        'Please enter a valid shop address.',
      );
    }

    if (details.isEmpty || details.length > 1000) {
      throw Exception(
        'Description must contain 1 to 1000 characters.',
      );
    }

    if (!RegExp(r'^[0-9+() -]{7,20}$').hasMatch(phone)) {
      throw Exception(
        'Please enter a valid contact number.',
      );
    }

    // Check the account role.
    final userDocument =
        await _firestore.collection('users').doc(user.uid).get();

    if (!userDocument.exists ||
        userDocument.data()?['role'] != 'owner') {
      throw Exception(
        'Only registered shop owners can create a barbershop.',
      );
    }

    // Prevent duplicate shop registrations by this owner.
    final existingShops = await _firestore
        .collection('barbershops')
        .where('ownerId', isEqualTo: user.uid)
        .limit(1)
        .get();

    if (existingShops.docs.isNotEmpty) {
      throw Exception(
        'You already have a registered barbershop.',
      );
    }

    await _firestore
        .collection('barbershops')
        .doc(user.uid)
        .set({
      'ownerId': user.uid,
      'shopName': name,
      'location': address,
      'description': details,
      'contactNumber': phone,
      'approvalStatus': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
