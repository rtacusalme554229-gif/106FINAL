
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controllers/barber_management_controller.dart';
import '../../utils/app_colors.dart';
import 'barber_schedule_screen.dart';

class BarberManagementScreen extends StatefulWidget {
  const BarberManagementScreen({super.key});

  @override
  State<BarberManagementScreen> createState() =>
      _BarberManagementScreenState();
}

class _BarberManagementScreenState
    extends State<BarberManagementScreen> {
  final BarberManagementController _controller =
      BarberManagementController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>>
      _barbersStream;

  final Set<String> _processingIds = {};

  @override
  void initState() {
    super.initState();
    _barbersStream = _controller.watchBarbers();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openBarberForm({
    String? barberId,
    Map<String, dynamic>? existing,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _BarberFormDialog(
          controller: _controller,
          barberId: barberId,
          existing: existing,
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      _showMessage(
        barberId == null
            ? 'Barber added successfully!'
            : 'Barber updated successfully!',
      );
    }
  }

  Future<void> _toggleBarber(
    String barberId,
    bool currentStatus,
  ) async {
    if (_processingIds.contains(barberId)) return;

    setState(() {
      _processingIds.add(barberId);
    });

    try {
      await _controller.setBarberActive(
        barberId: barberId,
        isActive: !currentStatus,
      );

      _showMessage(
        currentStatus
            ? 'Barber marked as inactive.'
            : 'Barber marked as active.',
      );
    } catch (error) {
      _showMessage('Unable to update barber: $error');
    } finally {
      if (mounted) {
        setState(() {
          _processingIds.remove(barberId);
        });
      }
    }
  }

  Future<void> _deleteBarber(
    String barberId,
    String barberName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Barber?'),
          content: Text(
            'Are you sure you want to delete "$barberName"?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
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
    if (_processingIds.contains(barberId)) return;

    setState(() {
      _processingIds.add(barberId);
    });

    try {
      await _controller.deleteBarber(barberId);
      _showMessage('Barber deleted successfully!');
    } catch (error) {
      _showMessage('Unable to delete barber: $error');
    } finally {
      if (mounted) {
        setState(() {
          _processingIds.remove(barberId);
        });
      }
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 80,
              color: AppColors.primary,
            ),
            SizedBox(height: 20),
            Text(
              'No Barbers Yet',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Add your first barber to start building your team.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarberCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final barber = document.data();

    final name =
        barber['name'] as String? ?? 'Unnamed Barber';

    final specialization =
        barber['specialization'] as String? ?? '';

    final isActive =
        barber['isActive'] as bool? ?? false;

    final processing =
        _processingIds.contains(document.id);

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
                CircleAvatar(
                  radius: 27,
                  backgroundColor: AppColors.lightGreen,
                  child: const Icon(
                    Icons.person,
                    color: AppColors.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      if (specialization.isNotEmpty)
                        Text(
                          specialization,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Icon(
                  isActive
                      ? Icons.check_circle
                      : Icons.pause_circle,
                  color: isActive
                      ? AppColors.primary
                      : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isActive
                        ? 'Active Barber'
                        : 'Inactive Barber',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? AppColors.primary
                          : Colors.orange,
                    ),
                  ),
                ),
                Switch(
                  value: isActive,
                  activeTrackColor: AppColors.lightGreen,
                  activeThumbColor: AppColors.primary,
                  onChanged: processing
                      ? null
                      : (_) => _toggleBarber(
                            document.id,
                            isActive,
                          ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: processing
                    ? null
                    : () async {
                        final saved =
                            await Navigator.of(context)
                                .push<bool>(
                          MaterialPageRoute(
                            builder: (_) =>
                                BarberScheduleScreen(
                              shopId: _controller.shopId,
                              barberId: document.id,
                              barberName: name,
                            ),
                          ),
                        );

                        if (saved == true) {
                          _showMessage(
                            'Working schedule saved successfully!',
                          );
                        }
                      },
                icon: const Icon(
                  Icons.calendar_month_outlined,
                ),
                label: const Text(
                  'Set Working Schedule',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: processing
                        ? null
                        : () => _openBarberForm(
                              barberId: document.id,
                              existing: barber,
                            ),
                    icon: const Icon(
                      Icons.edit_outlined,
                    ),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: processing
                        ? null
                        : () => _deleteBarber(
                              document.id,
                              name,
                            ),
                    icon: const Icon(
                      Icons.delete_outline,
                    ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Manage Barbers',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: () => _openBarberForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Barber'),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: _barbersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load barbers:\n'
                  '${snapshot.error}',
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

          final barbers = snapshot.data!.docs;

          if (barbers.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16, 16, 16, 100,
            ),
            itemCount: barbers.length,
            itemBuilder: (context, index) {
              return _buildBarberCard(
                barbers[index],
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// ADD / EDIT BARBER DIALOG
// ==========================================

class _BarberFormDialog extends StatefulWidget {
  final BarberManagementController controller;
  final String? barberId;
  final Map<String, dynamic>? existing;

  const _BarberFormDialog({
    required this.controller,
    this.barberId,
    this.existing,
  });

  @override
  State<_BarberFormDialog> createState() =>
      _BarberFormDialogState();
}

class _BarberFormDialogState
    extends State<_BarberFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController
      _specializationController;

  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.barberId != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.existing?['name']?.toString() ?? '',
    );

    _specializationController =
        TextEditingController(
      text: widget.existing?['specialization']
              ?.toString() ??
          '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _saveBarber() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        await widget.controller.updateBarber(
          barberId: widget.barberId!,
          name: _nameController.text,
          specialization:
              _specializationController.text,
        );
      } else {
        await widget.controller.addBarber(
          name: _nameController.text,
          specialization:
              _specializationController.text,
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

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing
            ? 'Edit Barber'
            : 'Add New Barber',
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
              children: [
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSaving,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Barber Name',
                    hintText: 'Juan Dela Cruz',
                    prefixIcon:
                        Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter the barber name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller:
                      _specializationController,
                  enabled: !_isSaving,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    labelText: 'Specialization',
                    hintText:
                        'Fade Cuts and Beard Trimming',
                    prefixIcon:
                        Icon(Icons.content_cut),
                    border: OutlineInputBorder(),
                  ),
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
              : () => Navigator.of(context)
                  .pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed:
              _isSaving ? null : _saveBarber,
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
                      : 'Add Barber',
                ),
        ),
      ],
    );
  }
}
