import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/appointment_statistics.dart';

class AppointmentReportScreen extends StatefulWidget {
  final String shopId;

  const AppointmentReportScreen({super.key, required this.shopId});

  @override
  State<AppointmentReportScreen> createState() =>
      _AppointmentReportScreenState();
}

class _AppointmentReportScreenState extends State<AppointmentReportScreen> {
  DateTimeRange? _dateRange;

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _appointmentsStream;

  @override
  void initState() {
    super.initState();

    _appointmentsStream = FirebaseFirestore.instance
        .collection('appointments')
        .where('shopId', isEqualTo: widget.shopId)
        .snapshots();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();

    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _dateRange,
    );

    if (selected != null && mounted) {
      setState(() {
        _dateRange = selected;
      });
    }
  }

  bool _matchesDateRange(AppointmentModel appointment) {
    if (_dateRange == null) return true;

    final start = _dateRange!.start;

    final end = DateTime(
      _dateRange!.end.year,
      _dateRange!.end.month,
      _dateRange!.end.day + 1,
    );

    final date = appointment.appointmentDateTime;

    return !date.isBefore(start) && date.isBefore(end);
  }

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

  Widget _reportCard(AppointmentModel appointment) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    appointment.serviceName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Text(
                  appointment.status.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor(appointment.status),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Barber: ${appointment.barberName}'),
            const SizedBox(height: 6),
            Text(
              '${_formatDate(appointment.appointmentDateTime)}'
              ' • ${_formatTime(appointment.appointmentDateTime)}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const Divider(height: 24),
            Text(
              '₱${appointment.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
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
        title: const Text('Appointment Reports'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _appointmentsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load reports:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final appointments = snapshot.data!.docs
              .map(AppointmentModel.fromFirestore)
              .where(_matchesDateRange)
              .toList();

          appointments.sort(
            (a, b) => b.appointmentDateTime.compareTo(a.appointmentDateTime),
          );

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Appointment Overview',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'View your barbershop appointment records.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),

              // DATE RANGE FILTER
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Report Period',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _dateRange == null
                            ? 'All Time'
                            : '${_formatDate(_dateRange!.start)}'
                                  ' - ${_formatDate(_dateRange!.end)}',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _selectDateRange,
                              icon: const Icon(Icons.date_range),
                              label: const Text('Select Dates'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          TextButton(
                            onPressed: _dateRange == null
                                ? null
                                : () {
                                    setState(() {
                                      _dateRange = null;
                                    });
                                  },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              AppointmentStatistics(
                appointments: appointments,
                showRevenue: true,
              ),

              const SizedBox(height: 25),

              Text(
                'Appointment Records (${appointments.length})',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 15),

              if (appointments.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_busy_outlined,
                        size: 50,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No appointments found for this period.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ...appointments.map(_reportCard),
            ],
          );
        },
      ),
    );
  }
}
