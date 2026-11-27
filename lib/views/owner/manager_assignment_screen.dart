
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

class ManagerAssignmentScreen extends StatefulWidget {
  const ManagerAssignmentScreen({super.key});

  @override
  State<ManagerAssignmentScreen> createState() =>
      _ManagerAssignmentScreenState();
}

class _ManagerAssignmentScreenState
    extends State<ManagerAssignmentScreen> {
  final _uidController = TextEditingController();
  final _db = FirebaseFirestore.instance;
  bool _saving = false;

  String get _shopId =>
      FirebaseAuth.instance.currentUser!.uid;

  @override
  void dispose() {
    _uidController.dispose();
    super.dispose();
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> _assign() async {
    final uid = _uidController.text.trim();

    if (uid.isEmpty) {
      _message('Enter the manager account UID.');
      return;
    }

    if (uid == _shopId) {
      _message('The owner cannot be assigned as manager.');
      return;
    }

    setState(() => _saving = true);

    try {
      await _db.collection('managerAssignments').doc(uid).set({
        'managerId': uid,
        'shopId': _shopId,
        'ownerId': _shopId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _uidController.clear();
      _message('Manager assigned successfully!');
    } catch (error) {
      _message(
        'Assignment failed. Verify the UID belongs to '
        'an existing customer account. $error',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove(String uid) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Manager?'),
        content: const Text(
          'This account will lose shop management access.',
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
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _db.collection('managerAssignments').doc(uid).delete();
      _message('Manager removed.');
    } catch (error) {
      _message('Unable to remove manager: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Shop Managers'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Assign a Shop Manager',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Enter the UID of an existing Trimly customer '
            'account. During development, find this UID '
            'under Firebase Authentication > Users.',
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _uidController,
            decoration: const InputDecoration(
              labelText: 'Manager User ID (UID)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person_add_alt_1),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _saving ? null : _assign,
            icon: const Icon(Icons.person_add),
            label: Text(
              _saving ? 'Assigning...' : 'Assign Manager',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Assigned Managers',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _db
                .collection('managerAssignments')
                .where('ownerId', isEqualTo: _shopId)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(
                  'Unable to load managers: ${snapshot.error}',
                );
              }

              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final managers = snapshot.data!.docs;

              if (managers.isEmpty) {
                return const Text('No managers assigned yet.');
              }

              return Column(
                children: managers.map((doc) {
                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.lightGreen,
                        child: Icon(
                          Icons.manage_accounts,
                          color: AppColors.primary,
                        ),
                      ),
                      title: const Text('Shop Manager'),
                      subtitle: SelectableText(doc.id),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _remove(doc.id),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
