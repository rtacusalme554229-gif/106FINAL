import 'package:flutter/material.dart';

import '../../controllers/barber_photo_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/photo_picker.dart';

class BarberPhotoScreen extends StatefulWidget {
  final String shopId;
  final String barberId;
  final String barberName;
  final String imageUrl;

  const BarberPhotoScreen({
    super.key,
    required this.shopId,
    required this.barberId,
    required this.barberName,
    this.imageUrl = '',
  });

  @override
  State<BarberPhotoScreen> createState() => _BarberPhotoScreenState();
}

class _BarberPhotoScreenState extends State<BarberPhotoScreen> {
  final _controller = BarberPhotoController();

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
      await _controller.updateBarberPhoto(
        shopId: widget.shopId,
        barberId: widget.barberId,
        imageUrl: _imageUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barber photo saved successfully!')),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasChanges = _imageUrl != widget.imageUrl;
    final busy = _isSaving || _isUploading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Manage Barber Photo')),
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
                    widget.barberName,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add a profile photo so customers can recognize their barber.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  AbsorbPointer(
                    absorbing: _isSaving,
                    child: PhotoPicker(
                      imageUrl: _imageUrl,
                      onChanged: (url) {
                        setState(() => _imageUrl = url);
                      },
                      onBusyChanged: (value) {
                        setState(() => _isUploading = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: busy || !hasChanges ? null : _savePhoto,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _isSaving
                          ? 'Saving...'
                          : _isUploading
                          ? 'Uploading...'
                          : 'Save Changes',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Use a photo with the barber’s permission.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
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
