// ============================================================================
// IMAGEBB SERVICE - IMAGE UPLOAD AND HOSTING
// ============================================================================
// This service handles all image uploads to ImageBB hosting service.
// It converts images to base64 format and uploads them to get hosted URLs.
// These URLs are then stored in Firestore for display in the app.
//
// KEY FEATURES:
// - Upload images from mobile (File) and web (Uint8List) platforms
// - Convert images to base64 for API compatibility
// - Handle API responses and error cases
// - Return hosted image URLs for storage in database
// ============================================================================

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service class for uploading images to ImageBB
///
/// This service handles image uploads to ImageBB hosting service and returns
/// the hosted image URLs that can be stored in Firestore.
class ImageBBService {
  // ImageBB API key - Get free key from https://api.imgbb.com/
  static const String _apiKey = '9bb0391a2dd46974e43e77b25b64a703';

  // ImageBB upload endpoint for API calls
  static const String _uploadUrl = 'https://api.imgbb.com/1/upload';

  /// Upload image file to ImageBB and return the hosted URL
  ///
  /// [imageFile] - The image file to upload
  /// [imageName] - Optional custom name for the image
  ///
  /// Returns the hosted image URL on success, null on failure
  static Future<String?> uploadImage(
    File imageFile, {
    String? imageName,
  }) async {
    try {
      // Validate API key
      if (_apiKey == 'YOUR_IMAGEBB_API_KEY_HERE') {
        throw Exception(
          'ImageBB API key not configured. Please set your API key in ImageBBService.',
        );
      }

      // For Flutter Web, we need to use a different approach
      Uint8List imageBytes;
      if (kIsWeb) {
        // On web, we need to read the file differently
        imageBytes = await _readFileAsBytesWeb(imageFile);
      } else {
        // On mobile, use the standard approach
        imageBytes = await imageFile.readAsBytes();
      }

      // Convert to base64
      final String base64Image = base64Encode(imageBytes);

      // Upload to ImageBB
      final result = await _uploadBase64Image(
        base64Image,
        imageName: imageName,
      );
      return result;
    } catch (e) {
      return null;
    }
  }

  /// Read file as bytes for Flutter Web
  static Future<Uint8List> _readFileAsBytesWeb(File file) async {
    try {
      // On web, we need to use a different approach to read file bytes
      // This is a workaround for the web platform limitation
      final bytes = await file.readAsBytes();
      return bytes;
    } catch (e) {
      // Fallback: try to read as a stream
      try {
        final stream = file.openRead();
        final bytes = <int>[];
        await for (final chunk in stream) {
          bytes.addAll(chunk);
        }
        return Uint8List.fromList(bytes);
      } catch (e2) {
        rethrow;
      }
    }
  }

  /// Upload image from path (for web compatibility)
  static Future<String?> uploadImageFromPath(
    String imagePath, {
    String? imageName,
  }) async {
    try {
      // Validate API key
      if (_apiKey == 'YOUR_IMAGEBB_API_KEY_HERE') {
        throw Exception(
          'ImageBB API key not configured. Please set your API key in ImageBBService.',
        );
      }

      // For web, imagePath is typically a data URL (data:image/jpeg;base64,...)
      // or a blob URL. We need to extract the base64 part
      String base64Image;
      if (imagePath.startsWith('data:')) {
        // Extract base64 from data URL
        final commaIndex = imagePath.indexOf(',');
        if (commaIndex != -1) {
          base64Image = imagePath.substring(commaIndex + 1);
        } else {
          throw Exception('Invalid data URL format');
        }
      } else {
        // If it's not a data URL, we might need to handle it differently
        // For now, assume it's already base64
        base64Image = imagePath;
      }

      // Upload to ImageBB
      final result = await _uploadBase64Image(
        base64Image,
        imageName: imageName,
      );
      return result;
    } catch (e) {
      return null;
    }
  }

  /// Upload base64 encoded image to ImageBB
  ///
  /// [base64Image] - Base64 encoded image data
  /// [imageName] - Optional custom name for the image
  ///
  /// Returns the hosted image URL on success, null on failure
  static Future<String?> uploadBase64Image(
    String base64Image, {
    String? imageName,
  }) async {
    return await _uploadBase64Image(base64Image, imageName: imageName);
  }

  /// Upload image bytes directly to ImageBB (useful for web platform)
  ///
  /// [imageBytes] - Raw image bytes
  /// [imageName] - Optional custom name for the image
  ///
  /// Returns the hosted image URL on success, null on failure
  static Future<String?> uploadImageBytes(
    Uint8List imageBytes, {
    String? imageName,
  }) async {
    try {
      // Validate API key
      if (_apiKey == 'YOUR_IMAGEBB_API_KEY_HERE') {
        throw Exception(
          'ImageBB API key not configured. Please set your API key in ImageBBService.',
        );
      }

      // Convert to base64
      final String base64Image = base64Encode(imageBytes);

      // Upload to ImageBB
      return await _uploadBase64Image(base64Image, imageName: imageName);
    } catch (e) {
      return null;
    }
  }

