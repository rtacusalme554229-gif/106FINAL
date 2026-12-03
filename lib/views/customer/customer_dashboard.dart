import 'package:flutter/material.dart';

import '../../controllers/live_shop_controller.dart';
import '../../models/barbershop_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/auth_brand.dart';
import '../../widgets/barbershop_card.dart';

import 'barbershop_details_screen.dart';
import 'my_bookings_screen.dart';
import 'customer_profile_screen.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  final LiveShopController _controller = LiveShopController();

  final TextEditingController _searchController = TextEditingController();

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

  // NAVIGATION

  void _openShop(BarbershopModel shop) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BarbershopDetailsScreen(shop: shop)),
    );
  }

  void _openBookings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CustomerProfileScreen()),
    );
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _searchText = '';
    });
  }

  // HEADER

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: AuthBrand(compact: true),
          ),
        ),

        Material(
          color: AppColors.lightGreen,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: _openProfile,
            tooltip: 'My Profile',
            icon: const Icon(Icons.person_outline, color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  // HERO BANNER

  Widget _buildHero(bool wide) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/barbershop.jpeg',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(color: AppColors.primaryDark);
              },
            ),
          ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primaryDark.withValues(alpha: 0.94),
                    AppColors.primaryDark.withValues(alpha: 0.55),
                  ],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(wide ? 32 : 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR NEXT FRESH LOOK',
                    style: TextStyle(
                      color: AppColors.lightGreen,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Great cuts.\nEasy bookings.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: wide ? 38 : 30,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      letterSpacing: -1,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Find your preferred barber and '
                    'book your next appointment.',
                    style: TextStyle(
                      color: AppColors.lightGreen,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: Colors.white,
                          size: 16,
                        ),

                        SizedBox(width: 7),

                        Flexible(
                          child: Text(
                            'Book at your convenience',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SEARCH FIELD

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: (value) {
        setState(() {
          _searchText = value.trim();
        });
      },
      onSubmitted: (value) {
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(
        hintText: 'Search barbershop or location',
        prefixIcon: const Icon(Icons.search, color: AppColors.primary),
        suffixIcon: _searchText.isNotEmpty
            ? IconButton(
                onPressed: _clearSearch,
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
              )
            : null,
      ),
    );
  }

  // EMPTY AND ERROR STATES

  Widget _messageCard({
    required IconData icon,
    required String title,
    required String message,
    bool showClearButton = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: AppColors.lightGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 38, color: AppColors.primary),
              ),
            ),

            const SizedBox(height: 18),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),

            if (showClearButton) ...[
              const SizedBox(height: 20),

              OutlinedButton(
                onPressed: _clearSearch,
                child: const Text('Clear Search'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // SHOP LIST

  Widget _buildShopList(List<BarbershopModel> shops) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 2 : 1;

        const spacing = 16.0;

        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: shops.map((shop) {
            return SizedBox(
              width: itemWidth,
              child: BarbershopCard(shop: shop, onTap: () => _openShop(shop)),
            );
          }).toList(),
        );
      },
    );
  }

  // LIVE FIRESTORE SHOPS

  Widget _buildShops() {
    return StreamBuilder<List<BarbershopModel>>(
      stream: _shopsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageCard(
            icon: Icons.cloud_off_outlined,
            title: 'Unable to load barbershops',
            message: 'Please check your connection and try again.',
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final shops = snapshot.data!;
        final query = _searchText.toLowerCase();

        final filtered = shops.where((shop) {
          return shop.name.toLowerCase().contains(query) ||
              shop.location.toLowerCase().contains(query);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _searchText.isEmpty
                        ? 'Explore Barbershops'
                        : 'Search Results',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${filtered.length} '
                    '${filtered.length == 1 ? 'shop' : 'shops'}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            Text(
              _searchText.isEmpty
                  ? 'Discover approved barbershops.'
                  : 'Showing results for "$_searchText".',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 18),

            if (filtered.isEmpty)
              _messageCard(
                icon: _searchText.isEmpty
                    ? Icons.storefront_outlined
                    : Icons.search_off,
                title: _searchText.isEmpty
                    ? 'No barbershops yet'
                    : 'No matching barbershops',
                message: _searchText.isEmpty
                    ? 'Approved barbershops will '
                          'appear here when available.'
                    : 'Try searching for another '
                          'barbershop name or location.',
                showClearButton: _searchText.isNotEmpty,
              )
            else
              _buildShopList(filtered),
          ],
        );
      },
    );
  }

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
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
                    18,
                    wide ? 32 : 20,
                    30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),

                      const SizedBox(height: 25),

                      _buildHero(wide),

                      const SizedBox(height: 24),

                      _buildSearch(),

                      const SizedBox(height: 28),

                      _buildShops(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            _openBookings();
          } else if (index == 2) {
            _openProfile();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Bookings',
          ),

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
