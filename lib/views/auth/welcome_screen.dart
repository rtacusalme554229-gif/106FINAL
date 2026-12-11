import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../widgets/auth_brand.dart';
import 'login_screen.dart';
import 'account_type_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  // FEATURE ICON

  Widget _feature({required IconData icon, required String label}) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, size: 23, color: AppColors.primary),
          ),
          const SizedBox(height: 9),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _features() {
    return Row(
      children: [
        _feature(icon: Icons.storefront_outlined, label: 'Discover'),
        _feature(icon: Icons.calendar_month_outlined, label: 'Book'),
        _feature(icon: Icons.content_cut, label: 'Get Fresh'),
      ],
    );
  }

  // WELCOME CONTENT

  Widget _welcomeContent({required BuildContext context, required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (wide) ...[
          const Align(alignment: Alignment.centerLeft, child: AuthBrand()),
          const SizedBox(height: 30),
        ],

        const Text(
          'WELCOME TO TRIMLY',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Your next cut,\none tap away.',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: wide ? 42 : 32,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -1.3,
          ),
        ),

        const SizedBox(height: 14),

        Text(
          'Discover local barbershops and book your '
          'preferred barber at a time that works for you.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: wide ? 16 : 14,
            height: 1.6,
          ),
        ),

        const SizedBox(height: 26),

        _features(),

        const SizedBox(height: 30),

        ElevatedButton(
          onPressed: () => _open(context, const LoginScreen()),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Get Started'),
              SizedBox(width: 10),
              Icon(Icons.arrow_forward, size: 20),
            ],
          ),
        ),

        const SizedBox(height: 12),

        OutlinedButton(
          onPressed: () => _open(context, const AccountTypeScreen()),
          child: const Text('Create an Account'),
        ),

        const SizedBox(height: 22),

        const Text(
          'Find your barber. Book your time.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  // SMARTPHONE LAYOUT

  Widget _mobileLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AuthBrand(compact: true),
              ),

              const SizedBox(height: 22),

              const _BookingIllustration(height: 260),

              const SizedBox(height: 26),

              _welcomeContent(context: context, wide: false),
            ],
          ),
        ),
      ),
    );
  }

  // TABLET AND LANDSCAPE LAYOUT

  Widget _wideLayout(BuildContext context, BoxConstraints constraints) {
    final panelHeight = (constraints.maxHeight - 64)
        .clamp(360.0, 620.0)
        .toDouble();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: _BookingIllustration(height: panelHeight),
              ),

              const SizedBox(width: 40),

              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _welcomeContent(context: context, wide: true),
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
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return constraints.maxWidth >= 800
                ? _wideLayout(context, constraints)
                : _mobileLayout(context);
          },
        ),
      ),
    );
  }
}

// ANIMATED BOOKING ILLUSTRATION

class _BookingIllustration extends StatefulWidget {
  final double height;

  const _BookingIllustration({required this.height});

  @override
  State<_BookingIllustration> createState() => _BookingIllustrationState();
}

class _BookingIllustrationState extends State<_BookingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // DECORATIVE BACKGROUND CIRCLES

  Widget _circle(double size) {
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
      ),
    );
  }

  // SMALL DECORATIVE ICON

  Widget _floatingIcon(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Icon(icon, color: AppColors.lightGreen, size: 20),
    );
  }

  // CALENDAR CARD

  Widget _calendarCard() {
    return Container(
      width: 168,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
                size: 17,
              ),
              SizedBox(width: 7),
              Text(
                'Book your day',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (day) => Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: 5),

          for (int row = 0; row < 3; row++)
            Row(
              children: List.generate(7, (column) {
                final day = row * 7 + column + 1;
                final selected = day == 12;

                return Expanded(
                  child: Container(
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: selected
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  // APPOINTMENT CARD

  Widget _appointmentCard() {
    return Container(
      width: 256,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.content_cut,
              color: AppColors.primary,
              size: 23,
            ),
          ),

          const SizedBox(width: 11),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Classic Haircut',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '10:00 AM · 30 mins',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Booking confirmed',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.check_circle, color: AppColors.success, size: 23),
        ],
      ),
    );
  }

  // ILLUSTRATION PANEL

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryLight,
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
      ),
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _circle(160),
            _circle(230),
            _circle(300),
            _circle(370),

            // RESPONSIVE ANIMATED CONTENT
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 34),
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 320,
                  height: 245,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final movement = Curves.easeInOut.transform(
                        _controller.value,
                      );

                      final offset = (movement - 0.5) * 12;

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: 48,
                            left: 12,
                            child: Transform.translate(
                              offset: Offset(0, offset),
                              child: _floatingIcon(Icons.content_cut),
                            ),
                          ),

                          Positioned(
                            top: 78,
                            right: 10,
                            child: Transform.translate(
                              offset: Offset(0, -offset),
                              child: _floatingIcon(Icons.access_time),
                            ),
                          ),

                          Positioned(
                            top: 15,
                            left: 78,
                            child: Transform.translate(
                              offset: Offset(0, -offset),
                              child: Transform.rotate(
                                angle: -0.12,
                                child: _calendarCard(),
                              ),
                            ),
                          ),

                          Positioned(
                            top: 150,
                            left: 32,
                            child: Transform.translate(
                              offset: Offset(0, offset),
                              child: Transform.rotate(
                                angle: 0.055,
                                child: _appointmentCard(),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            // PANEL CAPTION
            const Positioned(
              left: 12,
              right: 12,
              bottom: 16,
              child: Text(
                'BOOK. RELAX. GET FRESH.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.lightGreen,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
