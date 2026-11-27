
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../customer/customer_dashboard.dart';
import '../owner/owner_dashboard.dart';
import '../manager/manager_dashboard.dart';
import '../developer/developer_dashboard.dart';
import 'welcome_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        if (authSnapshot.hasError) {
          return const _MessageScreen(
            title: 'Authentication Error',
            message: 'Unable to verify your login.',
          );
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const WelcomeScreen();
        }

        return StreamBuilder<
            DocumentSnapshot<Map<String, dynamic>>>(
          key: ValueKey(user.uid),
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, profileSnapshot) {
            if (!profileSnapshot.hasData) {
              if (profileSnapshot.hasError) {
                return const _MessageScreen(
                  title: 'Profile Error',
                  message: 'Unable to load your profile.',
                );
              }
              return const _LoadingScreen();
            }

            final data = profileSnapshot.data!.data();

            if (data == null) {
              return const _MessageScreen(
                title: 'Profile Not Found',
                message: 'Your account profile was not found.',
              );
            }

            final role = data['role'] as String? ?? '';

            if (role == 'owner') {
              return const OwnerDashboard();
            }

            if (role == 'developer') {
              return const DeveloperDashboard();
            }

            if (role == 'customer') {
              return StreamBuilder<
                  DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('managerAssignments')
                    .doc(user.uid)
                    .snapshots(),
                builder: (context, managerSnapshot) {
                  if (managerSnapshot.hasError) {
                    return const _MessageScreen(
                      title: 'Manager Access Error',
                      message:
                          'Unable to check your manager assignment.',
                    );
                  }

                  if (!managerSnapshot.hasData) {
                    return const _LoadingScreen();
                  }

                  final assignment =
                      managerSnapshot.data!.data();

                  if (assignment != null) {
                    final shopId =
                        assignment['shopId'] as String? ?? '';

                    if (shopId.isNotEmpty) {
                      return ManagerDashboard(
                        shopId: shopId,
                      );
                    }
                  }

                  return const CustomerDashboard();
                },
              );
            }

            return const _MessageScreen(
              title: 'Account Role Unavailable',
              message: 'This account role is not supported.',
            );
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _MessageScreen extends StatelessWidget {
  final String title;
  final String message;

  const _MessageScreen({
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Trimly'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.info_outline,
                size: 70,
                color: AppColors.primary,
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
