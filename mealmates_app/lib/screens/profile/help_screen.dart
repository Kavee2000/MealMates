import 'package:flutter/material.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final List<FAQItem> _faqs = [
    FAQItem(
      question: 'How do I donate food?',
      answer: 'To donate food, go to your dashboard and tap "Add Surplus Food". Fill in the details about your food item including name, quantity, expiry date, and pickup location. Submit the donation and wait for recipients to request it.',
    ),
    FAQItem(
      question: 'How do I request food?',
      answer: 'Browse available donations on the home screen. Tap on any food item to view details. If you\'re interested, tap "Request Donation" and specify the quantity you need. The donor will review your request and accept or decline it.',
    ),
    FAQItem(
      question: 'What happens after my request is accepted?',
      answer: 'Once your request is accepted, you\'ll receive a notification. You can then contact the donor through the chat feature to arrange pickup details. Make sure to pick up the food before the expiry date.',
    ),
    FAQItem(
      question: 'How do I cancel a donation request?',
      answer: 'Go to the Matches section and find your pending request. Tap on it and select "Cancel Request". Note that you can only cancel requests that haven\'t been accepted yet.',
    ),
    FAQItem(
      question: 'What if the food is not as described?',
      answer: 'If the food doesn\'t match the description, contact the donor through the chat feature first. If the issue persists, you can report it through the app\'s support system.',
    ),
    FAQItem(
      question: 'How do I update my profile?',
      answer: 'Go to your Profile section and tap "Edit Profile". You can update your name, phone number, bio, and address. Don\'t forget to save your changes.',
    ),
    FAQItem(
      question: 'How do I change my password?',
      answer: 'Go to Settings > Change Password. A password reset link will be sent to your email address. Click the link to set a new password.',
    ),
    FAQItem(
      question: 'Can I donate expired food?',
      answer: 'No, you cannot donate expired food. All donations must have a valid expiry date that is at least 24 hours in the future. This ensures food safety for recipients.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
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
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.help_outline,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'How can we help you?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Find answers to common questions or contact our support team',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Quick Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionCard(
                          icon: Icons.chat,
                          title: 'Live Chat',
                          subtitle: 'Chat with support',
                          onTap: () => _startLiveChat(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickActionCard(
                          icon: Icons.email,
                          title: 'Email Support',
                          subtitle: 'Send us an email',
                          onTap: () => _sendEmail(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionCard(
                          icon: Icons.phone,
                          title: 'Call Support',
                          subtitle: 'Call us directly',
                          onTap: () => _callSupport(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickActionCard(
                          icon: Icons.feedback,
                          title: 'Send Feedback',
                          subtitle: 'Share your thoughts',
                          onTap: () => _sendFeedback(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Divider(height: 32),

            // FAQ Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._faqs.map((faq) => _buildFAQItem(faq)).toList(),
                ],
              ),
            ),

            const Divider(height: 32),

            // Contact Information
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contact Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildContactInfo(
                    icon: Icons.email,
                    title: 'Email',
                    subtitle: 'support@mealmates.com',
                    onTap: () => _sendEmail(),
                  ),
                  _buildContactInfo(
                    icon: Icons.phone,
                    title: 'Phone',
                    subtitle: '+1 (555) 123-4567',
                    onTap: () => _callSupport(),
                  ),
                  _buildContactInfo(
                    icon: Icons.access_time,
                    title: 'Support Hours',
                    subtitle: 'Monday - Friday: 9 AM - 6 PM EST',
                    onTap: null,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: const Color(0xFF4CAF50),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(FAQItem faq) {
    return ExpansionTile(
      title: Text(
        faq.question,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            faq.answer,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF4CAF50)),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
      trailing: onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
    );
  }

  void _startLiveChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Live Chat'),
        content: const Text('Live chat feature is coming soon! For now, please use email or phone support.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _sendEmail() {
    // TODO: Implement email sending
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening email client...'),
      ),
    );
  }

  void _callSupport() {
    // TODO: Implement phone call
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Initiating call...'),
      ),
    );
  }

  void _sendFeedback() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: const Text('Thank you for your feedback! We\'ll review it and get back to you soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({
    required this.question,
    required this.answer,
  });
}

