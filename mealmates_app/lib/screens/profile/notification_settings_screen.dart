import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  late SharedPreferences _prefs;
  bool _isLoading = true;

  // Notification preferences
  bool _donationRequests = true;
  bool _matchUpdates = true;
  bool _chatMessages = true;
  bool _donationExpiry = true;
  bool _nearbyDonations = true;
  bool _feedbackRequests = true;
  bool _advertisementUpdates = true;
  bool _deliveryUpdates = true;
  bool _communityMilestones = true;
  bool _weeklySummaries = true;
  bool _appUpdates = true;
  bool _maintenanceAlerts = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    try {
      _prefs = await SharedPreferences.getInstance();

      setState(() {
        _donationRequests = _prefs.getBool('notif_donation_requests') ?? true;
        _matchUpdates = _prefs.getBool('notif_match_updates') ?? true;
        _chatMessages = _prefs.getBool('notif_chat_messages') ?? true;
        _donationExpiry = _prefs.getBool('notif_donation_expiry') ?? true;
        _nearbyDonations = _prefs.getBool('notif_nearby_donations') ?? true;
        _feedbackRequests = _prefs.getBool('notif_feedback_requests') ?? true;
        _advertisementUpdates =
            _prefs.getBool('notif_advertisement_updates') ?? true;
        _deliveryUpdates = _prefs.getBool('notif_delivery_updates') ?? true;
        _communityMilestones =
            _prefs.getBool('notif_community_milestones') ?? true;
        _weeklySummaries = _prefs.getBool('notif_weekly_summaries') ?? true;
        _appUpdates = _prefs.getBool('notif_app_updates') ?? true;
        _maintenanceAlerts = _prefs.getBool('notif_maintenance_alerts') ?? true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveNotificationSetting(String key, bool value) async {
    try {
      await _prefs.setBool(key, value);
    } catch (e) {
      // Error saving notification setting
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(),
                  const SizedBox(height: 24),

                  // Donation & Matching Notifications
                  _buildSectionHeader('Donations & Matching'),
                  _buildNotificationTile(
                    'Donation Requests',
                    'Get notified when someone requests your donation',
                    Icons.notifications_active,
                    _donationRequests,
                    (value) {
                      setState(() {
                        _donationRequests = value;
                      });
                      _saveNotificationSetting(
                        'notif_donation_requests',
                        value,
                      );
                    },
                  ),
                  _buildNotificationTile(
                    'Match Updates',
                    'Get notified about match status changes',
                    Icons.swap_horiz,
                    _matchUpdates,
                    (value) {
                      setState(() {
                        _matchUpdates = value;
                      });
                      _saveNotificationSetting('notif_match_updates', value);
                    },
                  ),
                  _buildNotificationTile(
                    'Donation Expiry',
                    'Get reminded when your donations are about to expire',
                    Icons.schedule,
                    _donationExpiry,
                    (value) {
                      setState(() {
                        _donationExpiry = value;
                      });
                      _saveNotificationSetting('notif_donation_expiry', value);
                    },
                  ),
                  _buildNotificationTile(
                    'Nearby Donations',
                    'Get notified about new donations in your area',
                    Icons.location_on,
                    _nearbyDonations,
                    (value) {
                      setState(() {
                        _nearbyDonations = value;
                      });
                      _saveNotificationSetting('notif_nearby_donations', value);
                    },
                  ),

                  const SizedBox(height: 24),

                  // Communication Notifications
                  _buildSectionHeader('Communication'),
                  _buildNotificationTile(
                    'Chat Messages',
                    'Get notified about new messages in your chats',
                    Icons.chat,
                    _chatMessages,
                    (value) {
                      setState(() {
                        _chatMessages = value;
                      });
                      _saveNotificationSetting('notif_chat_messages', value);
                    },
                  ),
                  _buildNotificationTile(
                    'Feedback Requests',
                    'Get reminded to provide feedback after completed matches',
                    Icons.rate_review,
                    _feedbackRequests,
                    (value) {
                      setState(() {
                        _feedbackRequests = value;
                      });
                      _saveNotificationSetting(
                        'notif_feedback_requests',
                        value,
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Advertisement & Delivery Notifications
                  _buildSectionHeader('Advertisements & Delivery'),
                  _buildNotificationTile(
                    'Advertisement Updates',
                    'Get notified about your advertisement inquiries and updates',
                    Icons.campaign,
                    _advertisementUpdates,
                    (value) {
                      setState(() {
                        _advertisementUpdates = value;
                      });
                      _saveNotificationSetting(
                        'notif_advertisement_updates',
                        value,
                      );
                    },
                  ),
                  _buildNotificationTile(
                    'Delivery Updates',
                    'Get notified about delivery status changes',
                    Icons.local_shipping,
                    _deliveryUpdates,
                    (value) {
                      setState(() {
                        _deliveryUpdates = value;
                      });
                      _saveNotificationSetting('notif_delivery_updates', value);
                    },
                  ),

                  const SizedBox(height: 24),

                  // Community & App Notifications
                  _buildSectionHeader('Community & App'),
                  _buildNotificationTile(
                    'Community Milestones',
                    'Get notified about your achievements and milestones',
                    Icons.emoji_events,
                    _communityMilestones,
                    (value) {
                      setState(() {
                        _communityMilestones = value;
                      });
                      _saveNotificationSetting(
                        'notif_community_milestones',
                        value,
                      );
                    },
                  ),
                  _buildNotificationTile(
                    'Weekly Summaries',
                    'Get a weekly summary of your activity and impact',
                    Icons.analytics,
                    _weeklySummaries,
                    (value) {
                      setState(() {
                        _weeklySummaries = value;
                      });
                      _saveNotificationSetting('notif_weekly_summaries', value);
                    },
                  ),
                  _buildNotificationTile(
                    'App Updates',
                    'Get notified about new features and app updates',
                    Icons.system_update,
                    _appUpdates,
                    (value) {
                      setState(() {
                        _appUpdates = value;
                      });
                      _saveNotificationSetting('notif_app_updates', value);
                    },
                  ),
                  _buildNotificationTile(
                    'Maintenance Alerts',
                    'Get notified about scheduled maintenance and outages',
                    Icons.build,
                    _maintenanceAlerts,
                    (value) {
                      setState(() {
                        _maintenanceAlerts = value;
                      });
                      _saveNotificationSetting(
                        'notif_maintenance_alerts',
                        value,
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Quick Actions
                  _buildQuickActions(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications, color: AppColors.primary, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Notification Preferences',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose which notifications you want to receive. You can change these settings anytime.',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildNotificationTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        secondary: Icon(icon, color: AppColors.primary, size: 24),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _enableAllNotifications,
                    icon: const Icon(Icons.notifications_active),
                    label: const Text('Enable All'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _disableAllNotifications,
                    icon: const Icon(Icons.notifications_off),
                    label: const Text('Disable All'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _enableAllNotifications() {
    setState(() {
      _donationRequests = true;
      _matchUpdates = true;
      _chatMessages = true;
      _donationExpiry = true;
      _nearbyDonations = true;
      _feedbackRequests = true;
      _advertisementUpdates = true;
      _deliveryUpdates = true;
      _communityMilestones = true;
      _weeklySummaries = true;
      _appUpdates = true;
      _maintenanceAlerts = true;
    });

    // Save all settings
    _saveNotificationSetting('notif_donation_requests', true);
    _saveNotificationSetting('notif_match_updates', true);
    _saveNotificationSetting('notif_chat_messages', true);
    _saveNotificationSetting('notif_donation_expiry', true);
    _saveNotificationSetting('notif_nearby_donations', true);
    _saveNotificationSetting('notif_feedback_requests', true);
    _saveNotificationSetting('notif_advertisement_updates', true);
    _saveNotificationSetting('notif_delivery_updates', true);
    _saveNotificationSetting('notif_community_milestones', true);
    _saveNotificationSetting('notif_weekly_summaries', true);
    _saveNotificationSetting('notif_app_updates', true);
    _saveNotificationSetting('notif_maintenance_alerts', true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications enabled'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _disableAllNotifications() {
    setState(() {
      _donationRequests = false;
      _matchUpdates = false;
      _chatMessages = false;
      _donationExpiry = false;
      _nearbyDonations = false;
      _feedbackRequests = false;
      _advertisementUpdates = false;
      _deliveryUpdates = false;
      _communityMilestones = false;
      _weeklySummaries = false;
      _appUpdates = false;
      _maintenanceAlerts = false;
    });

    // Save all settings
    _saveNotificationSetting('notif_donation_requests', false);
    _saveNotificationSetting('notif_match_updates', false);
    _saveNotificationSetting('notif_chat_messages', false);
    _saveNotificationSetting('notif_donation_expiry', false);
    _saveNotificationSetting('notif_nearby_donations', false);
    _saveNotificationSetting('notif_feedback_requests', false);
    _saveNotificationSetting('notif_advertisement_updates', false);
    _saveNotificationSetting('notif_delivery_updates', false);
    _saveNotificationSetting('notif_community_milestones', false);
    _saveNotificationSetting('notif_weekly_summaries', false);
    _saveNotificationSetting('notif_app_updates', false);
    _saveNotificationSetting('notif_maintenance_alerts', false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications disabled'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
