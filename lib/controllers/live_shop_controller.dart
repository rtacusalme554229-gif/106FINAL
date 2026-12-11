import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/barbershop_model.dart';
import '../models/service_model.dart';
import '../models/barber_model.dart';
import '../utils/barber_specializations.dart';

class ShopFilterResult {
  final BarbershopModel shop;
  final List<ServiceModel> services;
  final List<BarberModel> barbers;

  const ShopFilterResult({
    required this.shop,
    required this.services,
    required this.barbers,
  });

  bool get hasMatch => services.isNotEmpty || barbers.isNotEmpty;
}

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

  // SERVICES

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
              imageUrl: (data['imageUrl'] ?? '').toString(),
            );
          }).toList();

          services.sort((a, b) => a.price.compareTo(b.price));

          return services;
        });
  }

  // ACTIVE BARBERS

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

  // SEARCH BY SHOP NAME OR LOCATION

  List<BarbershopModel> searchShops(List<BarbershopModel> shops, String query) {
    final keyword = query.trim().toLowerCase();

    return shops.where((shop) {
      return shop.name.toLowerCase().contains(keyword) ||
          shop.location.toLowerCase().contains(keyword);
    }).toList();
  }

  // MATCH BARBER SPECIALIZATIONS

  List<BarberModel> filterBarbers(
    List<BarberModel> barbers,
    String specialization,
  ) {
    return barbers.where((barber) {
      return BarberSpecializations.matches(
        barber.specialization,
        specialization,
      );
    }).toList();
  }

  // MATCH SERVICE NAMES

  List<ServiceModel> filterServices(
    List<ServiceModel> services,
    String specialization,
  ) {
    return services.where((service) {
      return BarberSpecializations.matches(service.name, specialization);
    }).toList();
  }

  // LIVE SERVICE AND SPECIALIZATION FILTER

  Stream<List<ShopFilterResult>> watchFilteredShops(
    List<BarbershopModel> shops,
    String specialization,
  ) {
    final servicesByShop = <String, List<ServiceModel>>{};

    final barbersByShop = <String, List<BarberModel>>{};

    final subscriptions = <StreamSubscription<dynamic>>[];

    late StreamController<List<ShopFilterResult>> controller;

    void emitResults() {
      if (controller.isClosed || !controller.hasListener) {
        return;
      }

      final allLoaded = shops.every((shop) {
        return servicesByShop.containsKey(shop.id) &&
            barbersByShop.containsKey(shop.id);
      });

      if (!allLoaded) return;

      final results = <ShopFilterResult>[];

      for (final shop in shops) {
        final services = filterServices(
          servicesByShop[shop.id] ?? [],
          specialization,
        );

        final barbers = filterBarbers(
          barbersByShop[shop.id] ?? [],
          specialization,
        );

        final result = ShopFilterResult(
          shop: shop,
          services: services,
          barbers: barbers,
        );

        if (result.hasMatch) {
          results.add(result);
        }
      }

      controller.add(results);
    }

    void handleError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed && controller.hasListener) {
        controller.addError(error, stackTrace);
      }
    }

    controller = StreamController<List<ShopFilterResult>>(
      onListen: () {
        if (shops.isEmpty) {
          controller.add([]);
          return;
        }

        for (final shop in shops) {
          subscriptions.add(
            watchServices(shop.id).listen((services) {
              servicesByShop[shop.id] = services;
              emitResults();
            }, onError: handleError),
          );

          subscriptions.add(
            watchActiveBarbers(shop.id).listen((barbers) {
              barbersByShop[shop.id] = barbers;
              emitResults();
            }, onError: handleError),
          );
        }
      },
      onCancel: () async {
        await Future.wait(
          subscriptions.map((subscription) => subscription.cancel()),
        );
      },
    );

    return controller.stream;
  }
}
