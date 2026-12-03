import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controllers/barber_photo_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/barber_avatar.dart';
import 'barber_photo_screen.dart';

class BarberPhotosManagementScreen extends StatefulWidget {
  final String shopId;

  const BarberPhotosManagementScreen({super.key, required this.shopId});

  @override
  State<BarberPhotosManagementScreen> createState() =>
      _BarberPhotosManagementScreenState();
}

class _BarberPhotosManagementScreenState
    extends State<BarberPhotosManagementScreen> {
  final _controller = BarberPhotoController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _barbersStream;

  @override
  void initState() {
    super.initState();

    _barbersStream = _controller.watchBarbers(widget.shopId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Manage Barber Photos')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _barbersStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load barbers.'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final barbers = snapshot.data!.docs;

                if (barbers.isEmpty) {
                  return const Center(child: Text('No barbers available yet.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: barbers.length,
                  itemBuilder: (context, index) {
                    final document = barbers[index];
                    final barber = document.data();

                    final name = (barber['name'] ?? 'Unnamed Barber')
                        .toString();

                    final imageUrl = (barber['imageUrl'] ?? '').toString();

                    final active = barber['isActive'] == true;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: BarberAvatar(imageUrl: imageUrl),
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${active ? 'Active' : 'Inactive'}'
                          ' • '
                          '${imageUrl.isEmpty ? 'No photo' : 'Photo available'}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BarberPhotoScreen(
                                shopId: widget.shopId,
                                barberId: document.id,
                                barberName: name,
                                imageUrl: imageUrl,
                              ),
                            ),
                          );
                        },
                      ),
                    );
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
