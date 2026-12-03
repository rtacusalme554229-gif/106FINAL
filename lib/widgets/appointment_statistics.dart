import 'package:flutter/material.dart';

import '../models/appointment_model.dart';
import '../utils/app_colors.dart';

class AppointmentStatistics extends StatelessWidget {
  final List<AppointmentModel> appointments;
  final bool showRevenue;

  const AppointmentStatistics({
    super.key,
    required this.appointments,
    this.showRevenue = false,
  });

  int _count(String status) {
    return appointments
        .where((appointment) => appointment.status == status)
        .length;
  }

  double get _revenue {
    return appointments
        .where((appointment) => appointment.status == 'completed')
        .fold<double>(0, (total, appointment) => total + appointment.price);
  }

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 10),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 145,
          children: [
            _statCard(
              title: 'Total Appointments',
              value: appointments.length,
              icon: Icons.calendar_month,
              color: AppColors.primary,
            ),
            _statCard(
              title: 'Pending',
              value: _count('pending'),
              icon: Icons.schedule,
              color: Colors.orange.shade800,
            ),
            _statCard(
              title: 'Approved',
              value: _count('approved'),
              icon: Icons.event_available,
              color: AppColors.primary,
            ),
            _statCard(
              title: 'Completed',
              value: _count('completed'),
              icon: Icons.check_circle_outline,
              color: Colors.blue.shade700,
            ),
            _statCard(
              title: 'Rejected',
              value: _count('rejected'),
              icon: Icons.cancel_outlined,
              color: Colors.red.shade700,
            ),
            _statCard(
              title: 'Cancelled',
              value: _count('cancelled'),
              icon: Icons.event_busy,
              color: Colors.grey.shade700,
            ),
          ],
        ),

        if (showRevenue) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Estimated Revenue',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  '₱${_revenue.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Based on completed appointments',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
