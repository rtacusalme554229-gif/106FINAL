import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/barbershop_model.dart';
import '../models/service_model.dart';
import '../models/barber_model.dart';

class LiveShopController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // APPROVED BARBERSHOPS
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
              description: (data['description'] ?? '').toString(),
              startingPrice: 0,
              imageUrl: (data['imageUrl'] ?? '').toString(),
            );
          }).toList();

          shops.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

          return shops;
        });
  }

  // SERVICES WITH PHOTOS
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
              description: (data['description'] ?? '').toString(),
              price: (data['price'] as num).toDouble(),
              durationMinutes: (data['durationMinutes'] as num).toInt(),

              // PHASE 11F.5: READ SERVICE PHOTO
              imageUrl: (data['imageUrl'] ?? '').toString(),
            );
          }).toList();

          services.sort((a, b) => a.price.compareTo(b.price));

          return services;
        });
  }

  // ACTIVE BARBERS WITH PROFILE PHOTOS
  Stream<List<BarberModel>> watchActiveBarbers(String shopId) {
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
              specialization: (data['specialization'] ?? '').toString(),
              imageUrl: (data['imageUrl'] ?? '').toString(),
            );
          }).toList();

          barbers.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

          return barbers;
        });
  }
}
