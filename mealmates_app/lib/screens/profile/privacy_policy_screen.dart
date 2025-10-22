import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              'Information We Collect',
              [
                'Personal Information: Name, email address, phone number, and location data when you create an account.',
                'Food Donation Data: Details about food items you donate or request, including photos and descriptions.',
                'Usage Data: Information about how you use our app, including features accessed and interactions.',
                'Device Information: Device type, operating system, and app version for technical support.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'How We Use Your Information',
              [
                'To provide and improve our food donation matching services.',
                'To connect donors with recipients in your local area.',
                'To send notifications about donation matches and app updates.',
                'To analyze usage patterns and improve app functionality.',
                'To provide customer support and respond to your inquiries.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Information Sharing',
              [
                'We share your contact information with matched donors/recipients to facilitate food exchanges.',
                'We may share aggregated, anonymized data for research and improvement purposes.',
                'We do not sell your personal information to third parties.',
                'We may share information if required by law or to protect our rights and safety.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Data Security',
              [
                'We use industry-standard encryption to protect your personal information.',
                'Your data is stored securely on Firebase servers with proper access controls.',
                'We regularly review and update our security measures.',
                'We recommend using strong passwords and keeping your app updated.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Your Rights',
              [
                'You can access and update your personal information in the app settings.',
                'You can delete your account and associated data at any time.',
                'You can opt out of non-essential notifications in your preferences.',
                'You can request a copy of your data or have it deleted by contacting us.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Contact Us',
              [
                'If you have questions about this Privacy Policy, please contact us at:',
                'Email: privacy@mealmates.app',
                'Address: MealMates Support Team',
                'Last updated: ${DateTime.now().year}',
              ],
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'By using MealMates, you agree to the collection and use of information in accordance with this Privacy Policy.',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4CAF50),
          ),
        ),
        const SizedBox(height: 12),
        ...points.map((point) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: Text(
                  point,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }
}
