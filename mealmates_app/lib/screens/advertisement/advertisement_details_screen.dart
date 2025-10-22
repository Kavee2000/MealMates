import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/advertisement_model.dart';
import '../../services/database_service.dart';
import '../../services/social_sharing_service.dart';
import '../../config/colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../chat/chat_screen.dart';

class AdvertisementDetailsScreen extends StatefulWidget {
  final String advertisementId;

  const AdvertisementDetailsScreen({super.key, required this.advertisementId});

  @override
  State<AdvertisementDetailsScreen> createState() =>
      _AdvertisementDetailsScreenState();
}

class _AdvertisementDetailsScreenState
    extends State<AdvertisementDetailsScreen> {
  AdvertisementModel? _advertisement;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAdvertisementDetails();
  }

  Future<void> _loadAdvertisementDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load advertisement from database
      final databaseService = DatabaseService();
      final advertisement = await databaseService.getAdvertisement(
        widget.advertisementId,
      );

      if (advertisement != null) {
        setState(() {
          _advertisement = advertisement;
        });

        // Track view
        try {
          await databaseService.incrementAdvertisementViews(
            widget.advertisementId,
          );
        } catch (e) {
          // Error tracking view
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Advertisement not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading advertisement: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_advertisement == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Advertisement Details'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('Advertisement not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advertisement Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadAdvertisementDetails(),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareAdvertisement(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAdvertisementDetails,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              _buildImageSection(),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Price
                    _buildHeaderSection(),
                    const SizedBox(height: 16),

                    // Advertiser Info
                    _buildAdvertiserSection(),
                    const SizedBox(height: 16),

                    // Description
                    _buildDescriptionSection(),
                    const SizedBox(height: 16),

                    // Details
                    _buildDetailsSection(),
                    const SizedBox(height: 16),

                    // Tags
                    if (_advertisement!.tags != null &&
                        _advertisement!.tags!.isNotEmpty)
                      _buildTagsSection(),
                    const SizedBox(height: 16),

                    // Stats
                    _buildStatsSection(),
                    const SizedBox(height: 24),

                    // Action Buttons
                    _buildActionButtons(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        image: _advertisement!.imageUrl != null
            ? DecorationImage(
                image: AssetImage(_advertisement!.imageUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: _advertisement!.imageUrl == null
          ? const Center(
              child: Icon(Icons.campaign, size: 64, color: Colors.grey),
            )
          : null,
    );
  }

  Widget _buildHeaderSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _advertisement!.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _advertisement!.category,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_advertisement!.currency} ${_advertisement!.price.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdvertiserSection() {
    // Check if donor name is anonymous and try to get real name
    final isAnonymous =
        _advertisement!.donorName.toLowerCase() == 'anonymous' ||
        _advertisement!.donorName.isEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Text(
                _advertisement!.donorName.isNotEmpty
                    ? _advertisement!.donorName[0].toUpperCase()
                    : 'A',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAnonymous
                        ? 'Anonymous Advertiser'
                        : _advertisement!.donorName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    isAnonymous ? 'Name not available' : 'Verified Advertiser',
                    style: TextStyle(
                      fontSize: 14,
                      color: isAnonymous
                          ? Colors.orange[600]
                          : Colors.green[600],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.message),
              onPressed: () => _contactAdvertiser(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _advertisement!.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.location_on,
                    label: 'Location',
                    value: _advertisement!.location,
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.schedule,
                    label: 'Expires',
                    value: _formatExpiryDate(_advertisement!.expiryDate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.access_time,
                    label: 'Posted',
                    value: _formatTimeAgo(_advertisement!.createdAt),
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    icon: Icons.category,
                    label: 'Category',
                    value: _advertisement!.category,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tags',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _advertisement!.tags!.map((tag) {
                return Chip(
                  label: Text(tag),
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                icon: Icons.visibility,
                label: 'Views',
                value: _advertisement!.views.toString(),
              ),
            ),
            Expanded(
              child: _buildStatItem(
                icon: Icons.touch_app,
                label: 'Clicks',
                value: _advertisement!.clicks.toString(),
              ),
            ),
            Expanded(
              child: _buildStatItem(
                icon: Icons.trending_up,
                label: 'CTR',
                value:
                    '${((_advertisement!.clicks / _advertisement!.views) * 100).toStringAsFixed(1)}%',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Primary action - Contact
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _contactAdvertiser(),
            icon: const Icon(Icons.message),
            label: const Text('Contact Advertiser'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Secondary action - Location
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _viewLocation(),
            icon: const Icon(Icons.location_on),
            label: const Text('View Location'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Share action
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _shareAdvertisement(),
            icon: const Icon(Icons.share),
            label: const Text('Share This Offer'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF2196F3)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  String _formatExpiryDate(DateTime expiryDate) {
    final now = DateTime.now();
    final difference = expiryDate.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays} days';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes';
    } else {
      return 'Expired';
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  void _contactAdvertiser() async {
    // Track click
    try {
      final databaseService = DatabaseService();
      await databaseService.incrementAdvertisementClicks(
        widget.advertisementId,
      );
    } catch (e) {
      // Error tracking click
    }

    // Show contact options dialog
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Contact ${_advertisement!.donorName.toLowerCase() == 'anonymous' || _advertisement!.donorName.isEmpty ? 'Advertiser' : _advertisement!.donorName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Contact Options
            ListTile(
              leading: const Icon(Icons.message, color: AppColors.primary),
              title: const Text('Send Message'),
              subtitle: const Text('Start a conversation'),
              onTap: () {
                Navigator.pop(context);
                _openChat();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _openChat() async {
    try {
      final auth = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();

      // Create or get existing chat room
      final chatRoomId = await chatProvider.createChatRoom(
        _advertisement!.donorId,
        auth.user!.uid,
        _advertisement!.id,
        initialMessage:
            'Hi! I\'m interested in your advertisement: ${_advertisement!.title}',
      );

      if (chatRoomId != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              chatRoomId: chatRoomId,
              otherUserName: _advertisement!.donorName,
              otherUserId: _advertisement!.donorId,
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to create chat room'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening chat: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _viewLocation() async {
    try {
      // Use location string to search in maps
      final Uri mapsUri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(_advertisement!.location)}',
      );

      if (await canLaunchUrl(mapsUri)) {
        await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to open maps'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening location: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareAdvertisement() async {
    if (_advertisement == null) return;

    try {
      await SocialSharingService.shareAdvertisement(_advertisement!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Advertisement shared successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing advertisement: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Removed unused method _copyToClipboard
}
