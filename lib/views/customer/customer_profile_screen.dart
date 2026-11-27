
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../utils/app_colors.dart';
import 'my_bookings_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() =>
      _CustomerProfileScreenState();
}

class _CustomerProfileScreenState
    extends State<CustomerProfileScreen> {
  final ProfileController _profileController =
      ProfileController();

  final AuthController _authController =
      AuthController();

  bool _loggingOut = false;

  // EDIT CUSTOMER NAME
  Future<void> _editProfile(String currentName) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return _EditProfileDialog(
          fullName: currentName,
          onSave: (newName) {
            return _profileController.updateProfile(
              fullName: newName,
            );
          },
        );
      },
    );

    if (!mounted) return;

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  // OPEN MY APPOINTMENTS
  void _openAppointments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyBookingsScreen(),
      ),
    );
  }

  // ABOUT TRIMLY
  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Trimly',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.content_cut,
        color: AppColors.primary,
        size: 40,
      ),
      children: const [
        Text(
          'Trimly is a multi-barbershop appointment '
          'booking and management mobile application.',
        ),
        SizedBox(height: 12),
        Text(
          'Customers can explore barbershops, choose '
          'services and barbers, and request appointments.',
        ),
      ],
    );
  }

  // FIREBASE LOGOUT
  Future<void> _logout() async {
    if (_loggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log Out'),
          content: const Text(
            'Are you sure you want to log out of Trimly?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Log Out',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _loggingOut = true;
    });

    try {
      await _authController.logout();

      if (!mounted) return;

      // Return to the root route.
      // AuthGate automatically shows WelcomeScreen.
      Navigator.of(context).popUntil(
        (route) => route.isFirst,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Logout failed: ${_authController.errorMessage(error)}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loggingOut = false;
        });
      }
    }
  }

  // REUSABLE PROFILE MENU ITEM
  Widget _profileOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    final color =
        isLogout ? Colors.red.shade700 : AppColors.primary;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        vertical: 6,
        horizontal: 4,
      ),
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: isLogout
              ? Colors.red.shade50
              : AppColors.lightGreen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: color,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: color,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<
        DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profileController.getCustomerProfile(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('My Profile'),
            ),
            body: const Center(
              child: Text(
                'Unable to load your profile. '
                'Please check your connection.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (!snapshot.hasData ||
            !snapshot.data!.exists) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('My Profile'),
            ),
            body: const Center(
              child: Text(
                'Customer profile not found.',
              ),
            ),
          );
        }

        final data = snapshot.data!.data()!;

        final fullName =
            (data['fullName'] as String?) ??
                'Trimly Customer';

        final email =
            (data['email'] as String?) ?? '';

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('My Profile'),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.primary,
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 15),

                // PROFILE AVATAR
                const Center(
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.lightGreen,
                    child: Icon(
                      Icons.person_outline,
                      size: 55,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // REAL CUSTOMER NAME
                Text(
                  fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 6),

                // REAL CUSTOMER EMAIL
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 12),

                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Customer Account',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 35),
                const Divider(),

                // EDIT PROFILE
                _profileOption(
                  icon: Icons.edit_outlined,
                  title: 'Edit Profile',
                  subtitle: 'Update your full name',
                  onTap: () => _editProfile(fullName),
                ),

                // MY APPOINTMENTS
                _profileOption(
                  icon: Icons.calendar_month_outlined,
                  title: 'My Appointments',
                  subtitle: 'View your booking requests',
                  onTap: _openAppointments,
                ),

                // ABOUT
                _profileOption(
                  icon: Icons.info_outline,
                  title: 'About Trimly',
                  subtitle: 'Learn more about the application',
                  onTap: _showAbout,
                ),

                const Divider(),

                // LOGOUT
                _profileOption(
                  icon: Icons.logout,
                  title: _loggingOut
                      ? 'Logging Out...'
                      : 'Log Out',
                  subtitle: 'Sign out of your Trimly account',
                  onTap: _loggingOut ? () {} : _logout,
                  isLogout: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// SEPARATE EDIT DIALOG
// Keeps controllers alive until the dialog is disposed.
class _EditProfileDialog extends StatefulWidget {
  final String fullName;
  final Future<void> Function(String fullName) onSave;

  const _EditProfileDialog({
    required this.fullName,
    required this.onSave,
  });

  @override
  State<_EditProfileDialog> createState() =>
      _EditProfileDialogState();
}

class _EditProfileDialogState
    extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.fullName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await widget.onSave(
        _nameController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _nameController,
            enabled: !_saving,
            textCapitalization:
                TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final name = value?.trim() ?? '';

              if (name.isEmpty) {
                return 'Please enter your name';
              }

              if (name.length > 100) {
                return 'Name is too long';
              }

              return null;
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _saveChanges,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save Changes'),
        ),
      ],
    );
  }
}
