
import 'package:flutter/material.dart';

import '../../controllers/live_shop_controller.dart';
import '../../models/barbershop_model.dart';
import '../../models/service_model.dart';
import '../../models/barber_model.dart';
import '../../utils/app_colors.dart';
import 'booking_screen.dart';

class BarbershopDetailsScreen extends StatefulWidget {
  final BarbershopModel shop;

  const BarbershopDetailsScreen({
    super.key,
    required this.shop,
  });

  @override
  State<BarbershopDetailsScreen> createState() =>
      _BarbershopDetailsScreenState();
}

class _BarbershopDetailsScreenState
    extends State<BarbershopDetailsScreen> {
  final LiveShopController _controller = LiveShopController();

  late final Stream<List<ServiceModel>> _servicesStream;
  late final Stream<List<BarberModel>> _barbersStream;

  @override
  void initState() {
    super.initState();

    _servicesStream =
        _controller.watchServices(widget.shop.id);

    _barbersStream =
        _controller.watchActiveBarbers(widget.shop.id);
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _serviceCard(ServiceModel service) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.lightGreen,
          child: Icon(
            Icons.content_cut,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          service.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${service.description}\n'
          '${service.durationMinutes} minutes',
        ),
        isThreeLine: true,
        trailing: Text(
          '₱${service.price.toStringAsFixed(0)}',
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _barberCard(BarberModel barber) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.lightGreen,
        ),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.lightGreen,
            child: Icon(
              Icons.person,
              color: AppColors.primary,
              size: 35,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            barber.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            barber.specialization,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _openBooking() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingScreen(shop: widget.shop),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Barbershop Details'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  height: 170,
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.storefront,
                    size: 90,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.shop.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(widget.shop.location),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.shop.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                _sectionTitle('Our Services'),
                const SizedBox(height: 14),
                StreamBuilder<List<ServiceModel>>(
                  stream: _servicesStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        'Unable to load services: ${snapshot.error}',
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (snapshot.data!.isEmpty) {
                      return const Text(
                        'No services available yet.',
                      );
                    }

                    return Column(
                      children: snapshot.data!
                          .map(_serviceCard)
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 28),
                _sectionTitle('Meet Our Barbers'),
                const SizedBox(height: 15),
                StreamBuilder<List<BarberModel>>(
                  stream: _barbersStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        'Unable to load barbers: ${snapshot.error}',
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final barbers = snapshot.data!;

                    if (barbers.isEmpty) {
                      return const Text(
                        'No active barbers available yet.',
                      );
                    }

                    return SizedBox(
                      height: 175,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: barbers.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          return _barberCard(barbers[index]);
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: ElevatedButton.icon(
                onPressed: _openBooking,
                icon: const Icon(Icons.calendar_month),
                label: const Text('Book Appointment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(17),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
