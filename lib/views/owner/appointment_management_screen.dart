import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/booking_reservation.dart';

class AppointmentManagementScreen extends StatefulWidget {
  final String shopId;

  const AppointmentManagementScreen({super.key, required this.shopId});

  @override
  State<AppointmentManagementScreen> createState() =>
      _AppointmentManagementScreenState();
}

class _AppointmentManagementScreenState
    extends State<AppointmentManagementScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? _processingId;
  String _filter = 'All';

  Timer? _refreshTimer;

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _appointmentsStream;

  static const _filters = [
    'All',
    'Pending',
    'Approved',
    'Completed',
    'Rejected',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();

    _appointmentsStream = _db
        .collection('appointments')
        .where('shopId', isEqualTo: widget.shopId)
        .snapshots();

    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  String _date(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;

    final minute = date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day}/${date.month}/${date.year} '
        '$hour:$minute $period';
  }

  DocumentReference<Map<String, dynamic>> _reservationReference(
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
    return AppColors.statusColor(status);
  }

  Future<void> _changeAppointmentStatus({
    required String appointmentId,
    required String newStatus,
  }) async {
    if (!['approved', 'rejected', 'completed'].contains(newStatus)) {
      throw Exception('Invalid appointment status.');
    }

    final appointmentRef = _db.collection('appointments').doc(appointmentId);

    await _db.runTransaction((transaction) async {
      final appointmentSnapshot = await transaction.get(appointmentRef);

      if (!appointmentSnapshot.exists) {
        throw Exception('This appointment no longer exists.');
      }

      final appointment = AppointmentModel.fromFirestore(appointmentSnapshot);

      if (appointment.shopId != widget.shopId) {
        throw Exception('This appointment belongs to another shop.');
      }

      // COMPLETE APPOINTMENT

      if (newStatus == 'completed') {
        if (!appointment.isApproved) {
          throw Exception('Only approved appointments can be completed.');
        }

        if (!appointment.canComplete) {
          throw Exception(
            'The appointment must reach its scheduled '
            'end time before it can be completed.',
          );
        }

        transaction.update(appointmentRef, {'status': 'completed'});

        return;
      }

      // APPROVE OR REJECT PENDING APPOINTMENTS

      if (!appointment.isPending) {
        throw Exception(
          'Only pending appointments can be '
          'approved or rejected.',
        );
      }

      // PHASE 14D: PAYMENT VALIDATION

      if (newStatus == 'approved') {
        if (!appointment.isPaid) {
          throw Exception('Unpaid appointments must be rejected.');
        }

        final expectedFee = appointment.price < 50 ? appointment.price : 50.0;

        if (appointment.reservationFee != expectedFee || expectedFee <= 0) {
          throw Exception('Invalid simulated reservation deposit.');
        }

        transaction.update(appointmentRef, {'status': 'approved'});

        return;
      }

      // REJECT AND RELEASE RESERVED TIME SLOTS

      if (!appointment.hasReservation) {
        throw Exception('This appointment has no reservation data.');
      }

      final reservationRef = _reservationReference(appointment);

      final reservationSnapshot = await transaction.get(reservationRef);

      if (!reservationSnapshot.exists) {
        throw Exception('The reservation record was not found.');
      }

      final reservationData = reservationSnapshot.data();

      if (reservationData?['ready'] != true) {
        throw Exception('The reservation day is not ready.');
      }

      final rawSlots = reservationData?['slots'];

      if (rawSlots is! Map) {
        throw Exception('Invalid reservation data.');
      }

      final existingSlots = Map<String, dynamic>.from(rawSlots);

      final updatedSlots = BookingReservation.releaseSlots(
        existingSlots: existingSlots,
        reservedSlots: appointment.reservedSlotIds,
        appointmentId: appointment.id,
      );

      transaction.update(reservationRef, {
        'lastAppointmentId': appointment.id,
        'slots': updatedSlots,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(appointmentRef, {'status': 'rejected'});
    });
  }

  Future<void> _updateStatus(
    AppointmentModel appointment,
    String newStatus,
  ) async {
    if (_processingId != null) return;

    String title;
    String message;
    String successMessage;

    switch (newStatus) {
      case 'approved':
        title = 'Approve Appointment?';

        message =
            'Approve the appointment for '
            '${appointment.serviceName}?\n\n'
            'The simulated deposit is recorded. '
            'The reserved time will remain occupied.';

        successMessage = 'Appointment approved.';
        break;

      case 'rejected':
        title = 'Reject Appointment?';

        message =
            'Reject the appointment for '
            '${appointment.serviceName}?\n\n'
            'The reserved time will be released. '
            'No actual refund is required.';

        successMessage = 'Appointment rejected.';
        break;

      case 'completed':
        title = 'Complete Appointment?';

        message =
            'Confirm that the customer has received '
            'the scheduled service.\n\n'
            'This action cannot be undone.';

        successMessage = 'Appointment completed successfully.';
        break;

      default:
        return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || _processingId != null) {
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
          content: Text(successMessage),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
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

  Widget _detail(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text('$label: $value')),
        ],
      ),
    );
  }

  Widget _paymentRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _paymentDetails(AppointmentModel appointment) {
    final paid = appointment.isPaid;

    final color = paid ? AppColors.primary : AppColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: paid ? AppColors.lightGreen : const Color(0xFFFCE8E8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                paid ? Icons.check_circle_outline : Icons.error_outline,
                color: color,
                size: 21,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  paid
                      ? 'Simulated Payment Successful'
                      : 'No Simulated Payment Recorded',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _paymentRow(
            'Service price',
            '₱${appointment.price.toStringAsFixed(2)}',
          ),
          _paymentRow(
            'Simulated deposit',
            '₱${appointment.reservationFee.toStringAsFixed(2)}',
          ),
          _paymentRow(
            'Demo remaining balance',
            '₱${appointment.remainingBalance.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          Text(
            !paid && appointment.isPending
                ? 'Payment is required before approval. '
                      'Reject this unpaid appointment.'
                : 'Academic simulation only. '
                      'No actual money transferred.',
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _appointmentCard(AppointmentModel appointment) {
    final busy = _processingId != null;

    final processing = _processingId == appointment.id;

    final endTime = appointment.calculatedEndDateTime;

    final expectedFee = appointment.price < 50 ? appointment.price : 50.0;

    final validPayment =
        appointment.isPaid &&
        expectedFee > 0 &&
        appointment.reservationFee == expectedFee;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statusBackground(appointment.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    appointment.status.toUpperCase(),
                    style: TextStyle(
                      color: _statusColor(appointment.status),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            _detail(Icons.person_outline, 'Barber', appointment.barberName),

            _detail(
              Icons.calendar_month_outlined,
              'Schedule',
              _date(appointment.appointmentDateTime),
            ),

            if (appointment.durationMinutes != null)
              _detail(
                Icons.timer_outlined,
                'Duration',
                '${appointment.durationMinutes} minutes',
              ),

            if (endTime != null)
              _detail(Icons.schedule, 'End time', _date(endTime)),

            const SizedBox(height: 14),

            _paymentDetails(appointment),

            if (appointment.isPending) ...[
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () => _updateStatus(appointment, 'rejected'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: busy || !validPayment
                          ? null
                          : () => _updateStatus(appointment, 'approved'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              ),

              if (!validPayment) ...[
                const SizedBox(height: 8),
                const Text(
                  'Approval disabled: valid simulated '
                  'payment is required.',
                  style: TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ],
            ],

            if (appointment.isApproved) ...[
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: busy || !appointment.canComplete
                      ? null
                      : () => _updateStatus(appointment, 'completed'),
                  icon: const Icon(Icons.task_alt, size: 20),
                  label: const Text('Complete Appointment'),
                ),
              ),

              if (!appointment.canComplete)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Available after the scheduled end time.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],

            if (processing) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: _filters.map((filter) {
          final selected = _filter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.textDark,
              ),
              onSelected: (_) {
                setState(() => _filter = filter);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.event_note_outlined,
              size: 64,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 14),
            Text(
              _filter == 'All'
                  ? 'No appointments yet'
                  : 'No ${_filter.toLowerCase()} appointments',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Customer reservations will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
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
      appBar: AppBar(title: const Text('Manage Appointments')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                _filterBar(),

                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _appointmentsStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Unable to load appointments.'),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final appointments = snapshot.data!.docs
                          .map(AppointmentModel.fromFirestore)
                          .where(
                            (appointment) =>
                                _filter == 'All' ||
                                appointment.status == _filter.toLowerCase(),
                          )
                          .toList();

                      appointments.sort(
                        (a, b) => b.appointmentDateTime.compareTo(
                          a.appointmentDateTime,
                        ),
                      );

                      if (appointments.isEmpty) {
                        return _empty();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        itemCount: appointments.length,
                        itemBuilder: (context, index) {
                          return _appointmentCard(appointments[index]);
                        },
                      );
                    },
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
