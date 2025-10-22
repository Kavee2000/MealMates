import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/thank_you_post.dart';
import '../models/user_model.dart';
import '../services/thank_you_post_service.dart';
import '../widgets/thank_you_post_card.dart';

class PostSharingRequestScreen extends StatefulWidget {
  final UserModel currentUser;
  final bool isDonorView;

  const PostSharingRequestScreen({
    Key? key,
    required this.currentUser,
    this.isDonorView = false,
  }) : super(key: key);

  @override
  State<PostSharingRequestScreen> createState() =>
      _PostSharingRequestScreenState();
}

class _PostSharingRequestScreenState extends State<PostSharingRequestScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<PostSharingRequest> _pendingRequests = [];
  List<PostSharingRequest> _respondedRequests = [];
  List<ThankYouPost> _myPosts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.isDonorView ? 2 : 3,
      vsync: this,
    );
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.isDonorView) {
        // Load requests for donor
        _pendingRequests = await ThankYouPostService.getSharingRequestsForDonor(
          widget.currentUser.id,
        );
        _respondedRequests =
            await ThankYouPostService.getSharingRequestsForDonor(
              widget.currentUser.id,
            );
        // Filter responded requests (this would need a separate method in service)
      } else {
        // Load requests and posts for recipient
        _pendingRequests =
            await ThankYouPostService.getSharingRequestsByRecipient(
              widget.currentUser.id,
            );
        _respondedRequests =
            await ThankYouPostService.getSharingRequestsByRecipient(
              widget.currentUser.id,
            );
        _myPosts = await ThankYouPostService.getPostsByRecipient(
          widget.currentUser.id,
        );
      }
    } catch (e) {
      _showErrorSnackBar('Error loading data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isDonorView ? 'Sharing Requests' : 'My Thank You Posts',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: widget.isDonorView
              ? [
                  const Tab(text: 'Pending Requests'),
                  const Tab(text: 'Responded'),
                ]
              : [
                  const Tab(text: 'My Posts'),
                  const Tab(text: 'Pending Requests'),
                  const Tab(text: 'Responded'),
                ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: widget.isDonorView
                  ? [_buildPendingRequestsTab(), _buildRespondedRequestsTab()]
                  : [
                      _buildMyPostsTab(),
                      _buildPendingRequestsTab(),
                      _buildRespondedRequestsTab(),
                    ],
            ),
    );
  }

  Widget _buildMyPostsTab() {
    if (_myPosts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.post_add, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No thank you posts yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Create your first thank you post after receiving a donation',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _myPosts.length,
        itemBuilder: (context, index) {
          final post = _myPosts[index];
          return ThankYouPostCard(
            post: post,
            showSharingStatus: true,
            onRequestSharing: post.isSharedOnDonorProfile
                ? null
                : () => _showRequestSharingDialog(post),
            onDelete: () => _deletePost(post),
          );
        },
      ),
    );
  }

  Widget _buildPendingRequestsTab() {
    if (_pendingRequests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No pending requests',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _pendingRequests.length,
        itemBuilder: (context, index) {
          final request = _pendingRequests[index];
          return _buildRequestCard(request);
        },
      ),
    );
  }

  Widget _buildRespondedRequestsTab() {
    if (_respondedRequests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No responded requests',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _respondedRequests.length,
        itemBuilder: (context, index) {
          final request = _respondedRequests[index];
          return _buildRequestCard(request);
        },
      ),
    );
  }

  Widget _buildRequestCard(PostSharingRequest request) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.share, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sharing Request',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusChip(request.status),
              ],
            ),
            const SizedBox(height: 12),
            Text(request.message, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Requested: ${DateFormat('MMM dd, yyyy • hh:mm a').format(request.requestedAt)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            if (request.respondedAt != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Responded: ${DateFormat('MMM dd, yyyy • hh:mm a').format(request.respondedAt!)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
            if (widget.isDonorView &&
                request.status == PostSharingRequestStatus.pending) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _respondToRequest(request, true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green,
                        side: const BorderSide(color: Colors.green),
                      ),
                      child: const Text('Approve'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _respondToRequest(request, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(PostSharingRequestStatus status) {
    Color color;
    String text;

    switch (status) {
      case PostSharingRequestStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        break;
      case PostSharingRequestStatus.approved:
        color = Colors.green;
        text = 'Approved';
        break;
      case PostSharingRequestStatus.rejected:
        color = Colors.red;
        text = 'Rejected';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _showRequestSharingDialog(ThankYouPost post) {
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request to Share Post'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send a request to ${post.donorName} to share this post on their profile.',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(
                labelText: 'Message (Optional)',
                hintText: 'Add a personal message...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _requestSharing(post, messageController.text.trim());
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  Future<void> _requestSharing(ThankYouPost post, String message) async {
    try {
      final requestId = await ThankYouPostService.requestPostSharing(
        postId: post.id,
        recipientId: post.recipientId,
        donorId: post.donorId,
        message: message.isEmpty
            ? 'Please share this thank you post on your profile.'
            : message,
      );

      if (requestId != null) {
        _showSuccessSnackBar('Sharing request sent successfully!');
        _loadData();
      } else {
        _showErrorSnackBar('Failed to send sharing request. Please try again.');
      }
    } catch (e) {
      _showErrorSnackBar('Error sending request: $e');
    }
  }

  Future<void> _respondToRequest(
    PostSharingRequest request,
    bool approve,
  ) async {
    try {
      bool success;
      if (approve) {
        success = await ThankYouPostService.approveSharingRequest(request.id);
      } else {
        success = await ThankYouPostService.rejectSharingRequest(request.id);
      }

      if (success) {
        _showSuccessSnackBar(
          approve ? 'Request approved successfully!' : 'Request rejected.',
        );
        _loadData();
      } else {
        _showErrorSnackBar('Failed to respond to request. Please try again.');
      }
    } catch (e) {
      _showErrorSnackBar('Error responding to request: $e');
    }
  }

  Future<void> _deletePost(ThankYouPost post) async {
    try {
      final success = await ThankYouPostService.deletePost(post.id);
      if (success) {
        _showSuccessSnackBar('Post deleted successfully!');
        _loadData();
      } else {
        _showErrorSnackBar('Failed to delete post. Please try again.');
      }
    } catch (e) {
      _showErrorSnackBar('Error deleting post: $e');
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
