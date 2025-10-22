import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
              'Acceptance of Terms',
              [
                'By downloading, installing, or using the MealMates app, you agree to be bound by these Terms of Service.',
                'If you do not agree to these terms, please do not use our service.',
                'We reserve the right to modify these terms at any time, and continued use constitutes acceptance of changes.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Service Description',
              [
                'MealMates is a platform that connects food donors with recipients to reduce food waste and help those in need.',
                'We facilitate the matching process but are not responsible for the actual food exchange between users.',
                'Users are responsible for ensuring food safety and quality standards.',
                'We do not guarantee the availability of donations or successful matches.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'User Responsibilities',
              [
                'Provide accurate and up-to-date information in your profile.',
                'Ensure food donations are safe, fresh, and properly stored.',
                'Respect other users and maintain appropriate communication.',
                'Follow local health and safety regulations for food handling.',
                'Report any inappropriate behavior or unsafe food to our support team.',
                'Do not use the app for commercial purposes without permission.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Food Safety',
              [
                'All food donations must be safe for consumption and within expiration dates.',
                'Donors are responsible for proper food storage and handling.',
                'Recipients should inspect food before consumption.',
                'We are not liable for any food-related illnesses or issues.',
                'Users should follow proper food safety guidelines and local regulations.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Prohibited Activities',
              [
                'Posting false or misleading information about food donations.',
                'Harassment, abuse, or inappropriate behavior towards other users.',
                'Using the app for illegal activities or commercial purposes.',
                'Attempting to hack, disrupt, or damage the app or its services.',
                'Sharing personal information of other users without consent.',
                'Posting inappropriate, offensive, or harmful content.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Account Termination',
              [
                'We reserve the right to suspend or terminate accounts that violate these terms.',
                'Users may delete their accounts at any time through app settings.',
                'Upon termination, your data will be deleted according to our privacy policy.',
                'We may retain certain information as required by law or for legitimate business purposes.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Limitation of Liability',
              [
                'MealMates is provided "as is" without warranties of any kind.',
                'We are not liable for any damages arising from use of the service.',
                'We do not guarantee the accuracy or reliability of user-generated content.',
                'Users participate in food exchanges at their own risk.',
                'Our liability is limited to the maximum extent permitted by law.',
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Contact Information',
              [
                'For questions about these Terms of Service, please contact us:',
                'Email: support@mealmates.app',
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
                'By using MealMates, you acknowledge that you have read, understood, and agree to be bound by these Terms of Service.',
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
