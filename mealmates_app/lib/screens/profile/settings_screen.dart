import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../l10n/app_localizations.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_service_screen.dart';
import 'feedback_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _locationEnabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Settings
            _buildSectionHeader(l10n.account),
            _buildSettingsTile(
              icon: Icons.person,
              title: l10n.editProfile,
              subtitle: l10n.updatePersonalInfo,
              onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
            ),
            _buildSettingsTile(
              icon: Icons.lock,
              title: l10n.changePassword,
              subtitle: l10n.updatePassword,
              onTap: () => _showChangePasswordDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.verified_user,
              title: l10n.accountVerification,
              subtitle: l10n.verifyAccount,
              onTap: () => _showVerificationDialog(),
            ),

            const Divider(height: 32),

            // Notifications
            _buildSectionHeader(l10n.notifications),
            SwitchListTile(
              title: Text(l10n.enableNotifications),
              subtitle: Text(l10n.receiveNotifications),
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
              secondary: const Icon(Icons.notifications),
            ),
            if (_notificationsEnabled) ...[
              SwitchListTile(
                title: const Text('Email Notifications'),
                subtitle: const Text('Receive notifications via email'),
                value: _emailNotifications,
                onChanged: (value) {
                  setState(() {
                    _emailNotifications = value;
                  });
                },
                secondary: const Icon(Icons.email),
              ),
              SwitchListTile(
                title: const Text('Push Notifications'),
                subtitle: const Text('Receive notifications on your device'),
                value: _pushNotifications,
                onChanged: (value) {
                  setState(() {
                    _pushNotifications = value;
                  });
                },
                secondary: const Icon(Icons.phone_android),
              ),
            ],

            const Divider(height: 32),

            // Privacy & Security
            _buildSectionHeader('Privacy & Security'),
            SwitchListTile(
              title: const Text('Location Services'),
              subtitle: const Text('Allow access to your location'),
              value: _locationEnabled,
              onChanged: (value) {
                setState(() {
                  _locationEnabled = value;
                });
              },
              secondary: const Icon(Icons.location_on),
            ),
            _buildSettingsTile(
              icon: Icons.privacy_tip,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              onTap: () => _showPrivacyPolicy(),
            ),
            _buildSettingsTile(
              icon: Icons.description,
              title: 'Terms of Service',
              subtitle: 'Read our terms of service',
              onTap: () => _showTermsOfService(),
            ),

            const Divider(height: 32),

            // App Settings
            _buildSectionHeader('App Settings'),
            Consumer<LanguageProvider>(
              builder: (context, languageProvider, child) {
                return ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  subtitle: Text(
                    languageProvider.getLanguageName(
                      languageProvider.currentLanguageCode,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => _showLanguageDialog(),
                );
              },
            ),
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Use dark theme'),
                  value: themeProvider.isDarkMode,
                  onChanged: (value) {
                    themeProvider.setDarkMode(value);
                  },
                  secondary: const Icon(Icons.dark_mode),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.storage,
              title: 'Clear Cache',
              subtitle: 'Free up storage space',
              onTap: () => _showClearCacheDialog(),
            ),

            const Divider(height: 32),

            // Support
            _buildSectionHeader('Support'),
            _buildSettingsTile(
              icon: Icons.help,
              title: 'Help & Support',
              subtitle: 'Get help and contact support',
              onTap: () => Navigator.pushNamed(context, AppRoutes.help),
            ),
            _buildSettingsTile(
              icon: Icons.feedback,
              title: 'Send Feedback',
              subtitle: 'Share your thoughts with us',
              onTap: () => _showFeedbackDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.star,
              title: 'Rate App',
              subtitle: 'Rate us on app store',
              onTap: () => _rateApp(),
            ),

            const Divider(height: 32),

            // About
            _buildSectionHeader('About'),
            _buildSettingsTile(
              icon: Icons.info,
              title: 'About MealMates',
              subtitle: 'Version 1.0.0',
              onTap: () => _showAboutDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.update,
              title: 'Check for Updates',
              subtitle: 'Check for app updates',
              onTap: () => _checkForUpdates(),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: const Text(
          'A password reset link will be sent to your email address.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.forgotPassword);
            },
            child: const Text('Send Reset Link'),
          ),
        ],
      ),
    );
  }

  void _showVerificationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Account Verification'),
        content: const Text(
          'Your account verification status will be checked.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement verification logic
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Verification request sent!')),
              );
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return AlertDialog(
            title: Text(l10n.selectLanguage),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  title: Text(l10n.english),
                  value: 'en',
                  groupValue: languageProvider.currentLanguageCode,
                  onChanged: (value) {
                    languageProvider.changeLanguage(value!);
                    Navigator.pop(context);
                  },
                ),
                RadioListTile<String>(
                  title: Text(l10n.sinhala),
                  value: 'si',
                  groupValue: languageProvider.currentLanguageCode,
                  onChanged: (value) {
                    languageProvider.changeLanguage(value!);
                    Navigator.pop(context);
                  },
                ),
                RadioListTile<String>(
                  title: Text(l10n.tamil),
                  value: 'ta',
                  groupValue: languageProvider.currentLanguageCode,
                  onChanged: (value) {
                    languageProvider.changeLanguage(value!);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will clear all cached data. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement cache clearing
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FeedbackScreen()),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'MealMates',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.favorite, color: Color(0xFF4CAF50)),
      children: const [
        Text(
          'MealMates is a food donation and matching platform that connects donors with recipients to reduce food waste and help those in need.',
        ),
      ],
    );
  }

  void _showPrivacyPolicy() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
    );
  }

  void _showTermsOfService() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TermsOfServiceScreen()),
    );
  }

  void _rateApp() {
    // TODO: Implement app store rating
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Redirecting to app store...')),
    );
  }

  void _checkForUpdates() {
    // TODO: Implement update check
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Checking for updates...')));
  }
}
