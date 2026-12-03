import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../controllers/developer_controller.dart';
import '../../utils/app_colors.dart';

class DeveloperDashboard extends StatefulWidget {
  const DeveloperDashboard({super.key});

  @override
  State<DeveloperDashboard> createState() => _DeveloperDashboardState();
}

class _DeveloperDashboardState extends State<DeveloperDashboard> {
  final _controller = DeveloperController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _shopsStream;

  String _filter = 'pending';
  String? _processingId;

  @override
  void initState() {
    super.initState();
    _shopsStream = _controller.watchShops();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Review barbershop registrations.
  Future<void> _reviewShop(String shopId, String shopName, bool approve) async {
    if (_processingId != null) return;

    final action = approve ? 'approve' : 'reject';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(approve ? 'Approve Barbershop?' : 'Reject Barbershop?'),
        content: Text('Are you sure you want to $action "$shopName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(approve ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _processingId != null) {
      return;
    }

    setState(() => _processingId = shopId);

    try {
      if (approve) {
        await _controller.approveShop(shopId);
      } else {
        await _controller.rejectShop(shopId);
      }

      _showMessage(
        approve ? 'Barbershop approved successfully!' : 'Barbershop rejected.',
      );
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _processingId = null);
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.primary;
      case 'rejected':
        return Colors.red.shade700;
      default:
        return Colors.orange.shade800;
    }
  }

  Widget _countItem(String label, int count) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.lightGreen, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overview(List<QueryDocumentSnapshot<Map<String, dynamic>>> shops) {
    int count(String status) =>
        shops.where((doc) => doc.data()['approvalStatus'] == status).length;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.admin_panel_settings_outlined,
            color: Colors.white,
            size: 36,
          ),
          const SizedBox(height: 16),
          const Text(
            'DEVELOPER WORKSPACE',
            style: TextStyle(
              color: AppColors.lightGreen,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Barbershop Registrations',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${shops.length} total registered barbershops',
            style: const TextStyle(color: AppColors.lightGreen),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _countItem('Pending', count('pending')),
              _countItem('Approved', count('approved')),
              _countItem('Rejected', count('rejected')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ['pending', 'approved', 'rejected', 'all'].map((filter) {
        final selected = _filter == filter;

        return ChoiceChip(
          label: Text(filter[0].toUpperCase() + filter.substring(1)),
          selected: selected,
          showCheckmark: false,
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: selected ? Colors.white : AppColors.textDark,
          ),
          onSelected: (_) => setState(() => _filter = filter),
        );
      }).toList(),
    );
  }

  Widget _shopCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final name = '${data['shopName'] ?? 'Unnamed Shop'}';
    final status = '${data['approvalStatus'] ?? 'pending'}';
    final color = _statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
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
                    name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                backgroundColor: color.withValues(alpha: 0.10),
                label: Text(
                  status.toUpperCase(),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const Divider(height: 24),

            Text('Location: ${data['location'] ?? ''}'),
            const SizedBox(height: 8),

            Text('Contact: ${data['contactNumber'] ?? ''}'),
            const SizedBox(height: 8),

            Text('Description: ${data['description'] ?? ''}'),

            if (status == 'pending') ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _processingId != null
                          ? null
                          : () => _reviewShop(doc.id, name, true),
                      child: Text(
                        _processingId == doc.id ? 'Processing...' : 'Approve',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _processingId != null
                          ? null
                          : () => _reviewShop(doc.id, name, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                      ),
                      child: const Text('Reject'),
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
        title: const Text('Developer Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Log Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _shopsStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Unable to load barbershops.'));
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final shops = snapshot.data!.docs;

            final filtered = shops.where((doc) {
              return _filter == 'all' ||
                  doc.data()['approvalStatus'] == _filter;
            }).toList();

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: filtered.isEmpty ? 2 : filtered.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _overview(shops),
                          const SizedBox(height: 24),
                          const Text(
                            'Review Registrations',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _filters(),
                          const SizedBox(height: 20),
                        ],
                      );
                    }

                    if (filtered.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.storefront_outlined,
                              color: AppColors.primary,
                              size: 56,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              _filter == 'all'
                                  ? 'No barbershops found.'
                                  : 'No $_filter barbershops found.',
                            ),
                          ],
                        ),
                      );
                    }

                    return _shopCard(filtered[index - 1]);
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
