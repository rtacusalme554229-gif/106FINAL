import 'package:flutter/material.dart';

import '../../controllers/service_photo_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/photo_picker.dart';

class ServicePhotoScreen extends StatefulWidget {
  final String shopId;
  final String serviceId;
  final String serviceName;
  final String imageUrl;

  const ServicePhotoScreen({
    super.key,
    required this.shopId,
    required this.serviceId,
    required this.serviceName,
    this.imageUrl = '',
  });

  @override
  State<ServicePhotoScreen> createState() => _ServicePhotoScreenState();
}

class _ServicePhotoScreenState extends State<ServicePhotoScreen> {
  final _controller = ServicePhotoController();

  late String _imageUrl;

  bool _isSaving = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _imageUrl = widget.imageUrl;
  }

  Future<void> _savePhoto() async {
    if (_isSaving || _isUploading) return;

    setState(() => _isSaving = true);

    try {
      await _controller.updateServicePhoto(
        shopId: widget.shopId,
        serviceId: widget.serviceId,
        imageUrl: _imageUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service photo updated successfully!')),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasChanges = _imageUrl != widget.imageUrl;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Manage Service Photo')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.serviceName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Upload a photo that represents this '
                    'haircut or barbershop service.',
                  ),

                  const SizedBox(height: 24),

                  AbsorbPointer(
                    absorbing: _isSaving,
                    child: PhotoPicker(
                      imageUrl: _imageUrl,
                      onChanged: (url) {
                        setState(() => _imageUrl = url);
                      },
                      onBusyChanged: (busy) {
                        if (mounted) {
                          setState(() => _isUploading = busy);
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: _isSaving || _isUploading || !hasChanges
                        ? null
                        : _savePhoto,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _isUploading
                          ? 'Uploading...'
                          : _isSaving
                          ? 'Saving...'
                          : 'Save Changes',
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'This photo will be visible to customers. '
                    'Only upload images you have permission to use.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
