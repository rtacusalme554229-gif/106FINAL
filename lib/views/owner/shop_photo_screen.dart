import 'package:flutter/material.dart';

import '../../controllers/shop_photo_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/photo_picker.dart';

class ShopPhotoScreen extends StatefulWidget {
  final String shopId;
  final String imageUrl;

  const ShopPhotoScreen({super.key, required this.shopId, this.imageUrl = ''});

  @override
  State<ShopPhotoScreen> createState() => _ShopPhotoScreenState();
}

class _ShopPhotoScreenState extends State<ShopPhotoScreen> {
  final _controller = ShopPhotoController();

  late String _imageUrl;

  bool _isSaving = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _imageUrl = widget.imageUrl;
  }

  // SAVE SHOP PHOTO

  Future<void> _savePhoto() async {
    if (_isSaving || _isUploading) return;

    if (_imageUrl == widget.imageUrl) return;

    setState(() => _isSaving = true);

    try {
      await _controller.updateShopPhoto(
        shopId: widget.shopId,
        imageUrl: _imageUrl,
      );

      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Shop photo updated successfully.')),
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

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    final hasChanges = _imageUrl != widget.imageUrl;
    final isBusy = _isSaving || _isUploading;

    return PopScope(
      canPop: !isBusy,
      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(title: const Text('Manage Shop Photo')),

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
                    const Text(
                      'Barbershop Cover Photo',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Show customers what your barbershop looks like.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: 24),

                    // PHOTO PICKER
                    AbsorbPointer(
                      absorbing: isBusy,
                      child: PhotoPicker(
                        imageUrl: _imageUrl,

                        onChanged: (url) {
                          if (!mounted) return;

                          setState(() => _imageUrl = url);
                        },

                        onBusyChanged: (busy) {
                          if (!mounted) return;

                          setState(() => _isUploading = busy);
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // SAVE BUTTON
                    ElevatedButton.icon(
                      onPressed: isBusy || !hasChanges ? null : _savePhoto,

                      icon: isBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),

                      label: Text(
                        _isUploading
                            ? 'Uploading...'
                            : _isSaving
                            ? 'Saving...'
                            : 'Save Changes',
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Your photo will be visible to customers '
                      'browsing Trimly.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
