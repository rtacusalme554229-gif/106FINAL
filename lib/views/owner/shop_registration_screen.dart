
import 'package:flutter/material.dart';

import '../../controllers/shop_registration_controller.dart';
import '../../utils/app_colors.dart';

class ShopRegistrationScreen extends StatefulWidget {
  const ShopRegistrationScreen({super.key});

  @override
  State<ShopRegistrationScreen> createState() =>
      _ShopRegistrationScreenState();
}

class _ShopRegistrationScreenState
    extends State<ShopRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _shopNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactController = TextEditingController();

  final ShopRegistrationController _controller =
      ShopRegistrationController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _shopNameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _controller.registerShop(
        shopName: _shopNameController.text,
        location: _locationController.text,
        description: _descriptionController.text,
        contactNumber: _contactController.text,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Registration Submitted!'),
            content: const Text(
              'Your barbershop registration has been saved.\n\n'
              'Status: Pending Approval\n\n'
              'Please wait for the Trimly Developer '
              'to review your shop.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        enabled: !_isSubmitting,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            icon,
            color: AppColors.primary,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 2,
            ),
          ),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Register Barbershop'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  color: AppColors.primary,
                  size: 55,
                ),

                const SizedBox(height: 14),

                const Text(
                  'Register Your Barbershop',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Enter your barbershop details below. '
                  'Your shop will be reviewed before '
                  'it becomes available to customers.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 30),

                _buildField(
                  controller: _shopNameController,
                  label: 'Barbershop Name',
                  icon: Icons.store_outlined,
                  validator: (value) {
                    final text = value?.trim() ?? '';

                    if (text.length < 3 ||
                        text.length > 100) {
                      return 'Enter 3 to 100 characters';
                    }
                    return null;
                  },
                ),

                _buildField(
                  controller: _locationController,
                  label: 'Shop Address / Location',
                  icon: Icons.location_on_outlined,
                  validator: (value) {
                    final text = value?.trim() ?? '';

                    if (text.length < 5 ||
                        text.length > 200) {
                      return 'Enter 5 to 200 characters';
                    }
                    return null;
                  },
                ),

                _buildField(
                  controller: _contactController,
                  label: 'Contact Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final text = value?.trim() ?? '';

                    if (!RegExp(r'^[0-9+() -]{7,20}$')
                        .hasMatch(text)) {
                      return 'Enter a valid contact number';
                    }
                    return null;
                  },
                ),

                _buildField(
                  controller: _descriptionController,
                  label: 'Shop Description',
                  icon: Icons.description_outlined,
                  maxLines: 4,
                  validator: (value) {
                    final text = value?.trim() ?? '';

                    if (text.isEmpty ||
                        text.length > 1000) {
                      return 'Enter 1 to 1000 characters';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSubmitting
                        ? null
                        : _submitRegistration,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit Registration',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                const Center(
                  child: Text(
                    'All new barbershops require Developer approval.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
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
