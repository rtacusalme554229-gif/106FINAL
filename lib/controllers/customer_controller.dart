
import '../models/barber_model.dart';
import '../models/barbershop_model.dart';
import '../models/service_model.dart';

class CustomerController {
  final List<BarbershopModel> _shops = const [
    BarbershopModel(
      id: '1',
      name: "The Gentleman's Cut",
      location: 'Davao City',
      startingPrice: 150,
      imageUrl: '',
      description:
          'A modern barbershop offering clean cuts, fades, '
          'and professional grooming services.',
      services: [
        ServiceModel(
          id: 's1',
          name: 'Low Taper Fade',
          description: 'A clean and stylish low taper fade.',
          price: 150,
          durationMinutes: 30,
        ),
        ServiceModel(
          id: 's2',
          name: 'Textured Crop',
          description: 'A modern textured haircut.',
          price: 180,
          durationMinutes: 40,
        ),
        ServiceModel(
          id: 's3',
          name: 'Classic Haircut',
          description: 'A neat and timeless haircut.',
          price: 150,
          durationMinutes: 30,
        ),
      ],
      barbers: [
        BarberModel(
          id: 'b1',
          name: 'Barber Mark',
          specialization: 'Fade Specialist',
        ),
        BarberModel(
          id: 'b2',
          name: 'Barber Jay',
          specialization: 'Classic Cuts',
        ),
      ],
    ),
    BarbershopModel(
      id: '2',
      name: 'Urban Fade Barbershop',
      location: 'Buhangin, Davao City',
      startingPrice: 180,
      imageUrl: '',
      description:
          'Fresh fades and modern hairstyles for every customer.',
      services: [
        ServiceModel(
          id: 's4',
          name: 'Skin Fade',
          description: 'A sharp skin fade haircut.',
          price: 180,
          durationMinutes: 40,
        ),
        ServiceModel(
          id: 's5',
          name: 'Buzz Cut',
          description: 'A simple, clean buzz cut.',
          price: 180,
          durationMinutes: 25,
        ),
      ],
      barbers: [
        BarberModel(
          id: 'b3',
          name: 'Barber Carlo',
          specialization: 'Modern Fades',
        ),
      ],
    ),
    BarbershopModel(
      id: '3',
      name: 'Classic Cuts Barbershop',
      location: 'Matina, Davao City',
      startingPrice: 120,
      imageUrl: '',
      description:
          'Affordable and quality haircuts in a comfortable shop.',
      services: [
        ServiceModel(
          id: 's6',
          name: 'Regular Haircut',
          description: 'A standard haircut for everyday style.',
          price: 120,
          durationMinutes: 30,
        ),
        ServiceModel(
          id: 's7',
          name: 'Crew Cut',
          description: 'A short and easy-to-maintain haircut.',
          price: 140,
          durationMinutes: 30,
        ),
      ],
      barbers: [
        BarberModel(
          id: 'b4',
          name: 'Barber Mike',
          specialization: 'Traditional Haircuts',
        ),
      ],
    ),
  ];

  List<BarbershopModel> searchShops(String query) {
    final keyword = query.trim().toLowerCase();

    if (keyword.isEmpty) {
      return List.unmodifiable(_shops);
    }

    return _shops.where((shop) {
      return shop.name.toLowerCase().contains(keyword) ||
          shop.location.toLowerCase().contains(keyword);
    }).toList();
  }
}
