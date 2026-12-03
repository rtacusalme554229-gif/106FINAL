import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../controllers/shop_registration_controller.dart';
import '../../models/appointment_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/appointment_statistics.dart';

import 'shop_registration_screen.dart';
import 'services_management_screen.dart';
import 'barber_management_screen.dart';
import 'manager_assignment_screen.dart';
import 'appointment_management_screen.dart';
import 'appointment_report_screen.dart';
import 'shop_photo_screen.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final _controller = ShopRegistrationController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _shopsStream;

  Stream<QuerySnapshot<Map<String, dynamic>>>? _appointmentsStream;
  String? _statisticsShopId;

  @override
  void initState() {
    super.initState();
    _shopsStream = _controller.watchMyShops();
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _heading(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _managementCard(
    String title,
    String subtitle,
    IconData icon,
    Widget screen,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: AppColors.lightGreen,
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(screen),
      ),
    );
  }

  Widget _header(String name, String location) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.storefront_outlined, color: Colors.white, size: 36),
          const SizedBox(height: 16),
          const Text(
            'SHOP OWNER WORKSPACE',
            style: TextStyle(
              color: AppColors.lightGreen,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(location, style: const TextStyle(color: AppColors.lightGreen)),
          const SizedBox(height: 12),
          const Text(
            'Manage your business, one appointment at a time.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _registrationStatus(String status) {
    final approved = status == 'approved';
    final rejected = status == 'rejected';

    final color = approved
        ? AppColors.primary
        : rejected
        ? Colors.red.shade700
        : Colors.orange.shade800;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(
          approved
              ? Icons.verified_outlined
              : rejected
              ? Icons.cancel_outlined
              : Icons.schedule,
          color: color,
          size: 30,
        ),
        title: Text(
          'Registration: ${status.toUpperCase()}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          approved
              ? 'Your barbershop is approved and active.'
              : rejected
              ? 'Your registration was not approved.'
              : 'Waiting for developer approval.',
        ),
      ),
    );
  }

  Widget _statistics(String shopId) {
    if (_statisticsShopId != shopId || _appointmentsStream == null) {
      _statisticsShopId = shopId;

      _appointmentsStream = FirebaseFirestore.instance
          .collection('appointments')
          .where('shopId', isEqualTo: shopId)
          .snapshots();
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _appointmentsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Unable to load appointment statistics.');
        }

        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final appointments = snapshot.data!.docs
            .map(AppointmentModel.fromFirestore)
            .toList();

        return AppointmentStatistics(
          appointments: appointments,
          showRevenue: true,
        );
      },
    );
  }

  Widget _noShop() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.add_business_outlined,
                size: 80,
                color: AppColors.primary,
              ),
              const SizedBox(height: 20),
              const Text(
                'Welcome, Shop Owner!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Register your barbershop to start managing '
                'your business with Trimly.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _open(const ShopRegistrationScreen()),
                icon: const Icon(Icons.storefront),
                label: const Text('Register My Barbershop'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shopDashboard(Map<String, dynamic> shop, String shopId) {
    final name = shop['shopName'] as String? ?? 'My Barbershop';
    final location = shop['location'] as String? ?? '';
    final status = shop['approvalStatus'] as String? ?? 'pending';

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(name, location),
              const SizedBox(height: 16),
              _registrationStatus(status),

              if (status == 'approved') ...[
                _heading('Business Overview'),
                const Text('All-time appointment statistics'),
                const SizedBox(height: 14),

                _statistics(shopId),

                _heading('Shop Management'),

                // PHASE 11F.3: SHOP COVER PHOTO
                _managementCard(
                  'Manage Shop Photo',
                  'Upload or update your barbershop cover photo',
                  Icons.add_photo_alternate_outlined,
                  ShopPhotoScreen(
                    shopId: shopId,
                    imageUrl: (shop['imageUrl'] ?? '').toString(),
                  ),
                ),

                _managementCard(
                  'Manage Appointments',
                  'Review and manage customer bookings',
                  Icons.calendar_month_outlined,
                  AppointmentManagementScreen(shopId: shopId),
                ),

                _managementCard(
                  'Manage Services',
                  'Update services, prices and duration',
                  Icons.content_cut,
                  const ServicesManagementScreen(),
                ),

                _managementCard(
                  'Manage Barbers',
                  'Manage barbers and working schedules',
                  Icons.people_alt_outlined,
                  const BarberManagementScreen(),
                ),

                _managementCard(
                  'Manage Shop Managers',
                  'Assign and manage shop managers',
                  Icons.manage_accounts_outlined,
                  const ManagerAssignmentScreen(),
                ),

                _managementCard(
                  'Appointment Reports',
                  'View records and estimated revenue',
                  Icons.bar_chart,
                  AppointmentReportScreen(shopId: shopId),
                ),
              ],

              _heading('Shop Information'),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: const Text('Location'),
                      subtitle: Text(location),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.phone_outlined),
                      title: const Text('Contact Number'),
                      subtitle: Text('${shop['contactNumber'] ?? ''}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text('Description'),
                      subtitle: Text('${shop['description'] ?? ''}'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Log Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _shopsStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Unable to load your barbershop.'),
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final shops = snapshot.data!.docs;

            if (shops.isEmpty) return _noShop();

            return _shopDashboard(shops.first.data(), shops.first.id);
          },
        ),
      ),
    );
  }
}
