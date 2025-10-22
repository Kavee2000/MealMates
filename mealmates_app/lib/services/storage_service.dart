import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // Upload profile image
  Future<String> uploadProfileImage(String userId, File imageFile) async {
    try {
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('users/$userId/profile/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Upload donation image
  Future<String> uploadDonationImage(String donationId, File imageFile) async {
    try {
      final fileName = 'donation_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('donations/$donationId/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Upload donation image bytes (for web)
  Future<String> uploadDonationImageBytes(
    String donationId,
    Uint8List imageBytes,
  ) async {
    try {
      final fileName = 'donation_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('donations/$donationId/$fileName');

      final uploadTask = ref.putData(imageBytes);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Upload advertisement image
  Future<String> uploadAdvertisementImage(
    String advertisementId,
    File imageFile,
  ) async {
    try {
      final fileName = 'ad_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child(
        'advertisements/$advertisementId/$fileName',
      );

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Upload advertisement image bytes (for web)
  Future<String> uploadAdvertisementImageBytes(
    String advertisementId,
    Uint8List imageBytes,
  ) async {
    try {
      final fileName = 'ad_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child(
        'advertisements/$advertisementId/$fileName',
      );

      final uploadTask = ref.putData(imageBytes);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Upload chat image
  Future<String> uploadChatImage(
    String chatRoomId,
    String messageId,
    File imageFile,
  ) async {
    try {
      final fileName = 'chat_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('chat/$chatRoomId/$messageId/$fileName');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Upload image from camera
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Upload image from gallery
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Pick image bytes from gallery (for web)
  Future<Uint8List?> pickImageBytesFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return await image.readAsBytes();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Upload multiple images
  Future<List<String>> uploadMultipleImages(
    String folderPath,
    List<File> imageFiles,
  ) async {
    try {
      final List<String> downloadUrls = [];

      for (int i = 0; i < imageFiles.length; i++) {
        final fileName =
            'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        final ref = _storage.ref().child('$folderPath/$fileName');

        final uploadTask = ref.putFile(imageFiles[i]);
        final snapshot = await uploadTask;
        final downloadUrl = await snapshot.ref.getDownloadURL();

        downloadUrls.add(downloadUrl);
      }

      return downloadUrls;
    } catch (e) {
      rethrow;
    }
  }

  // Delete image
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      rethrow;
    }
  }

  // Get file extension
  String getFileExtension(String fileName) {
    return path.extension(fileName).toLowerCase();
  }

  // Validate image file
  bool isValidImageFile(File file) {
    final extension = getFileExtension(file.path);
    final validExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

    if (!validExtensions.contains(extension)) {
      return false;
    }

    // Check file size (5MB limit)
    final fileSize = file.lengthSync();
    if (fileSize > 5 * 1024 * 1024) {
      return false;
    }

    return true;
  }

  // Compress image (placeholder for future implementation)
  Future<File> compressImage(File file) async {
    // TODO: Implement image compression
    // For now, return the original file
    return file;
  }

  // Get storage reference
  Reference getStorageReference(String path) {
    return _storage.ref().child(path);
  }

  // Upload bytes
  Future<String> uploadBytes(String path, Uint8List bytes) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putData(bytes);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Get download URL
  Future<String> getDownloadURL(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      rethrow;
    }
  }

  // List files in directory
  Future<List<String>> listFiles(String directoryPath) async {
    try {
      final ref = _storage.ref().child(directoryPath);
      final result = await ref.listAll();

      final List<String> fileUrls = [];
      for (final item in result.items) {
        final url = await item.getDownloadURL();
        fileUrls.add(url);
      }

      return fileUrls;
    } catch (e) {
      return [];
    }
  }
}
