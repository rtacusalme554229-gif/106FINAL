import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/appointment_statistics.dart';
import '../owner/appointment_management_screen.dart';
import '../owner/shop_photo_screen.dart';
import '../owner/barber_photos_management_screen.dart';
import '../owner/service_photos_management_screen.dart';

class ManagerDashboard extends StatefulWidget {
  final String shopId;

  const ManagerDashboard({super.key, required this.shopId});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _shopStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _appointmentsStream;

  @override
  void initState() {
    super.initState();

    _shopStream = FirebaseFirestore.instance
        .collection('barbershops')
        .doc(widget.shopId)
        .snapshots();

    _appointmentsStream = FirebaseFirestore.instance
        .collection('appointments')
        .where('shopId', isEqualTo: widget.shopId)
        .snapshots();
  }

  Widget _statistics() {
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
          showRevenue: false,
        );
      },
    );
  }

  Widget _header(Map<String, dynamic> shop) {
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
          const Icon(
            Icons.manage_accounts_outlined,
            color: Colors.white,
            size: 36,
          ),
          const SizedBox(height: 16),
          const Text(
            'SHOP MANAGER WORKSPACE',
            style: TextStyle(
              color: AppColors.lightGreen,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${shop['shopName'] ?? 'My Barbershop'}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${shop['location'] ?? ''}',
            style: const TextStyle(color: AppColors.lightGreen),
          ),
          const SizedBox(height: 12),
          const Text(
            'Manage your assigned shop appointments and photos.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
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
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(
          backgroundColor: AppColors.lightGreen,
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manager Dashboard'),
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
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _shopStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Unable to load assigned shop.'));
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final shop = snapshot.data!.data();

            if (shop == null || shop['approvalStatus'] != 'approved') {
              return const Center(child: Text('This shop is unavailable.'));
            }

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(shop),
                      _heading('Appointment Overview'),
                      const Text('All-time appointment statistics'),
                      const SizedBox(height: 14),
                      _statistics(),
                      _heading('Quick Actions'),

                      // APPOINTMENTS
                      _managementCard(
                        'Manage Appointments',
                        'Review, approve, reject and complete bookings.',
                        Icons.calendar_month_outlined,
                        AppointmentManagementScreen(shopId: widget.shopId),
                      ),

                      // SHOP COVER PHOTO
                      _managementCard(
                        'Manage Shop Photo',
                        'Upload or update the barbershop cover photo.',
                        Icons.add_photo_alternate_outlined,
                        ShopPhotoScreen(
                          shopId: widget.shopId,
                          imageUrl: (shop['imageUrl'] ?? '').toString(),
                        ),
                      ),

                      // BARBER PROFILE PHOTOS
                      _managementCard(
                        'Manage Barber Photos',
                        'Upload, replace or remove barber profile photos.',
                        Icons.people_outline,
                        BarberPhotosManagementScreen(shopId: widget.shopId),
                      ),

                      // PHASE 11F.5: SERVICE PHOTOS
                      _managementCard(
                        'Manage Service Photos',
                        'Upload, replace or remove haircut and service photos.',
                        Icons.content_cut,
                        ServicePhotosManagementScreen(shopId: widget.shopId),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
