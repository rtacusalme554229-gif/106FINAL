import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/image_upload_controller.dart';
import '../utils/app_colors.dart';

class PhotoPicker extends StatefulWidget {
  final String imageUrl;
  final ValueChanged<String> onChanged;
  final ValueChanged<bool>? onBusyChanged;

  const PhotoPicker({
    super.key,
    this.imageUrl = '',
    required this.onChanged,
    this.onBusyChanged,
  });

  @override
  State<PhotoPicker> createState() => _PhotoPickerState();
}

class _PhotoPickerState extends State<PhotoPicker> {
  final _controller = ImageUploadController();

  XFile? _selectedImage;
  bool _isUploading = false;

  Future<void> _pickAndUpload() async {
    if (_isUploading) return;

    setState(() => _isUploading = true);
    widget.onBusyChanged?.call(true);

    try {
      final image = await _controller.pickImage();

      if (image == null || !mounted) return;

      setState(() => _selectedImage = image);

      final url = await _controller.uploadImage(image);

      if (!mounted) return;

      widget.onChanged(url);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo uploaded. Save your changes to apply it.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _selectedImage = null;
        });

        widget.onBusyChanged?.call(false);
      }
    }
  }

  Widget _placeholder() {
    return const Center(
      child: Icon(
        Icons.add_photo_alternate_outlined,
        size: 50,
        color: AppColors.primary,
      ),
    );
  }

  Widget _preview() {
    if (_selectedImage != null) {
      return Image.file(File(_selectedImage!.path), fit: BoxFit.cover);
    }

    if (widget.imageUrl.isNotEmpty) {
      return Image.network(
        widget.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, error, stackTrace) => _placeholder(),
      );
    }

    return _placeholder();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 180,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _preview(),
              if (_isUploading)
                Container(
                  color: Colors.black45,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isUploading ? null : _pickAndUpload,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(
            _isUploading
                ? 'Processing photo...'
                : widget.imageUrl.isEmpty
                ? 'Upload Photo'
                : 'Change Photo',
          ),
        ),
        if (widget.imageUrl.isNotEmpty)
          TextButton.icon(
            onPressed: _isUploading ? null : () => widget.onChanged(''),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remove Photo'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        const Text(
          'Optional • JPG, PNG or WebP • Max 2 MB',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
