import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ImageService {
  // Get your free API key from https://api.imgbb.com/
  static const String _apiKey = '4c68fb3424b69eed3de0d5c1b0e1bb59';
  static const String _baseUrl = 'https://api.imgbb.com/1/upload';
  static const Duration _timeout = Duration(seconds: 30);

  /// Upload image to ImageBB and return the URL
  ///
  /// Parameters:
  /// - imageFile: The image file to upload
  /// - imageName: Optional name for the image (defaults to timestamp)
  ///
  /// Returns:
  /// - String: Direct URL to the uploaded image
  /// - null: If upload fails
  static Future<String?> uploadImage(
    File imageFile, {
    String? imageName,
  }) async {
    try {
      // Validate file size (ImageBB limit is 32MB, but we'll use 10MB for better UX)
      final fileSize = await imageFile.length();
      if (fileSize > 10 * 1024 * 1024) {
        throw Exception(
          'Image file is too large. Please select an image under 10MB.',
        );
      }

      // Validate API key
      if (_apiKey == 'YOUR_IMGBB_API_KEY_HERE') {
        throw Exception(
          'ImageBB API key not configured. Please set your API key in ImageService.',
        );
      }

      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Prepare the request
      final request = http.MultipartRequest('POST', Uri.parse(_baseUrl));

      // Add API key
      request.fields['key'] = _apiKey;

      // Add image data
      request.fields['image'] = base64Image;

      // Add optional name
      if (imageName != null && imageName.isNotEmpty) {
        request.fields['name'] = imageName;
      } else {
        request.fields['name'] =
            'mealmates_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Add expiration (optional - 0 means never expire)
      request.fields['expiration'] = '0';

      // Send request with timeout
      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['success'] == true) {
          final imageUrl = responseData['data']['url'] as String;
          // final imageId = responseData['data']['id'] as String;
          // final deleteUrl = responseData['data']['delete_url'] as String;

          // You might want to store the delete URL for later use
          // For now, we'll just return the image URL
          return imageUrl;
        } else {
          final error = responseData['error']['message'] ?? 'Unknown error';
          throw Exception('ImageBB upload failed: $error');
        }
      } else {
        throw Exception(
          'ImageBB server error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      return null;
    }
  }

  /// Pick image from gallery or camera and upload to ImageBB
  ///
  /// Parameters:
  /// - source: ImageSource.gallery or ImageSource.camera
  /// - imageName: Optional name for the image
  ///
  /// Returns:
  /// - String: Direct URL to the uploaded image
  /// - null: If user cancels or upload fails
  static Future<String?> pickAndUploadImage({
    required ImageSource source,
    String? imageName,
    int imageQuality = 70, // Compress to reduce file size
  }) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: imageQuality, // Compress image to reduce upload time
        maxWidth: 1920, // Limit dimensions for better performance
        maxHeight: 1920,
      );

      if (pickedFile == null) {
        return null;
      }

      // Convert XFile to File
      final File imageFile = File(pickedFile.path);

      // Upload to ImageBB
      return await uploadImage(imageFile, imageName: imageName);
    } catch (e) {
      return null;
    }
  }

  /// Upload multiple images to ImageBB
  ///
  /// Parameters:
  /// - imageFiles: List of image files to upload
  /// - namePrefix: Prefix for image names
  ///
  /// Returns:
  /// - List of String: List of URLs to uploaded images
  static Future<List<String>> uploadMultipleImages(
    List<File> imageFiles, {
    String namePrefix = 'mealmates',
  }) async {
    final List<String> uploadedUrls = [];

    for (int i = 0; i < imageFiles.length; i++) {
      final file = imageFiles[i];
      final imageName =
          '${namePrefix}_${i + 1}_${DateTime.now().millisecondsSinceEpoch}';

      final url = await uploadImage(file, imageName: imageName);
      if (url != null) {
        uploadedUrls.add(url);
      } else {}
    }

    return uploadedUrls;
  }

  /// Validate if a URL is a valid ImageBB URL
  static bool isImageBBUrl(String url) {
    return url.contains('i.ibb.co') || url.contains('ibb.co');
  }

  /// Extract image ID from ImageBB URL (for potential future operations)
  static String? extractImageId(String imageBBUrl) {
    try {
      // ImageBB URLs typically look like: https://i.ibb.co/xxxxxxx/image.jpg
      final uri = Uri.parse(imageBBUrl);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        return pathSegments[0]; // First segment is usually the image ID
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get optimized image URL with specific dimensions (if supported)
  /// ImageBB doesn't support dynamic resizing, but you can implement
  /// client-side optimization here if needed
  static String getOptimizedImageUrl(
    String originalUrl, {
    int? width,
    int? height,
  }) {
    // For now, just return the original URL
    // You could implement client-side resizing logic here if needed
    return originalUrl;
  }
}

/// Result class for image upload operations
class ImageUploadResult {
  final bool success;
  final String? imageUrl;
  final String? error;
  final String? imageId;

  const ImageUploadResult({
    required this.success,
    this.imageUrl,
    this.error,
    this.imageId,
  });

  factory ImageUploadResult.success(String imageUrl, {String? imageId}) {
    return ImageUploadResult(
      success: true,
      imageUrl: imageUrl,
      imageId: imageId,
    );
  }

  factory ImageUploadResult.failure(String error) {
    return ImageUploadResult(success: false, error: error);
  }
}
