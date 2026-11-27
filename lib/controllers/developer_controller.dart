
import 'package:cloud_firestore/cloud_firestore.dart';

class DeveloperController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Get all barbershop registrations.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchShops() {
    return _firestore
        .collection('barbershops')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Approve a pending barbershop.
  Future<void> approveShop(String shopId) async {
    await _updateShopStatus(shopId, 'approved');
  }

  // Reject a pending barbershop.
  Future<void> rejectShop(String shopId) async {
    await _updateShopStatus(shopId, 'rejected');
  }

  Future<void> _updateShopStatus(
    String shopId,
    String newStatus,
  ) async {
    final shopRef =
        _firestore.collection('barbershops').doc(shopId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(shopRef);

      if (!snapshot.exists) {
        throw Exception('Barbershop not found.');
      }

      final currentStatus =
          snapshot.data()?['approvalStatus'];

      if (currentStatus != 'pending') {
        throw Exception(
          'Only pending registrations can be reviewed.',
        );
      }

      transaction.update(shopRef, {
        'approvalStatus': newStatus,
      });
    });
  }
}
