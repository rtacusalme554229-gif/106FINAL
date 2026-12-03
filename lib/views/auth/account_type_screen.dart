import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../widgets/auth_brand.dart';
import 'register_screen.dart';

class AccountTypeScreen extends StatelessWidget {
  const AccountTypeScreen({super.key});

  Widget _feature(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 17,
            color: AppColors.primary,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String role,
    required List<String> features,
  }) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RegisterScreen(role: role)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icon, size: 30, color: AppColors.primary),
              ),

              const SizedBox(height: 16),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 18),

              ...features.map(_feature),

              const Divider(height: 24),

              const Row(
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.arrow_forward, color: AppColors.primary, size: 21),
                ],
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
      appBar: AppBar(title: const Text('Account Type')),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AuthBrand(compact: true),
                ),

                const SizedBox(height: 30),

                const Text(
                  'GET STARTED',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Join Trimly.',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Choose how you would like to use Trimly.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 26),

                _accountCard(
                  context,
                  icon: Icons.person_outline,
                  title: "I'm a Customer",
                  subtitle:
                      'Discover local barbershops and book your next haircut.',
                  role: 'customer',
                  features: [
                    'Browse barbershops',
                    'Book appointments',
                    'Track your bookings',
                  ],
                ),

                const SizedBox(height: 16),

                _accountCard(
                  context,
                  icon: Icons.storefront_outlined,
                  title: "I'm a Shop Owner",
                  subtitle: 'Bring your barbershop business to Trimly.',
                  role: 'owner',
                  features: [
                    'Register your barbershop',
                    'Manage barbers and services',
                    'Manage customer appointments',
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'Choose the account type that best fits your needs.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
