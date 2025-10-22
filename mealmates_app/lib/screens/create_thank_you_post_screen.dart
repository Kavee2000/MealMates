import 'package:flutter/material.dart';
import '../models/donation_model.dart';
import '../models/user_model.dart';
import '../services/thank_you_post_service.dart';
import '../widgets/image_upload_widget.dart';

class CreateThankYouPostScreen extends StatefulWidget {
  final DonationModel donation;
  final UserModel recipient;

  const CreateThankYouPostScreen({
    Key? key,
    required this.donation,
    required this.recipient,
  }) : super(key: key);

  @override
  State<CreateThankYouPostScreen> createState() =>
      _CreateThankYouPostScreenState();
}

class _CreateThankYouPostScreenState extends State<CreateThankYouPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final List<String> _selectedImageUrls = []; // Store uploaded image URLs
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Thank You Post'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Donation info card
              _buildDonationInfoCard(),
              const SizedBox(height: 24),

              // Title field
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title (Optional)',
                  hintText:
                      'e.g., "Thank you for the ${widget.donation.foodName}!"',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.title),
                ),
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),

              // Message field
              TextFormField(
                controller: _messageController,
                decoration: const InputDecoration(
                  labelText: 'Thank You Message *',
                  hintText: 'Write your heartfelt thank you message...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.message),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please write a thank you message';
                  }
                  if (value.trim().length < 10) {
                    return 'Message should be at least 10 characters long';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Image selection section
              _buildImageSelectionSection(),
              const SizedBox(height: 24),

              // Create post button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createPost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Create Thank You Post',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDonationInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.restaurant, color: Colors.green[600]),
                const SizedBox(width: 8),
                const Text(
                  'Thanking for this donation:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.donation.title ?? 'Untitled Donation',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.donation.description,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Donor: ${widget.donation.donorName}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Images (Optional)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Share photos of the meal or your gratitude (up to 3 images)',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),

        // Image Upload Widgets
        ...List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ImageUploadWidget(
              imageUrl: index < _selectedImageUrls.length
                  ? _selectedImageUrls[index]
                  : null,
              onImageUploaded: (imageUrl) {
                setState(() {
                  if (index < _selectedImageUrls.length) {
                    _selectedImageUrls[index] = imageUrl;
                  } else {
                    _selectedImageUrls.add(imageUrl);
                  }
                });
              },
              onImageRemoved: () {
                setState(() {
                  if (index < _selectedImageUrls.length) {
                    _selectedImageUrls.removeAt(index);
                  }
                });
              },
              size: 150,
              borderRadius: 12,
              placeholderText: 'Upload thank you image ${index + 1}',
              placeholderIcon: Icons.favorite,
            ),
          );
        }),
      ],
    );
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final postId = await ThankYouPostService.createThankYouPost(
        recipientId: widget.recipient.id,
        recipientName: widget.recipient.name,
        recipientProfileImage: widget.recipient.profileImageUrl ?? '',
        donorId: widget.donation.donorId,
        donorName: widget.donation.donorName,
        donationId: widget.donation.id,
        title: _titleController.text.trim(),
        message: _messageController.text.trim(),
        imageUrls: _selectedImageUrls, // Pass uploaded image URLs directly
      );

      if (postId != null && postId.isNotEmpty) {
        _showSuccessSnackBar(
          'Thank you post created and shared on ${widget.donation.donorName}\'s profile!',
        );
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        _showErrorSnackBar(
          'Failed to create thank you post. Please try again.',
        );
      }
    } catch (e) {
      _showErrorSnackBar('Error creating post: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
