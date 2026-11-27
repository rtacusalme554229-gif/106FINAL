
import 'package:flutter/material.dart';

import '../../controllers/live_shop_controller.dart';
import '../../models/barbershop_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/barbershop_card.dart';
import 'barbershop_details_screen.dart';
import 'my_bookings_screen.dart';
import 'customer_profile_screen.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() =>
      _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  final LiveShopController _controller = LiveShopController();
  final TextEditingController _searchController =
      TextEditingController();

  late final Stream<List<BarbershopModel>> _shopsStream;

  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _shopsStream = _controller.watchApprovedShops();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openShop(BarbershopModel shop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BarbershopDetailsScreen(shop: shop),
      ),
    );
  }

  void _openBookings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyBookingsScreen(),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CustomerProfileScreen(),
      ),
    );
  }

  Widget _buildShops() {
    return StreamBuilder<List<BarbershopModel>>(
      stream: _shopsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(25),
            child: Text(
              'Unable to load barbershops:\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        final shops = snapshot.data!;

        final filtered = shops.where((shop) {
          final query = _searchText.toLowerCase();

          return shop.name.toLowerCase().contains(query) ||
              shop.location.toLowerCase().contains(query);
        }).toList();

        if (filtered.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(35),
            child: Column(
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: 65,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 15),
                Text(
                  _searchText.isEmpty
                      ? 'No approved barbershops yet.'
                      : 'No barbershops found.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: filtered.map((shop) {
            return BarbershopCard(
              shop: shop,
              onTap: () => _openShop(shop),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),
              const Text(
                'Welcome to Trimly 👋',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Find your fresh cut.',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchText = value.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search barbershops or area...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Explore Barbershops',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildShops(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        onTap: (index) {
          if (index == 1) {
            _openBookings();
          } else if (index == 2) {
            _openProfile();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