  /// Internal method to upload base64 image to ImageBB
  static Future<String?> _uploadBase64Image(
    String base64Image, {
    String? imageName,
  }) async {
    try {
      // Prepare request data
      final Map<String, String> requestData = {
        'key': _apiKey,
        'image': base64Image,
      };

      // Add custom name if provided
      if (imageName != null && imageName.isNotEmpty) {
        requestData['name'] = imageName;
      }

      // Make HTTP POST request
      final response = await http
          .post(Uri.parse('$_uploadUrl?key=$_apiKey'), body: requestData)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception(
                'Upload timeout - please check your internet connection',
              );
            },
          );

      // Check response status
      if (response.statusCode != 200) {
        // Parse error response for better error messages
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          if (errorData['error'] != null) {
            final errorMessage =
                errorData['error']['message'] ?? 'Unknown error';

            if (errorMessage.contains('Invalid API') ||
                errorMessage.contains('API key')) {}
          }
        } catch (e) {}

        return null;
      }

      // Parse response JSON
      final Map<String, dynamic> responseData = json.decode(response.body);

      // Check if upload was successful
      if (responseData['success'] == true && responseData['data'] != null) {
        final String imageUrl = responseData['data']['url'] as String;
        return imageUrl;
      } else {
        // Handle upload failure
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Upload image with progress callback (for future enhancement)
  ///
  /// [imageFile] - The image file to upload
  /// [onProgress] - Callback function to track upload progress
  /// [imageName] - Optional custom name for the image
  ///
  /// Returns the hosted image URL on success, null on failure
  static Future<String?> uploadImageWithProgress(
    File imageFile, {
    Function(double progress)? onProgress,
    String? imageName,
  }) async {
    try {
      // For now, just call the regular upload method
      // Progress tracking can be implemented with multipart requests in the future
      onProgress?.call(0.0); // Start

      final result = await uploadImage(imageFile, imageName: imageName);

      onProgress?.call(1.0); // Complete

      return result;
    } catch (e) {
      onProgress?.call(0.0); // Reset progress on error
      return null;
    }
  }

  /// Validate if the API key is properly configured
  static bool isApiKeyConfigured() {
    return _apiKey.isNotEmpty && _apiKey != 'YOUR_IMAGEBB_API_KEY_HERE';
  }

  /// Get the current API key status for debugging
  static String getApiKeyStatus() {
    if (!isApiKeyConfigured()) {
      return '❌ API key not configured - Please set your API key in ImageBBService';
    }
    return '✅ API key configured (${_apiKey.length} characters)';
  }

  /// Comprehensive setup validation
  static Future<Map<String, dynamic>> validateSetup() async {
    final Map<String, dynamic> result = {
      'isValid': false,
      'issues': <String>[],
      'recommendations': <String>[],
    };

    // Check API key
    if (!isApiKeyConfigured()) {
      result['issues'].add('API key not configured');
      result['recommendations'].add('Get API key from https://api.imgbb.com/');
      return result;
    }

    // Test API connectivity
    try {
      final isConnected = await testApiConnectivity();
      if (!isConnected) {
        result['issues'].add('API connectivity failed');
        result['recommendations'].add(
          'Check internet connection and API key validity',
        );
        return result;
      }

      // Test actual upload
      final isWorking = await testService();
      if (!isWorking) {
        result['issues'].add('Image upload test failed');
        result['recommendations'].add('Verify API key permissions and quota');
        return result;
      }

      result['isValid'] = true;
      result['recommendations'].add('Setup is working correctly!');
    } catch (e) {
      result['issues'].add('Validation error: $e');
      result['recommendations'].add('Check console logs for details');
    }

    return result;
  }

  /// Test the ImageBB service with a small test image
  static Future<bool> testService() async {
    try {
      if (!isApiKeyConfigured()) {
        return false;
      }

      // Create a small test image (1x1 pixel transparent PNG)
      const String testImageBase64 =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChAHGAjxSXaQAAAABJRU5ErkJggg==';

      final result = await uploadBase64Image(
        testImageBase64,
        imageName: 'test_image',
      );

      if (result != null) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Quick test to verify API connectivity
  static Future<bool> testApiConnectivity() async {
    try {
      if (!isApiKeyConfigured()) {
        return false;
      }

      // Test with a minimal request
      final response = await http
          .post(
            Uri.parse('$_uploadUrl?key=$_apiKey'),
            body: {
              'key': _apiKey,
              'image':
                  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChAHGAjxSXaQAAAABJRU5ErkJggg==',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}

/// Result class for image upload operations
class ImageUploadResult {
  final bool success;
  final String? imageUrl;
  final String? error;
  final String? deleteUrl;

  const ImageUploadResult({
    required this.success,
    this.imageUrl,
    this.error,
    this.deleteUrl,
  });

  /// Create a successful result
  factory ImageUploadResult.success(String imageUrl, {String? deleteUrl}) {
    return ImageUploadResult(
      success: true,
      imageUrl: imageUrl,
      deleteUrl: deleteUrl,
    );
  }

  /// Create a failed result
  factory ImageUploadResult.failure(String error) {
    return ImageUploadResult(success: false, error: error);
  }

  @override
  String toString() {
    if (success) {
      return 'ImageUploadResult(success: $success, imageUrl: $imageUrl)';
    } else {
      return 'ImageUploadResult(success: $success, error: $error)';
    }
  }
}
