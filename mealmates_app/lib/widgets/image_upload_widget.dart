// ============================================================================
// IMAGE UPLOAD WIDGET - REUSABLE IMAGE UPLOAD COMPONENT
// ============================================================================
// This widget provides a complete image upload solution that can be used
// throughout the app for profile pictures, donation images, and advertisements.
//
// KEY FEATURES:
// - Cross-platform support (mobile and web)
// - Image selection from camera or gallery
// - Automatic upload to ImageBB service
// - Loading states and error handling
// - Customizable appearance and callbacks
// - Modal dialog for image source selection
//
// USAGE:
// - Profile picture uploads
// - Donation image uploads
// - Advertisement image uploads
// - Any other image upload needs
// ============================================================================

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../services/imagebb_service.dart';
import '../providers/auth_provider.dart';

/// A reusable widget for uploading images to ImageBB
///
/// This widget provides a clean interface for selecting and uploading images
/// with support for both web and mobile platforms.
class ImageUploadWidget extends StatefulWidget {
  /// The current image URL to display
  final String? imageUrl;

  /// Callback when image is successfully uploaded
  final Function(String imageUrl)? onImageUploaded;

  /// Callback when image is removed
  final VoidCallback? onImageRemoved;

  /// The size of the image display area
  final double size;

  /// The border radius for the image container
  final double borderRadius;

  /// Whether to show a remove option
  final bool showRemoveOption;

  /// Custom placeholder text
  final String? placeholderText;

  /// Custom placeholder icon
  final IconData? placeholderIcon;

  const ImageUploadWidget({
    super.key,
    this.imageUrl,
    this.onImageUploaded,
    this.onImageRemoved,
    this.size = 120.0,
    this.borderRadius = 8.0,
    this.showRemoveOption = true,
    this.placeholderText,
    this.placeholderIcon,
  });

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget> {
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Image Display
        _buildImageDisplay(),
        const SizedBox(height: 12),

        // Upload Button
        _buildUploadButton(),

        // Success Message
        if (widget.imageUrl != null && !_isUploading) ...[
          const SizedBox(height: 8),
          _buildSuccessMessage(),
        ],
      ],
    );
  }

  Widget _buildImageDisplay() {
    return GestureDetector(
      onTap: _showImagePickerDialog,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: widget.imageUrl != null
                ? const Color(0xFF4CAF50)
                : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius - 2),
          child: widget.imageUrl != null && widget.imageUrl!.isNotEmpty
              ? Image.network(
                  widget.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildPlaceholder();
                  },
                )
              : _buildPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            widget.placeholderIcon ?? Icons.add_photo_alternate,
            size: widget.size * 0.3,
            color: Colors.grey.shade400,
          ),
          if (widget.placeholderText != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.placeholderText!,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    if (_isUploading) {
      return const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text('Uploading...', style: TextStyle(fontSize: 12)),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: _showImagePickerDialog,
          icon: const Icon(Icons.camera_alt, size: 16),
          label: Text(widget.imageUrl != null ? 'Change Image' : 'Add Image'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        if (widget.imageUrl != null && widget.showRemoveOption) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: _removeImage,
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Remove Image',
          ),
        ],
      ],
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade700, size: 16),
          const SizedBox(width: 4),
          Text(
            'Image uploaded successfully!',
            style: TextStyle(color: Colors.green.shade700, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            if (!kIsWeb) // Camera option only for mobile
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (widget.imageUrl != null && widget.showRemoveOption)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Image'),
                onTap: () {
                  Navigator.pop(context);
                  _removeImage();
                },
              ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      setState(() {
        _isUploading = true;
      });

      // Generate meaningful name for the image
      final auth = context.read<AuthProvider>();
      final imageName =
          '${widget.placeholderText?.toLowerCase().replaceAll(' ', '_') ?? 'image'}_${auth.user?.uid ?? 'user'}_${DateTime.now().millisecondsSinceEpoch}';

      // Pick image first
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile == null) {
        _showErrorMessage('No image selected');
        return;
      }

      String? imageUrl;

      if (kIsWeb) {
        // Handle web platform - convert XFile to bytes and upload directly
        final Uint8List imageBytes = await pickedFile.readAsBytes();
        imageUrl = await ImageBBService.uploadImageBytes(
          imageBytes,
          imageName: imageName,
        );
      } else {
        // Handle mobile platform - use File
        final File imageFile = File(pickedFile.path);

        // Validate file exists
        if (!await imageFile.exists()) {
          _showErrorMessage('Selected file not found. Please try again.');
          return;
        }

        imageUrl = await ImageBBService.uploadImage(
          imageFile,
          imageName: imageName,
        );
      }

      if (imageUrl != null) {
        setState(() {
          // The parent widget will handle the imageUrl state
        });

        // Notify parent widget
        widget.onImageUploaded?.call(imageUrl);

        _showSuccessMessage('Image uploaded successfully!');
      } else {
        // Check if it's an API key issue
        if (!ImageBBService.isApiKeyConfigured()) {
          _showErrorMessage(
            'ImageBB API key not configured. Please check setup instructions.',
          );
        } else {
          _showErrorMessage(
            'Failed to upload image. Please check your internet connection and try again.',
          );
        }
      }
    } catch (e) {
      _showErrorMessage('Error: ${e.toString()}');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _removeImage() {
    widget.onImageRemoved?.call();
    _showSuccessMessage('Image removed successfully!');
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
