import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ImageUploadController {
  static const String _cloudName = 'ragk2jmx';
  static const String _uploadPreset = 'trimly_images';
  static const int _maxFileSize = 2 * 1024 * 1024;

  final ImagePicker _picker = ImagePicker();

  // Select an image from the device gallery.
  Future<XFile?> pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (image == null) return null;

    await _validateImage(image);
    return image;
  }

  // Validate image format and file size.
  Future<void> _validateImage(XFile image) async {
    final extension = image.name.split('.').last.toLowerCase();

    const allowedFormats = ['jpg', 'jpeg', 'png', 'webp'];

    if (!allowedFormats.contains(extension)) {
      throw Exception('Please select a JPG, PNG, or WebP image.');
    }

    if (await image.length() > _maxFileSize) {
      throw Exception('Image must not exceed 2 MB.');
    }
  }

  // Upload the selected image to Cloudinary.
  Future<String> uploadImage(XFile image) async {
    await _validateImage(image);

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', image.path));

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(streamedResponse)
        .timeout(const Duration(seconds: 60));

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['error']?['message'] ?? 'Image upload failed.');
    }

    final imageUrl = data['secure_url'];

    if (imageUrl is! String || imageUrl.isEmpty) {
      throw Exception('Invalid image URL received.');
    }

    return imageUrl;
  }
}
