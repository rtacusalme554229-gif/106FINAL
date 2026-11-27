
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controllers/service_management_controller.dart';
import '../../utils/app_colors.dart';

class ServicesManagementScreen extends StatefulWidget {
  const ServicesManagementScreen({super.key});

  @override
  State<ServicesManagementScreen> createState() =>
      _ServicesManagementScreenState();
}

class _ServicesManagementScreenState
    extends State<ServicesManagementScreen> {
  final ServiceManagementController _controller =
      ServiceManagementController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>>
      _servicesStream;

  @override
  void initState() {
    super.initState();
    _servicesStream = _controller.watchServices();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ==========================================
  // ADD OR EDIT SERVICE
  // ==========================================

  Future<void> _openServiceForm({
    String? serviceId,
    Map<String, dynamic>? existing,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _ServiceFormDialog(
          controller: _controller,
          serviceId: serviceId,
          existing: existing,
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      _showMessage(
        serviceId == null
            ? 'Service added successfully!'
            : 'Service updated successfully!',
      );
    }
  }

  // ==========================================
  // DELETE SERVICE
  // ==========================================

  Future<void> _deleteService(
    String serviceId,
    String serviceName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Service?'),
          content: Text(
            'Are you sure you want to delete "$serviceName"?',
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
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await _controller.deleteService(serviceId);

      _showMessage('Service deleted successfully!');
    } catch (error) {
      _showMessage(
        'Failed to delete service: $error',
      );
    }
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.content_cut,
              size: 80,
              color: AppColors.primary,
            ),
            SizedBox(height: 20),
            Text(
              'No Services Yet',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Start adding services to your barbershop.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SERVICE CARD
  // ==========================================

  Widget _buildServiceCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final service = document.data();

    final name =
        service['name'] as String? ?? 'Unnamed Service';

    final description =
        service['description'] as String? ?? '';

    final price =
        (service['price'] as num?)?.toDouble() ?? 0;

    final duration =
        (service['durationMinutes'] as num?)?.toInt() ?? 0;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.content_cut,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),

            if (description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ],

            const SizedBox(height: 16),

            Row(
              children: [
                const Icon(
                  Icons.payments_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  '₱${price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 20),
                const Icon(
                  Icons.access_time,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text('$duration min'),
              ],
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _openServiceForm(
                        serviceId: document.id,
                        existing: service,
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _deleteService(
                        document.id,
                        name,
                      );
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Manage Services',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openServiceForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Service'),
      ),

      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: _servicesStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load services:\n${snapshot.error}',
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

          final services = snapshot.data!.docs;

          if (services.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16, 16, 16, 100,
            ),
            itemCount: services.length,
            itemBuilder: (context, index) {
              return _buildServiceCard(
                services[index],
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// SEPARATE ADD / EDIT SERVICE DIALOG
// ==========================================

class _ServiceFormDialog extends StatefulWidget {
  final ServiceManagementController controller;
  final String? serviceId;
  final Map<String, dynamic>? existing;

  const _ServiceFormDialog({
    required this.controller,
    this.serviceId,
    this.existing,
  });

  @override
  State<_ServiceFormDialog> createState() =>
      _ServiceFormDialogState();
}

class _ServiceFormDialogState
    extends State<_ServiceFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;

  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.serviceId != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.existing?['name']?.toString() ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.existing?['description']?.toString() ?? '',
    );

    _priceController = TextEditingController(
      text: widget.existing?['price']?.toString() ?? '',
    );

    _durationController = TextEditingController(
      text: widget.existing?['durationMinutes']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();

    super.dispose();
  }

  // ==========================================
  // SAVE SERVICE
  // ==========================================

  Future<void> _saveService() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text.trim();
    final description =
        _descriptionController.text.trim();

    final price =
        double.parse(_priceController.text.trim());

    final duration =
        int.parse(_durationController.text.trim());

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        await widget.controller.updateService(
          serviceId: widget.serviceId!,
          name: name,
          description: description,
          price: price,
          durationMinutes: duration,
        );
      } else {
        await widget.controller.addService(
          name: name,
          description: description,
          price: price,
          durationMinutes: duration,
        );
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  // ==========================================
  // FORM UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing ? 'Edit Service' : 'Add New Service',
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),

      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSaving,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Service Name',
                    hintText: 'Classic Haircut',
                    prefixIcon: Icon(Icons.content_cut),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter a service name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _descriptionController,
                  enabled: !_isSaving,
                  maxLength: 500,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Professional haircut',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _priceController,
                  enabled: !_isSaving,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price (PHP)',
                    prefixText: '₱ ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final price =
                        double.tryParse(value?.trim() ?? '');

                    if (price == null ||
                        !price.isFinite ||
                        price <= 0 ||
                        price > 100000) {
                      return 'Enter a valid price';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _durationController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duration (minutes)',
                    hintText: '30',
                    prefixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final duration =
                        int.tryParse(value?.trim() ?? '');

                    if (duration == null ||
                        duration < 5 ||
                        duration > 480) {
                      return 'Enter 5 to 480 minutes';
                    }

                    return null;
                  },
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: _isSaving ? null : _saveService,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: _isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  _isEditing
                      ? 'Save Changes'
                      : 'Add Service',
                ),
        ),
      ],
    );
  }
}
