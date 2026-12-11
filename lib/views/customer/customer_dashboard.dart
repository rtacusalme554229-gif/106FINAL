import 'package:flutter/material.dart';

import '../../controllers/live_shop_controller.dart';
import '../../models/barbershop_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/barber_specializations.dart';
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
  String _selectedSkill = 'All';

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

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchText = '';
      _selectedSkill = 'All';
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
                      fontWeight: FontWeight.bold,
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
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Discover your preferred services, '
                    'find skilled barbers, and book '
                    'your next appointment.',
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
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Book at your convenience',
                            style: TextStyle(color: Colors.white, fontSize: 11),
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
        setState(() => _searchText = value.trim());
      },
      onSubmitted: (_) {
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(
        hintText: 'Search barbershop or location',
        prefixIcon: const Icon(Icons.search, color: AppColors.primary),
        suffixIcon: _searchText.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();

                  setState(() => _searchText = '');
                },
                icon: const Icon(Icons.close),
              )
            : null,
      ),
    );
  }

  // SERVICE AND SPECIALIZATION FILTER

  Widget _buildSpecializationFilter() {
    final skills = ['All', ...BarberSpecializations.options];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.tune, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Services & Specializations',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            if (_selectedSkill != 'All')
              TextButton(
                onPressed: () {
                  setState(() => _selectedSkill = 'All');
                },
                child: const Text('Reset'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Find shops offering your preferred service '
          'or barbers with the skills you need.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: skills.map((skill) {
              final selected = _selectedSkill == skill;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(skill),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textDark,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedSkill = skill);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // SHOP RESULTS

  Widget _buildShops() {
    return StreamBuilder<List<BarbershopModel>>(
      stream: _shopsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _MessageCard(
            icon: Icons.cloud_off_outlined,
            title: 'Unable to load barbershops',
            message: 'Please check your connection.',
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final shops = _controller.searchShops(snapshot.data!, _searchText);

        final hasFilter = _searchText.isNotEmpty || _selectedSkill != 'All';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              hasFilter ? 'Search Results' : 'Explore Barbershops',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedSkill == 'All'
                  ? 'Discover approved barbershops.'
                  : 'Find shops offering $_selectedSkill '
                        'or barbers specializing in it.',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),

            if (shops.isEmpty)
              _MessageCard(
                icon: Icons.search_off,
                title: 'No barbershops found',
                message: 'Try another name or location.',
                onClear: hasFilter ? _clearFilters : null,
              )
            else if (_selectedSkill == 'All')
              _ShopGrid(
                results: shops.map((shop) {
                  return ShopFilterResult(
                    shop: shop,
                    services: const [],
                    barbers: const [],
                  );
                }).toList(),
                onOpenShop: _openShop,
                showMatches: false,
              )
            else
              _FilteredShopList(
                shops: shops,
                controller: _controller,
                specialization: _selectedSkill,
                onOpenShop: _openShop,
                onClear: _clearFilters,
              ),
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
                      const SizedBox(height: 20),
                      _buildSpecializationFilter(),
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

// FILTERED SHOP LIST

class _FilteredShopList extends StatefulWidget {
  final List<BarbershopModel> shops;
  final LiveShopController controller;
  final String specialization;
  final ValueChanged<BarbershopModel> onOpenShop;
  final VoidCallback onClear;

  const _FilteredShopList({
    required this.shops,
    required this.controller,
    required this.specialization,
    required this.onOpenShop,
    required this.onClear,
  });

  @override
  State<_FilteredShopList> createState() => _FilteredShopListState();
}

class _FilteredShopListState extends State<_FilteredShopList> {
  late Stream<List<ShopFilterResult>> _resultsStream;

  @override
  void initState() {
    super.initState();
    _refreshStream();
  }

  @override
  void didUpdateWidget(covariant _FilteredShopList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.specialization != widget.specialization ||
        !_sameShops(oldWidget.shops, widget.shops)) {
      _refreshStream();
    }
  }

  bool _sameShops(
    List<BarbershopModel> previous,
    List<BarbershopModel> current,
  ) {
    if (previous.length != current.length) {
      return false;
    }

    for (int i = 0; i < previous.length; i++) {
      final a = previous[i];
      final b = current[i];

      if (a.id != b.id ||
          a.name != b.name ||
          a.location != b.location ||
          a.imageUrl != b.imageUrl ||
          a.description != b.description ||
          a.startingPrice != b.startingPrice) {
        return false;
      }
    }

    return true;
  }

  void _refreshStream() {
    _resultsStream = widget.controller.watchFilteredShops(
      widget.shops,
      widget.specialization,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ShopFilterResult>>(
      stream: _resultsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _MessageCard(
            icon: Icons.cloud_off_outlined,
            title: 'Unable to load results',
            message:
                'Please check your connection '
                'and try again.',
            onClear: widget.onClear,
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting ||
            !snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final results = snapshot.data!;

        if (results.isEmpty) {
          return _MessageCard(
            icon: Icons.search_off,
            title: 'No matching barbershops',
            message:
                'No shops offering ${widget.specialization} '
                'or active barbers specializing in it '
                'were found.',
            onClear: widget.onClear,
          );
        }

        return _ShopGrid(
          results: results,
          onOpenShop: widget.onOpenShop,
          showMatches: true,
        );
      },
    );
  }
}

// RESPONSIVE SHOP GRID

class _ShopGrid extends StatelessWidget {
  final List<ShopFilterResult> results;
  final ValueChanged<BarbershopModel> onOpenShop;
  final bool showMatches;

  const _ShopGrid({
    required this.results,
    required this.onOpenShop,
    required this.showMatches,
  });

  Widget _matchRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _matchingDetails(ShopFilterResult result) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result.services.isNotEmpty)
            _matchRow(
              icon: Icons.content_cut,
              title: 'Matching Services',
              value: result.services
                  .map(
                    (service) =>
                        '${service.name} '
                        '(₱${service.price.toStringAsFixed(0)})',
                  )
                  .join(', '),
            ),

          if (result.services.isNotEmpty && result.barbers.isNotEmpty)
            const SizedBox(height: 12),

          if (result.barbers.isNotEmpty)
            _matchRow(
              icon: Icons.person_outline,
              title: 'Matching Barbers',
              value: result.barbers.map((barber) => barber.name).join(', '),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${results.length} '
          '${showMatches ? 'matching ' : ''}'
          '${results.length == 1 ? 'shop' : 'shops'}',
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720 ? 2 : 1;

            const spacing = 16.0;

            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: results.map((result) {
                return SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BarbershopCard(
                        shop: result.shop,
                        onTap: () => onOpenShop(result.shop),
                      ),
                      if (showMatches) _matchingDetails(result),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

// EMPTY AND ERROR STATES

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onClear;

  const _MessageCard({
    required this.icon,
    required this.title,
    required this.message,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 48, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            if (onClear != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onClear,
                child: const Text('Clear Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
