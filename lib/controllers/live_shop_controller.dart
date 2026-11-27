
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/barbershop_model.dart';
import '../models/service_model.dart';
import '../models/barber_model.dart';

class LiveShopController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Get approved barbershops.
  Stream<List<BarbershopModel>> watchApprovedShops() {
    return _firestore
        .collection('barbershops')
        .where('approvalStatus', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) {
      final shops = snapshot.docs.map((doc) {
        final data = doc.data();

        return BarbershopModel(
          id: doc.id,
          name: (data['shopName'] ?? '').toString(),
          location: (data['location'] ?? '').toString(),
          description:
              (data['description'] ?? '').toString(),
          startingPrice: 0,
          imageUrl: '',
        );
      }).toList();

      shops.sort(
        (a, b) =>
            a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      return shops;
    });
  }

  // Get services created by the owner.
  Stream<List<ServiceModel>> watchServices(String shopId) {
    return _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('services')
        .snapshots()
        .map((snapshot) {
      final services = snapshot.docs.map((doc) {
        final data = doc.data();

        return ServiceModel(
          id: doc.id,
          name: (data['name'] ?? '').toString(),
          description:
              (data['description'] ?? '').toString(),
          price: (data['price'] as num).toDouble(),
          durationMinutes:
              (data['durationMinutes'] as num).toInt(),
          imageUrl: '',
        );
      }).toList();

      services.sort(
        (a, b) =>
            a.price.compareTo(b.price),
      );

      return services;
    });
  }

  // Get active barbers only.
  Stream<List<BarberModel>> watchActiveBarbers(
    String shopId,
  ) {
    return _firestore
        .collection('barbershops')
        .doc(shopId)
        .collection('barbers')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final barbers = snapshot.docs.map((doc) {
        final data = doc.data();

        return BarberModel(
          id: doc.id,
          name: (data['name'] ?? '').toString(),
          specialization:
              (data['specialization'] ?? '').toString(),
          imageUrl: '',
        );
      }).toList();

      barbers.sort(
        (a, b) =>
            a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      return barbers;
    });
  }
}
