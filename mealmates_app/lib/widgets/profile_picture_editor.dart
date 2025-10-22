import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/imagebb_service.dart';
import '../providers/auth_provider.dart';

class ProfilePictureEditor extends StatefulWidget {
  final String? currentImageUrl;
  final String userName;
  final Function(String?)? onImageChanged;

  const ProfilePictureEditor({
    super.key,
    this.currentImageUrl,
    required this.userName,
    this.onImageChanged,
  });

  @override
  State<ProfilePictureEditor> createState() => _ProfilePictureEditorState();
}

class _ProfilePictureEditorState extends State<ProfilePictureEditor> {
  String? _imageUrl;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _imageUrl = widget.currentImageUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Profile Picture Display
        _buildProfilePictureDisplay(),
        const SizedBox(height: 16),

        // Upload/Change buttons
        if (_isUploading) ...[
          const CircularProgressIndicator(),
          const SizedBox(height: 8),
          const Text('Uploading image...'),
        ],

        if (_imageUrl != null && !_isUploading) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade700,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Profile picture updated! Changes will be saved when you tap "Save Profile".',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProfilePictureDisplay() {
    return Stack(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF4CAF50), width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 57,
            backgroundColor: Colors.grey[300],
            backgroundImage: _imageUrl != null && _imageUrl!.isNotEmpty
                ? NetworkImage(_imageUrl!)
                : null,
            child: _imageUrl == null || _imageUrl!.isEmpty
                ? Icon(Icons.person, size: 60, color: Colors.grey[600])
                : null,
          ),
        ),

        // Edit overlay button
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: _showImagePickerDialog,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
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
            if (_imageUrl != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _removeImage();
                },
              ),
            ListTile(
              leading: const Icon(Icons.cancel),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() {
      _isUploading = true;
    });

    try {
      // Generate meaningful name for the image
      final auth = context.read<AuthProvider>();
      final imageName =
          'profile_${auth.user?.uid ?? 'user'}_${DateTime.now().millisecondsSinceEpoch}';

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
          _imageUrl = imageUrl;
        });

        // Notify parent widget
        widget.onImageChanged?.call(imageUrl);

        _showSuccessMessage('Profile picture uploaded successfully!');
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
    setState(() {
      _imageUrl = null;
    });

    // Notify parent widget
    widget.onImageChanged?.call(null);

    _showSuccessMessage('Profile picture removed');
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ $message'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ $message'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Getter for parent widgets to access the current image URL
  String? get currentImageUrl => _imageUrl;
}
