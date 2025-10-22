import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// Utility class for handling image picking from camera or gallery
///
/// This class provides methods to:
/// - Pick images from camera or gallery
/// - Handle permissions properly
/// - Show selection dialogs to user
/// - Compress and validate images
class ImagePickerUtils {
  static final ImagePicker _picker = ImagePicker();

  /// Show a dialog to let user choose between camera and gallery
  ///
  /// [context] - BuildContext for showing dialog
  /// [title] - Dialog title (default: "Select Image Source")
  /// [cameraText] - Text for camera option (default: "Camera")
  /// [galleryText] - Text for gallery option (default: "Gallery")
  /// [cancelText] - Text for cancel option (default: "Cancel")
  ///
  /// Returns the selected image File or null if cancelled
  static Future<File?> showImageSourceDialog(
    BuildContext context, {
    String title = 'Select Image Source',
    String cameraText = 'Camera',
    String galleryText = 'Gallery',
    String cancelText = 'Cancel',
  }) async {
    return await showDialog<File?>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: Text(cameraText),
                onTap: () async {
                  Navigator.pop(context);
                  final image = await pickImageFromCamera();
                  Navigator.of(context, rootNavigator: true).pop(image);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.green),
                title: Text(galleryText),
                onTap: () async {
                  Navigator.pop(context);
                  final image = await pickImageFromGallery();
                  Navigator.of(context, rootNavigator: true).pop(image);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel, color: Colors.red),
                title: Text(cancelText),
                onTap: () {
                  Navigator.pop(context, null);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Pick image from camera with proper permissions
  ///
  /// Returns the selected image File or null if permission denied or cancelled
  static Future<File?> pickImageFromCamera() async {
    try {
      // Check camera permission
      final cameraStatus = await Permission.camera.status;

      if (cameraStatus.isDenied) {
        final result = await Permission.camera.request();
        if (result != PermissionStatus.granted) {
          return null;
        }
      }

      if (cameraStatus.isPermanentlyDenied) {
        // You might want to show a dialog directing user to settings
        return null;
      }

      // Pick image from camera
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80, // Compress to 80% quality
        maxWidth: 1024, // Max width 1024px
        maxHeight: 1024, // Max height 1024px
      );

      if (pickedFile != null) {
        final File imageFile = File(pickedFile.path);
        return imageFile;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Pick image from gallery with proper permissions
  ///
  /// Returns the selected image File or null if permission denied or cancelled
  static Future<File?> pickImageFromGallery() async {
    try {
      // Note: On newer Android versions, gallery access doesn't require explicit permission
      // But we'll check for storage permission on older versions
      if (Platform.isAndroid) {
        final storageStatus = await Permission.storage.status;

        if (storageStatus.isDenied) {
          final result = await Permission.storage.request();
          if (result != PermissionStatus.granted) {
            // Try with photos permission for Android 13+
            final photosStatus = await Permission.photos.request();
            if (photosStatus != PermissionStatus.granted) {
              return null;
            }
          }
        }

        if (storageStatus.isPermanentlyDenied) {
          return null;
        }
      }

      // Pick image from gallery
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Compress to 80% quality
        maxWidth: 1024, // Max width 1024px
        maxHeight: 1024, // Max height 1024px
      );

      if (pickedFile != null) {
        final File imageFile = File(pickedFile.path);
        return imageFile;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Pick multiple images from gallery
  ///
  /// [maxImages] - Maximum number of images to pick (default: 5)
  ///
  /// Returns a list of selected image Files (empty if cancelled)
  static Future<List<File>> pickMultipleImagesFromGallery({
    int maxImages = 5,
  }) async {
    try {
      // Check storage permission (similar to single image)
      if (Platform.isAndroid) {
        final storageStatus = await Permission.storage.status;

        if (storageStatus.isDenied) {
          final result = await Permission.storage.request();
          if (result != PermissionStatus.granted) {
            final photosStatus = await Permission.photos.request();
            if (photosStatus != PermissionStatus.granted) {
              return [];
            }
          }
        }

        if (storageStatus.isPermanentlyDenied) {
          return [];
        }
      }

      // Pick multiple images
      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      // Limit to maxImages
      final limitedFiles = pickedFiles.take(maxImages).toList();

      // Convert XFile to File
      final List<File> imageFiles = limitedFiles
          .map((xFile) => File(xFile.path))
          .toList();

      return imageFiles;
    } catch (e) {
      return [];
    }
  }

  /// Validate image file before upload
  ///
  /// [imageFile] - The image file to validate
  /// [maxSizeInMB] - Maximum file size in MB (default: 5MB)
  ///
  /// Returns true if valid, false otherwise
  static Future<bool> validateImageFile(
    File imageFile, {
    double maxSizeInMB = 5.0,
  }) async {
    try {
      // Check if file exists
      if (!await imageFile.exists()) {
        return false;
      }

      // Check file size
      final int fileSizeInBytes = await imageFile.length();
      final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB > maxSizeInMB) {
        return false;
      }

      // Check file extension
      final String extension = imageFile.path.split('.').last.toLowerCase();
      final List<String> allowedExtensions = [
        'jpg',
        'jpeg',
        'png',
        'gif',
        'bmp',
        'webp',
      ];

      if (!allowedExtensions.contains(extension)) {
        return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get image file info for debugging
  ///
  /// [imageFile] - The image file to get info for
  ///
  /// Returns a map with file information
  static Future<Map<String, dynamic>> getImageFileInfo(File imageFile) async {
    try {
      final bool exists = await imageFile.exists();
      final int sizeInBytes = exists ? await imageFile.length() : 0;
      final double sizeInMB = sizeInBytes / (1024 * 1024);
      final String extension = imageFile.path.split('.').last.toLowerCase();
      final String name = imageFile.path.split('/').last;

      return {
        'path': imageFile.path,
        'name': name,
        'extension': extension,
        'exists': exists,
        'sizeInBytes': sizeInBytes,
        'sizeInMB': sizeInMB,
        'sizeFormatted': '${sizeInMB.toStringAsFixed(2)} MB',
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// Show error dialog for permission issues
  ///
  /// [context] - BuildContext for showing dialog
  /// [title] - Dialog title
  /// [message] - Error message
  /// [canOpenSettings] - Whether to show "Open Settings" button
  static Future<void> showPermissionErrorDialog(
    BuildContext context, {
    String title = 'Permission Required',
    String message = 'This feature requires camera/storage permission.',
    bool canOpenSettings = true,
  }) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            if (canOpenSettings)
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await openAppSettings();
                },
                child: const Text('Open Settings'),
              ),
          ],
        );
      },
    );
  }

  /// Check if all required permissions are granted
  ///
  /// Returns true if all permissions are available
  static Future<bool> checkAllPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      final storageStatus = await Permission.storage.status;

      return cameraStatus.isGranted &&
          (storageStatus.isGranted || Platform.isIOS);
    } catch (e) {
      return false;
    }
  }

  /// Request all required permissions
  ///
  /// Returns true if all permissions are granted
  static Future<bool> requestAllPermissions() async {
    try {
      // Request camera permission
      final cameraStatus = await Permission.camera.request();

      // Request storage permission (for Android)
      PermissionStatus storageStatus = PermissionStatus.granted;
      if (Platform.isAndroid) {
        storageStatus = await Permission.storage.request();

        // Try photos permission for Android 13+
        if (storageStatus != PermissionStatus.granted) {
          storageStatus = await Permission.photos.request();
        }
      }

      final bool allGranted =
          cameraStatus.isGranted && (storageStatus.isGranted || Platform.isIOS);

      if (allGranted) {
      } else {}

      return allGranted;
    } catch (e) {
      return false;
    }
  }
}
