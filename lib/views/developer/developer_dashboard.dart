
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../controllers/developer_controller.dart';
import '../../utils/app_colors.dart';

class DeveloperDashboard extends StatefulWidget {
  const DeveloperDashboard({super.key});

  @override
  State<DeveloperDashboard> createState() =>
      _DeveloperDashboardState();
}

class _DeveloperDashboardState
    extends State<DeveloperDashboard> {
  final DeveloperController _controller =
      DeveloperController();

  String _filter = 'pending';
  String? _processingId;

  Future<void> _reviewShop(
    String shopId,
    String shopName,
    bool approve,
  ) async {
    final action = approve ? 'approve' : 'reject';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          approve ? 'Approve Barbershop?' : 'Reject Barbershop?',
        ),
        content: Text(
          'Are you sure you want to $action "$shopName"?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: Text(approve ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _processingId = shopId);

    try {
      if (approve) {
        await _controller.approveShop(shopId);
      } else {
        await _controller.rejectShop(shopId);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'Barbershop approved successfully!'
                : 'Barbershop rejected.',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Developer Dashboard'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
        actions: [
          IconButton(
            tooltip: 'Log Out',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: _controller.watchShops(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load barbershops.'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final allShops = snapshot.data!.docs;
          final filtered = allShops.where((doc) {
            if (_filter == 'all') return true;

            return doc.data()['approvalStatus'] == _filter;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    for (final filter in [
                      'pending',
                      'approved',
                      'rejected',
                      'all',
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                          ),
                          child: ChoiceChip(
                            label: Text(
                              filter.toUpperCase(),
                              style: const TextStyle(fontSize: 10),
                            ),
                            selected: _filter == filter,
                            onSelected: (_) {
                              setState(() => _filter = filter);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No $_filter barbershops found.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final doc = filtered[index];
                          final data = doc.data();
                          final status =
                              data['approvalStatus'] ?? 'pending';
                          final shopName =
                              data['shopName'] ?? 'Unnamed Shop';

                          return Card(
                            margin: const EdgeInsets.only(
                              bottom: 16,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    shopName,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Location: ${data['location'] ?? ''}',
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Contact: ${data['contactNumber'] ?? ''}',
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Description: ${data['description'] ?? ''}',
                                  ),
                                  const SizedBox(height: 12),
                                  Chip(
                                    label: Text(
                                      status.toString().toUpperCase(),
                                    ),
                                  ),
                                  if (status == 'pending') ...[
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed:
                                                _processingId != null
                                                    ? null
                                                    : () => _reviewShop(
                                                          doc.id,
                                                          shopName,
                                                          true,
                                                        ),
                                            style:
                                                ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              foregroundColor:
                                                  Colors.white,
                                            ),
                                            child: const Text('Approve'),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed:
                                                _processingId != null
                                                    ? null
                                                    : () => _reviewShop(
                                                          doc.id,
                                                          shopName,
                                                          false,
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
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
