import 'dart:typed_data';
import 'package:agrimarket_hub/utils/cloudinary_service_stub.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show debugPrint;

// Conditional import for web
import 'package:image_picker_web/image_picker_web.dart'
    if (dart.library.io) 'cloudinary_service_stub.dart' hide ImagePickerWeb;

class CloudinaryService {
  static const String _cloudName = 'dpd2lx50r';
  static const String _uploadPreset = 'flutter_uploads';
  static const String _apiUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/upload';

  // Method to handle image picking and uploading
  static Future<String?> pickAndUploadImage() async {
    try {
      // For web
      if (kIsWeb) {
        final webImage = await ImagePickerWeb.getImageAsBytes();
        if (webImage == null) return null;
        return await _uploadImageBytes(
          Uint8List.fromList(webImage),
          'web_image.jpg',
        );
      }
      // For mobile/desktop
      else {
        final imagePicker = ImagePicker();
        final pickedFile = await imagePicker.pickImage(
          source: ImageSource.gallery,
        );
        if (pickedFile == null) return null;

        final bytes = await pickedFile.readAsBytes();
        return await _uploadImageBytes(bytes, pickedFile.name);
      }
    } catch (e) {
      print('Error picking/uploading image: $e');
      return null;
    }
  }

  // Helper method to upload image bytes
  static Future<String?> _uploadImageBytes(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_apiUrl));
      request.fields['upload_preset'] = _uploadPreset;

      // Determine file extension
      final fileExt = fileName.split('.').last.toLowerCase();
      final mimeType = _getMimeType(fileExt);

      // Add file to request
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: 'image_${DateTime.now().millisecondsSinceEpoch}.$fileExt',
          contentType: MediaType('image', mimeType),
        ),
      );

      // Send request
      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return responseData.contains('secure_url')
            ? responseData.split('"secure_url":"')[1].split('"')[0]
            : null;
      } else {
        print('Failed to upload image to Cloudinary: ${response.statusCode}');
        print('Response: $responseData');
        return null;
      }
    } catch (e) {
      print('Error uploading to Cloudinary: $e');
      return null;
    }
  }

  // Helper method to get MIME type from file extension
  static String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'jpeg';
      case 'png':
        return 'png';
      case 'gif':
        return 'gif';
      case 'webp':
        return 'webp';
      default:
        return 'jpeg'; // default to jpeg
    }
  }
}
