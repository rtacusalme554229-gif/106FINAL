
class BarberModel {
  final String id;
  final String name;
  final String specialization;
  final String imageUrl;

  const BarberModel({
    required this.id,
    required this.name,
    required this.specialization,
    this.imageUrl = '',
  });
}
