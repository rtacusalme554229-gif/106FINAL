import 'package:flutter/material.dart';

import '../../controllers/booking_controller.dart';
import '../../models/appointment_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/booking_availability.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final _controller = BookingController();

  late final Stream<List<AppointmentModel>> _appointments;

  String _filter = 'all';

  final Set<String> _processing = {};

  static const _filters = [
    'all',
    'pending',
    'approved',
    'completed',
    'rejected',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _appointments = _controller.getAppointments();
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }

  String _date(DateTime date) {
    return MaterialLocalizations.of(context).formatFullDate(date);
  }

  String _time(DateTime date) {
    return BookingAvailability.formatTime(date);
  }

  Future<void> _cancel(AppointmentModel appointment) async {
    if (_processing.contains(appointment.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel appointment?'),
        content: const Text(
          'Your reserved time will become available '
          'to other customers. No actual money was '
          'transferred through the simulated payment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() => _processing.add(appointment.id));

    try {
      await _controller.cancelBooking(appointment.id);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Appointment cancelled.')));
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processing.remove(appointment.id));
      }
    }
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
              label: Text(_capitalize(filter)),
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

  Widget _status(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.statusBackground(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _capitalize(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.statusColor(status),
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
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

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: paid ? AppColors.lightGreen : AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                paid ? Icons.check_circle_outline : Icons.info_outline,
                color: paid ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  paid
                      ? 'Simulated Payment Successful'
                      : 'No Simulated Payment Recorded',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: paid ? AppColors.primary : AppColors.textSecondary,
                  ),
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
            appointment.isCancelled || appointment.isRejected
                ? 'Booking ended. No real refund is required.'
                : 'Demo payment only. No real money transferred.',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _appointmentCard(AppointmentModel appointment) {
    final end = appointment.calculatedEndDateTime;
    final processing = _processing.contains(appointment.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    appointment.shopName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _status(appointment.status),
              ],
            ),
            const SizedBox(height: 12),
            _detail(Icons.content_cut, appointment.serviceName),
            _detail(Icons.person_outline, appointment.barberName),
            _detail(
              Icons.calendar_month_outlined,
              _date(appointment.appointmentDateTime),
            ),
            _detail(
              Icons.schedule,
              end == null
                  ? _time(appointment.appointmentDateTime)
                  : '${_time(appointment.appointmentDateTime)}'
                        ' – ${_time(end)}',
            ),
            if (appointment.durationMinutes != null)
              _detail(
                Icons.timer_outlined,
                '${appointment.durationMinutes} minutes',
              ),
            const SizedBox(height: 14),
            _paymentDetails(appointment),
            if (appointment.isPending) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: processing ? null : () => _cancel(appointment),
                icon: processing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cancel_outlined),
                label: Text(
                  processing ? 'Cancelling...' : 'Cancel Appointment',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                ),
              ),
            ],
          ],
        ),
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
              size: 65,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              _filter == 'all'
                  ? 'No appointments yet'
                  : 'No ${_capitalize(_filter)} appointments',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Your appointments will appear here.',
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
      appBar: AppBar(title: const Text('My Bookings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                _filterBar(),
                Expanded(
                  child: StreamBuilder<List<AppointmentModel>>(
                    stream: _appointments,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Unable to load appointments.'),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final appointments = snapshot.data!
                          .where(
                            (appointment) =>
                                _filter == 'all' ||
                                appointment.status == _filter,
                          )
                          .toList();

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
