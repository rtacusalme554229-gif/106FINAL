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

  late final Stream<List<AppointmentModel>> _bookingsStream;

  String _selectedFilter = 'All';
  String? _cancellingBookingId;

  final _filters = [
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
    _bookingsStream = _controller.getAppointments();
  }

  String _formatDate(DateTime date) =>
      MaterialLocalizations.of(context).formatMediumDate(date);

  String _formatTime(DateTime date) => BookingAvailability.formatTime(date);

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange.shade800;
      case 'approved':
        return AppColors.primary;
      case 'completed':
        return Colors.blue.shade700;
      case 'rejected':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Cancel pending appointments only.
  Future<void> _cancelBooking(AppointmentModel booking) async {
    if (_cancellingBookingId != null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
          'Are you sure you want to cancel this appointment? '
          'Your reserved time will become available again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() => _cancellingBookingId = booking.id);

    try {
      await _controller.cancelBooking(booking.id);
      _showMessage('Booking cancelled successfully.');
    } catch (error) {
      _showMessage('Unable to cancel booking: $error');
    } finally {
      if (mounted) setState(() => _cancellingBookingId = null);
    }
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _bookingCard(AppointmentModel booking) {
    final end = booking.calculatedEndDateTime;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.lightGreen,
                  child: Icon(
                    Icons.storefront_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    booking.shopName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: _statusBadge(booking.status),
            ),
            const Divider(height: 26),
            _detail(Icons.content_cut, booking.serviceName),
            _detail(Icons.person_outline, booking.barberName),
            _detail(
              Icons.calendar_month_outlined,
              _formatDate(booking.appointmentDateTime),
            ),
            _detail(
              Icons.schedule,
              '${_formatTime(booking.appointmentDateTime)}'
              '${end == null ? '' : ' – ${_formatTime(end)}'}',
            ),
            if (booking.durationMinutes != null)
              _detail(
                Icons.timer_outlined,
                '${booking.durationMinutes} minutes',
              ),
            const Divider(height: 24),
            Text(
              '₱${booking.price.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (booking.status == 'pending') ...[
              const SizedBox(height: 14),
              const Text(
                'Waiting for approval.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _cancellingBookingId != null
                    ? null
                    : () => _cancelBooking(booking),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(
                  _cancellingBookingId == booking.id
                      ? 'Cancelling...'
                      : 'Cancel Booking',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterSection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _filters.map((filter) {
        final selected = filter == _selectedFilter;

        return ChoiceChip(
          label: Text(filter),
          selected: selected,
          showCheckmark: false,
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
          onSelected: (_) => setState(() => _selectedFilter = filter),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: StreamBuilder<List<AppointmentModel>>(
              stream: _bookingsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load appointments.'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allBookings = snapshot.data!;

                final bookings =
                    allBookings.where((booking) {
                      return _selectedFilter == 'All' ||
                          booking.status == _selectedFilter.toLowerCase();
                    }).toList()..sort(
                      (a, b) => b.appointmentDateTime.compareTo(
                        a.appointmentDateTime,
                      ),
                    );

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: bookings.isEmpty ? 2 : bookings.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your Appointments',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${allBookings.length} total appointments',
                                  style: const TextStyle(
                                    color: AppColors.lightGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _filterSection(),
                          const SizedBox(height: 20),
                        ],
                      );
                    }

                    if (bookings.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.event_busy_outlined,
                              size: 60,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 16),
                            Text('No appointments found.'),
                          ],
                        ),
                      );
                    }

                    return _bookingCard(bookings[index - 1]);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
