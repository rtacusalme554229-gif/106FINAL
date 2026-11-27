
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../controllers/shop_registration_controller.dart';
import '../../utils/app_colors.dart';
import 'shop_registration_screen.dart';
import 'services_management_screen.dart';
import 'barber_management_screen.dart';
import 'manager_assignment_screen.dart';
import 'appointment_management_screen.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() =>
      _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final ShopRegistrationController _controller =
      ShopRegistrationController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>>
      _shopsStream;

  @override
  void initState() {
    super.initState();
    _shopsStream = _controller.watchMyShops();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  void _open(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 21),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _noShop() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Register your barbershop to start '
              'managing your business with Trimly.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _open(
                  const ShopRegistrationScreen(),
                ),
                icon: const Icon(Icons.storefront),
                label: const Text('Register My Barbershop'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _managementButton({
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(title),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _shopDashboard(
    Map<String, dynamic> shop,
    String shopId,
  ) {
    final name = shop['shopName'] as String? ??
        'My Barbershop';
    final location = shop['location'] as String? ?? '';
    final phone = shop['contactNumber'] as String? ?? '';
    final description =
        shop['description'] as String? ?? '';
    final status =
        shop['approvalStatus'] as String? ?? 'pending';

    final approved = status == 'approved';
    final rejected = status == 'rejected';

    final statusColor = approved
        ? AppColors.primary
        : rejected
            ? Colors.red
            : Colors.orange;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: Icon(
            Icons.storefront,
            size: 75,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          location,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 25),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Registration Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Chip(
                  avatar: Icon(
                    approved
                        ? Icons.check_circle
                        : rejected
                            ? Icons.cancel
                            : Icons.hourglass_top,
                    color: statusColor,
                    size: 19,
                  ),
                  label: Text(status.toUpperCase()),
                  backgroundColor: AppColors.lightGreen,
                ),
                const SizedBox(height: 12),
                Text(
                  approved
                      ? 'Your barbershop is approved! '
                          'You can now manage your shop.'
                      : rejected
                          ? 'Your barbershop registration '
                              'was not approved.'
                          : 'Your registration is waiting '
                              'for Developer approval.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Shop Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                _infoRow(
                  Icons.location_on_outlined,
                  location,
                ),
                _infoRow(Icons.phone_outlined, phone),
                _infoRow(
                  Icons.description_outlined,
                  description,
                ),
              ],
            ),
          ),
        ),
        if (approved) ...[
          const SizedBox(height: 25),
          const Text(
            'Shop Management',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 15),
          _managementButton(
            title: 'Manage Services',
            icon: Icons.content_cut,
            onPressed: () => _open(
              const ServicesManagementScreen(),
            ),
          ),
          const SizedBox(height: 12),
          _managementButton(
            title: 'Manage Barbers',
            icon: Icons.people_alt_outlined,
            onPressed: () => _open(
              const BarberManagementScreen(),
            ),
          ),
          const SizedBox(height: 12),
          _managementButton(
            title: 'Manage Shop Managers',
            icon: Icons.manage_accounts,
            onPressed: () => _open(
              const ManagerAssignmentScreen(),
            ),
          ),
          const SizedBox(height: 12),
          _managementButton(
            title: 'Manage Appointments',
            icon: Icons.calendar_month,
            onPressed: () => _open(
              AppointmentManagementScreen(
                shopId: shopId,
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Shop Owner Dashboard'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
        actions: [
          IconButton(
            tooltip: 'Log Out',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _shopsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load your shop:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          final shops = snapshot.data!.docs;

          if (shops.isEmpty) {
            return _noShop();
          }

          return _shopDashboard(
            shops.first.data(),
            shops.first.id,
          );
        },
      ),
    );
  }
}
