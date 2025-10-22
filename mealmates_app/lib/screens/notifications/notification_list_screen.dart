import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification_model.dart';
import '../../config/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../services/database_service.dart';
import '../../services/thank_you_post_service.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  bool _showFallback = false;
  bool _hasLoadedOnce = false;

  @override
  void initState() {
    super.initState();

    // Defer loading until after the build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotifications();
    });

    // Show fallback after 5 seconds if still loading
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _showFallback = true;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Remove automatic reloading to prevent infinite loops
    // The notifications will be loaded once in initState
  }

  void _loadNotifications() {
    // Only load once to prevent infinite loops
    if (_hasLoadedOnce) {
      return;
    }

    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      context.read<NotificationProvider>().loadNotifications(auth.user!.uid);
      _hasLoadedOnce = true;
    }
  }

  void _retryLoadNotifications() {
    _showFallback = false;
    _hasLoadedOnce = false; // Reset flag to allow retry
    _loadNotifications();
  }

  void _refreshNotifications() {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      context.read<NotificationProvider>().refreshNotifications(auth.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  switch (value) {
                    case 'mark_all_read':
                      notificationProvider.markAllAsRead(
                        context.read<AuthProvider>().user!.uid,
                      );
                      break;
                    case 'clear_all':
                      _showClearAllDialog(notificationProvider);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'mark_all_read',
                    child: Row(
                      children: [
                        Icon(Icons.mark_email_read),
                        SizedBox(width: 8),
                        Text('Mark All as Read'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'clear_all',
                    child: Row(
                      children: [
                        Icon(Icons.clear_all, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Clear All', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body:
          Selector<
            NotificationProvider,
            ({bool isLoading, String? error, int notificationCount})
          >(
            selector: (context, provider) => (
              isLoading: provider.isLoading,
              error: provider.error,
              notificationCount: provider.notifications.length,
            ),
            builder: (context, data, child) {
              // Show fallback if loading takes too long
              if (_showFallback && data.isLoading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notifications yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You\'ll see notifications here when you receive them',
                        style: TextStyle(color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _retryLoadNotifications,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (data.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (data.error != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading notifications',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data.error!,
                        style: TextStyle(color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _retryLoadNotifications,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (data.notificationCount == 0) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notifications yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You\'ll see notifications here when you receive them',
                        style: TextStyle(color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _refreshNotifications();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: data.notificationCount,
                  itemBuilder: (context, index) {
                    final notification = context
                        .read<NotificationProvider>()
                        .notifications[index];
                    return _buildNotificationCard(
                      notification,
                      context.read<NotificationProvider>(),
                    );
                  },
                ),
              );
            },
          ),
    );
  }

  Widget _buildNotificationCard(
    NotificationModel notification,
    NotificationProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: notification.isRead ? 1 : 3,
      color: notification.isRead ? Colors.white : Colors.blue.shade50,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: notification.color.withOpacity(0.1),
          child: Icon(notification.icon, color: notification.color),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead
                ? FontWeight.normal
                : FontWeight.bold,
            color: notification.isRead ? Colors.grey[700] : Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.body,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              notification.formattedTime,
              style: TextStyle(color: Colors.grey[500], fontSize: 11),
            ),
          ],
        ),
        trailing: notification.isRead
            ? IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                onPressed: () => _showDeleteDialog(notification, provider),
              )
            : notification.type == 'post_sharing_request'
            ? _buildSharingRequestActions(notification, provider)
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: () {
          _handleNotificationTap(notification, provider);
        },
        onLongPress: () {
          _showNotificationOptions(notification, provider);
        },
      ),
    );
  }

  Widget _buildSharingRequestActions(
    NotificationModel notification,
    NotificationProvider provider,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Accept button
        IconButton(
          icon: const Icon(Icons.check, color: Colors.green),
          onPressed: () => _handleSharingRequest(notification, provider, true),
          tooltip: 'Accept',
        ),
        // Reject button
        IconButton(
          icon: const Icon(Icons.close, color: Colors.red),
          onPressed: () => _handleSharingRequest(notification, provider, false),
          tooltip: 'Reject',
        ),
      ],
    );
  }

  Future<void> _handleSharingRequest(
    NotificationModel notification,
    NotificationProvider provider,
    bool accept,
  ) async {
    try {
      final postId = notification.data['postId'] as String?;
      if (postId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unable to process sharing request: ${notification.title}',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Find the sharing request
      final sharingRequests =
          await ThankYouPostService.getSharingRequestsForDonor(
            notification.userId,
          );

      final sharingRequest = sharingRequests.firstWhere(
        (request) => request.postId == postId,
        orElse: () => throw Exception('Sharing request not found'),
      );

      // Approve or reject the request
      bool success;
      if (accept) {
        success = await ThankYouPostService.approveSharingRequest(
          sharingRequest.id,
        );
      } else {
        success = await ThankYouPostService.rejectSharingRequest(
          sharingRequest.id,
        );
      }

      if (success) {
        // Mark notification as read
        await provider.markAsRead(notification.id);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              accept
                  ? 'Thank you post sharing request accepted!'
                  : 'Thank you post sharing request rejected.',
            ),
            backgroundColor: accept ? Colors.green : Colors.orange,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to ${accept ? 'accept' : 'reject'} sharing request for ${notification.title}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _handleNotificationTap(
    NotificationModel notification,
    NotificationProvider provider,
  ) async {
    // Mark as read if not already read
    if (!notification.isRead) {
      provider.markAsRead(notification.id);
    }

    try {
      // Navigate based on notification type
      switch (notification.type) {
        case 'donation_request':
          await Navigator.pushNamed(context, AppRoutes.matches);
          break;

        case 'match_status':
          final matchId = notification.data['matchId'];
          if (matchId != null) {
            await Navigator.pushNamed(
              context,
              AppRoutes.matchDetails,
              arguments: {'matchId': matchId},
            );
          } else {
            _showErrorMessage('Missing match information');
          }
          break;

        case 'chat_message':
          final chatRoomId = notification.data['chatRoomId'];
          final recipientId = notification.data['recipientId'];
          final recipientName = notification.data['recipientName'] ?? 'User';
          if (chatRoomId != null && recipientId != null) {
            await Navigator.pushNamed(
              context,
              AppRoutes.chat,
              arguments: {
                'chatRoomId': chatRoomId,
                'otherUserId': recipientId,
                'otherUserName': recipientName,
              },
            );
          } else {
            _showErrorMessage('Missing chat information');
          }
          break;

        case 'donation_expiry':
          final donationId = notification.data['donationId'];
          if (donationId != null) {
            await Navigator.pushNamed(
              context,
              AppRoutes.donationDetails,
              arguments: {'donationId': donationId},
            );
          } else {
            _showErrorMessage('Missing donation information');
          }
          break;

        case 'new_donation_nearby':
          await Navigator.pushNamed(context, AppRoutes.findFood);
          break;

        case 'feedback_request':
          await _handleFeedbackNavigation(notification);
          break;

        case 'advertisement_created':
          await Navigator.pushNamed(context, AppRoutes.advertisementList);
          break;

        case 'delivery_update':
          final matchId = notification.data['matchId'];
          if (matchId != null) {
            await Navigator.pushNamed(
              context,
              AppRoutes.matchDetails,
              arguments: {'matchId': matchId},
            );
          } else {
            _showErrorMessage('Missing delivery information');
          }
          break;

        case 'post_sharing_request':
          // For sharing requests, just show a message since the actions are handled by buttons
          _showInfoMessage(
            'Thank you post sharing request from ${notification.data['recipientName'] ?? 'recipient'}',
          );
          break;

        default:
          // Default notification display
          _showInfoMessage('Notification: ${notification.title}');
      }
    } catch (e) {
      _showErrorMessage('Failed to open page: $e');
    }
  }

  Future<void> _handleFeedbackNavigation(NotificationModel notification) async {
    final matchId = notification.data['matchId'];
    final feedbackType = notification.data['feedbackType'];

    if (matchId == null || feedbackType == null) {
      _showErrorMessage('Missing feedback information');
      return;
    }

    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 16),
                Text('Loading...'),
              ],
            ),
            duration: Duration(seconds: 1),
          ),
        );
      }

      // Load the match data
      final match = await DatabaseService().getMatch(matchId);

      if (match != null) {
        await Navigator.pushNamed(
          context,
          AppRoutes.feedback,
          arguments: {'match': match, 'feedbackType': feedbackType},
        );
      } else {
        _showErrorMessage('Match not found');
      }
    } catch (e) {
      _showErrorMessage('Failed to load match data');
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showInfoMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
    }
  }

  void _showNotificationOptions(
    NotificationModel notification,
    NotificationProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                notification.isRead
                    ? Icons.mark_email_unread
                    : Icons.mark_email_read,
              ),
              title: Text(
                notification.isRead ? 'Mark as Unread' : 'Mark as Read',
              ),
              onTap: () {
                Navigator.pop(context);
                if (notification.isRead) {
                  // TODO: Implement mark as unread
                } else {
                  provider.markAsRead(notification.id);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteDialog(notification, provider);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(
    NotificationModel notification,
    NotificationProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Notification'),
        content: Text(
          'Are you sure you want to delete "${notification.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.deleteNotification(notification.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog(NotificationProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Notifications'),
        content: const Text(
          'Are you sure you want to delete all notifications? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.clearAllNotifications(
                context.read<AuthProvider>().user!.uid,
              );
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
