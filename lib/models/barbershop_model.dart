
import 'barber_model.dart';
import 'service_model.dart';

class BarbershopModel {
  final String id;
  final String name;
  final String location;
  final String description;
  final double startingPrice;
  final String imageUrl;
  final List<ServiceModel> services;
  final List<BarberModel> barbers;

  const BarbershopModel({
    required this.id,
    required this.name,
    required this.location,
    required this.startingPrice,
    required this.imageUrl,
    this.description = '',
    this.services = const [],
    this.barbers = const [],
  });
}
