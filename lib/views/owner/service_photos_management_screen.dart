import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controllers/service_photo_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/service_image.dart';
import 'service_photo_screen.dart';

class ServicePhotosManagementScreen extends StatefulWidget {
  final String shopId;

  const ServicePhotosManagementScreen({super.key, required this.shopId});

  @override
  State<ServicePhotosManagementScreen> createState() =>
      _ServicePhotosManagementScreenState();
}

class _ServicePhotosManagementScreenState
    extends State<ServicePhotosManagementScreen> {
  final _controller = ServicePhotoController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _servicesStream;

  @override
  void initState() {
    super.initState();
    _servicesStream = _controller.watchServices(widget.shopId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Manage Service Photos')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _servicesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load services.'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final services = snapshot.data!.docs;

                if (services.isEmpty) {
                  return const Center(child: Text('No services available.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: services.length,
                  itemBuilder: (context, index) {
                    final document = services[index];
                    final service = document.data();

                    final name = (service['name'] ?? 'Service').toString();

                    final imageUrl = (service['imageUrl'] ?? '').toString();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ServiceImage(imageUrl: imageUrl, size: 56),
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          imageUrl.isEmpty ? 'No photo' : 'Photo available',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ServicePhotoScreen(
                                shopId: widget.shopId,
                                serviceId: document.id,
                                serviceName: name,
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
