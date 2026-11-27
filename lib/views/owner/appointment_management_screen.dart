import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/booking_reservation.dart';

class AppointmentManagementScreen extends StatefulWidget {
  final String shopId;

  const AppointmentManagementScreen({
    super.key,
    required this.shopId,
  });

  @override
  State<AppointmentManagementScreen> createState() =>
      _AppointmentManagementScreenState();
}

class _AppointmentManagementScreenState
    extends State<AppointmentManagementScreen> {
  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  String? _processingId;
  String _filter = 'All';

  late final Stream<QuerySnapshot<Map<String, dynamic>>>
      _appointmentsStream;

  @override
  void initState() {
    super.initState();

    _appointmentsStream = _db
        .collection('appointments')
        .where('shopId', isEqualTo: widget.shopId)
        .snapshots();
  }

  String _date(DateTime date) {
    final hour = date.hour % 12 == 0
        ? 12
        : date.hour % 12;

    final minute =
        date.minute.toString().padLeft(2, '0');

    final period =
        date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day}/${date.month}/${date.year} '
        '$hour:$minute $period';
  }

  DocumentReference<Map<String, dynamic>>
      _reservationReference(
    AppointmentModel appointment,
  ) {
    return _db
        .collection('barbershops')
        .doc(appointment.shopId)
        .collection('bookingDays')
        .doc(
          BookingReservation.dayDocumentId(
            barberId: appointment.barberId,
            date: appointment.appointmentDateTime,
          ),
        );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.primary;

      case 'rejected':
        return Colors.red;

      case 'pending':
        return Colors.orange.shade800;

      case 'completed':
        return Colors.blue;

      case 'cancelled':
        return Colors.grey;

      default:
        return Colors.grey;
    }
  }

  Future<void> _changeAppointmentStatus({
    required String appointmentId,
    required String newStatus,
  }) async {
    if (newStatus != 'approved' &&
        newStatus != 'rejected') {
      throw Exception('Invalid appointment status.');
    }

    final appointmentRef = _db
        .collection('appointments')
        .doc(appointmentId);

    await _db.runTransaction((transaction) async {
      final appointmentSnapshot =
          await transaction.get(appointmentRef);

      if (!appointmentSnapshot.exists) {
        throw Exception(
          'This appointment no longer exists.',
        );
      }

      final appointment =
          AppointmentModel.fromFirestore(
        appointmentSnapshot,
      );

      if (appointment.shopId != widget.shopId) {
        throw Exception(
          'This appointment belongs to another shop.',
        );
      }

      if (appointment.status != 'pending') {
        throw Exception(
          'Only pending appointments can be '
          'approved or rejected.',
        );
      }

      // Approved appointments keep their reservations.
      if (newStatus == 'approved') {
        transaction.update(appointmentRef, {
          'status': 'approved',
        });

        return;
      }

      if (!appointment.hasReservation) {
        throw Exception(
          'This appointment has no reservation data.',
        );
      }

      final reservationRef =
          _reservationReference(appointment);

      final reservationSnapshot =
          await transaction.get(reservationRef);

      if (!reservationSnapshot.exists) {
        throw Exception(
          'The reservation record was not found.',
        );
      }

      final reservationData =
          reservationSnapshot.data();

      if (reservationData?['ready'] != true) {
        throw Exception(
          'The reservation day is not ready.',
        );
      }

      final rawSlots = reservationData?['slots'];

      if (rawSlots is! Map) {
        throw Exception(
          'Invalid reservation data.',
        );
      }

      final existingSlots =
          Map<String, dynamic>.from(rawSlots);

      final updatedSlots =
          BookingReservation.releaseSlots(
        existingSlots: existingSlots,
        reservedSlots: appointment.reservedSlotIds,
        appointmentId: appointment.id,
      );

      // Release the rejected appointment's slots.
      transaction.update(reservationRef, {
        'lastAppointmentId': appointment.id,
        'slots': updatedSlots,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Reject the appointment atomically.
      transaction.update(appointmentRef, {
        'status': 'rejected',
      });
    });
  }

  Future<void> _updateStatus(
    AppointmentModel appointment,
    String newStatus,
  ) async {
    if (_processingId != null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          newStatus == 'approved'
              ? 'Approve Appointment?'
              : 'Reject Appointment?',
        ),
        content: Text(
          newStatus == 'approved'
              ? 'Approve the appointment for '
                  '${appointment.serviceName}?\n\n'
                  'The reserved time will remain occupied.'
              : 'Reject the appointment for '
                  '${appointment.serviceName}?\n\n'
                  'Its reserved time will become '
                  'available for other customers.',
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
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true ||
        !mounted ||
        _processingId != null) {
      return;
    }

    setState(() {
      _processingId = appointment.id;
    });

    try {
      await _changeAppointmentStatus(
        appointmentId: appointment.id,
        newStatus: newStatus,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'approved'
                ? 'Appointment approved. '
                    'The time remains reserved.'
                : 'Appointment rejected. '
                    'The reserved time is now available.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update appointment: '
            '${error.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingId = null;
        });
      }
    }
  }

  Widget _appointmentCard(
    AppointmentModel appointment,
  ) {
    final pending = appointment.status == 'pending';
    final busy = _processingId != null;

    final endTime =
        appointment.calculatedEndDateTime;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    appointment.serviceName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Text(
                  appointment.status.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor(
                      appointment.status,
                    ),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              'Barber: ${appointment.barberName}',
            ),

            const SizedBox(height: 6),

            Text(
              'Schedule: '
              '${_date(appointment.appointmentDateTime)}',
            ),

            if (appointment.durationMinutes != null) ...[
              const SizedBox(height: 6),
              Text(
                'Duration: '
                '${appointment.durationMinutes} minutes',
              ),
            ],

            if (endTime != null) ...[
              const SizedBox(height: 6),
              Text(
                'Ends: ${_date(endTime)}',
              ),
            ],

            const SizedBox(height: 6),

            Text(
              'Price: '
              '₱${appointment.price.toStringAsFixed(0)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Customer ID: ${appointment.customerId}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),

            if (_processingId == appointment.id) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(
                color: AppColors.primary,
              ),
            ],

            if (pending) ...[
              const Divider(height: 28),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: busy
                          ? null
                          : () => _updateStatus(
                                appointment,
                                'approved',
                              ),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () => _updateStatus(
                                appointment,
                                'rejected',
                              ),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
        title: const Text('Manage Appointments'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              key: ValueKey(_filter),
              initialValue: _filter,
              decoration: const InputDecoration(
                labelText: 'Filter Appointments',
                border: OutlineInputBorder(),
              ),
              items: [
                'All',
                'Pending',
                'Approved',
                'Rejected',
                'Cancelled',
                'Completed',
              ].map((status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _filter = value;
                  });
                }
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: _appointmentsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(20),
                      child: Text(
                        'Unable to load appointments:\n'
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

                final appointments =
                    snapshot.data!.docs
                        .map(
                          AppointmentModel.fromFirestore,
                        )
                        .where((appointment) {
                  return _filter == 'All' ||
                      appointment.status ==
                          _filter.toLowerCase();
                }).toList();

                appointments.sort(
                  (a, b) => a.appointmentDateTime
                      .compareTo(b.appointmentDateTime),
                );

                if (appointments.isEmpty) {
                  return const Center(
                    child: Text(
                      'No appointments found.',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    return _appointmentCard(
                      appointments[index],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}