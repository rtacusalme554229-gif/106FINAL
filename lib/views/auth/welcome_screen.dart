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

  // BARBERSHOP IMAGE

  Widget _imagePanel({required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/barbershop.jpeg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryLight, AppColors.primaryDark],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.storefront_outlined,
                    size: 100,
                    color: AppColors.lightGreen,
                  ),
                ),
              );
            },
          ),

          // DARK GRADIENT OVERLAY
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.10),
                  Colors.black.withValues(alpha: 0.05),
                  Colors.black.withValues(alpha: 0.75),
                ],
                stops: const [0, 0.4, 1],
              ),
            ),
          ),

          // IMAGE CAPTION
          const Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THE TRIMLY EXPERIENCE',
                  style: TextStyle(
                    color: AppColors.lightGreen,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Look good.\nFeel good.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

  // FEATURE ROW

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
          'Your next fresh cut starts here.',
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

        // LOGIN BUTTON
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

        // REGISTRATION BUTTON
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

              _imagePanel(height: 240),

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
              // LEFT IMAGE PANEL

              Expanded(flex: 6, child: _imagePanel(height: panelHeight)),

              const SizedBox(width: 40),

              // RIGHT WELCOME PANEL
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

  // RESPONSIVE SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 800;

            if (isWide) {
              return _wideLayout(context, constraints);
            }

            return _mobileLayout(context);
          },
        ),
      ),
    );
  }
}
