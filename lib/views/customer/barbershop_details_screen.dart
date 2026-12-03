import 'package:flutter/material.dart';

import '../../controllers/live_shop_controller.dart';
import '../../models/barbershop_model.dart';
import '../../models/service_model.dart';
import '../../models/barber_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/shop_image.dart';
import '../../widgets/barber_avatar.dart';
import '../../widgets/service_image.dart';

import 'booking_screen.dart';

class BarbershopDetailsScreen extends StatefulWidget {
  final BarbershopModel shop;

  const BarbershopDetailsScreen({super.key, required this.shop});

  @override
  State<BarbershopDetailsScreen> createState() =>
      _BarbershopDetailsScreenState();
}

class _BarbershopDetailsScreenState extends State<BarbershopDetailsScreen> {
  final _controller = LiveShopController();

  late final Stream<List<ServiceModel>> _servicesStream;
  late final Stream<List<BarberModel>> _barbersStream;

  @override
  void initState() {
    super.initState();

    _servicesStream = _controller.watchServices(widget.shop.id);
    _barbersStream = _controller.watchActiveBarbers(widget.shop.id);
  }

  // OPEN BOOKING

  void _openBooking() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookingScreen(shop: widget.shop)),
    );
  }

  // SECTION HEADING

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  // SHOP HEADER

  Widget _shopHeader(bool wide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: ShopImage(
            imageUrl: widget.shop.imageUrl,
            height: wide ? 260 : 200,
            iconSize: 90,
          ),
        ),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_outlined, color: AppColors.primary, size: 17),
              SizedBox(width: 7),
              Flexible(
                child: Text(
                  'Approved Barbershop',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        Text(
          widget.shop.name,
          style: TextStyle(
            fontSize: wide ? 34 : 28,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
            height: 1.2,
            letterSpacing: -0.6,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                widget.shop.location,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        const Text(
          'About the Barbershop',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          widget.shop.description.trim().isEmpty
              ? 'No description provided.'
              : widget.shop.description,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // SERVICE CARD WITH PHOTO

  Widget _serviceCard(ServiceModel service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PHASE 11F.5: SERVICE PHOTO
            ServiceImage(imageUrl: service.imageUrl, size: 76),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),

                  if (service.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      service.description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${service.durationMinutes} min',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '₱${service.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BARBER CARD WITH PROFILE PHOTO

  Widget _barberCard(BarberModel barber) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            BarberAvatar(radius: 30, imageUrl: barber.imageUrl),

            const SizedBox(height: 12),

            Text(
              barber.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              barber.specialization.trim().isEmpty
                  ? 'Barber'
                  : barber.specialization,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Active Barber',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EMPTY STATE

  Widget _emptySection({required IconData icon, required String message}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, size: 38, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingSection() {
    return const Padding(
      padding: EdgeInsets.all(25),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  // SERVICES SECTION

  Widget _buildServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Our Services', 'Explore available grooming services.'),

        const SizedBox(height: 16),

        StreamBuilder<List<ServiceModel>>(
          stream: _servicesStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _emptySection(
                icon: Icons.cloud_off_outlined,
                message: 'Unable to load services.',
              );
            }

            if (!snapshot.hasData) {
              return _loadingSection();
            }

            final services = snapshot.data!;

            if (services.isEmpty) {
              return _emptySection(
                icon: Icons.content_cut,
                message: 'No services available yet.',
              );
            }

            return Column(children: services.map(_serviceCard).toList());
          },
        ),
      ],
    );
  }

  // BARBERS SECTION

  Widget _buildBarbers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(
          'Meet Our Barbers',
          'Choose your preferred barber when booking.',
        ),

        const SizedBox(height: 16),

        StreamBuilder<List<BarberModel>>(
          stream: _barbersStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _emptySection(
                icon: Icons.cloud_off_outlined,
                message: 'Unable to load barbers.',
              );
            }

            if (!snapshot.hasData) {
              return _loadingSection();
            }

            final barbers = snapshot.data!;

            if (barbers.isEmpty) {
              return _emptySection(
                icon: Icons.person_off_outlined,
                message: 'No active barbers available yet.',
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 540
                    ? 3
                    : constraints.maxWidth >= 300
                    ? 2
                    : 1;

                const spacing = 12.0;

                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: barbers.map((barber) {
                    return SizedBox(width: width, child: _barberCard(barber));
                  }).toList(),
                );
              },
            );
          },
        ),
      ],
    );
  }

  // MOBILE LAYOUT

  Widget _mobileContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _shopHeader(false),
        const SizedBox(height: 28),
        _buildServices(),
        const SizedBox(height: 28),
        _buildBarbers(),
      ],
    );
  }

  // TABLET LAYOUT

  Widget _wideContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: _shopHeader(true)),
        const SizedBox(width: 32),
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildServices(),
              const SizedBox(height: 28),
              _buildBarbers(),
            ],
          ),
        ),
      ],
    );
  }

  // BOOKING BUTTON

  Widget _bookingBar() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openBooking,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Book Appointment'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Barbershop Details')),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 800;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 32 : 20,
                    16,
                    wide ? 32 : 20,
                    30,
                  ),
                  child: wide ? _wideContent() : _mobileContent(),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _bookingBar(),
    );
  }
}
