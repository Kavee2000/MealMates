import 'package:flutter/material.dart';
import '../../config/routes.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_wrapper.dart';
import '../../l10n/app_localizations.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.primaryContainer,
            ],
          ),
        ),
        child: SafeArea(
          child: ResponsiveWrapper(
            mobile: _buildMobileLayout(l10n),
            tablet: _buildTabletLayout(l10n),
            desktop: _buildDesktopLayout(l10n),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(AppLocalizations l10n) {
    return Builder(
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Logo and Title
              _buildLogo(100),
              const SizedBox(height: 24),
              _buildAppTitle(32, l10n),
              const SizedBox(height: 12),
              _buildTagline(16, l10n),
              const SizedBox(height: 16),
              _buildDescription(l10n),

              const SizedBox(height: 32),

              // Features - More compact
              _buildFeature(
                icon: Icons.share,
                title: 'Donate Surplus Food',
                description: 'Share your excess food with those who need it',
              ),
              const SizedBox(height: 12),
              _buildFeature(
                icon: Icons.search,
                title: 'Find Food Donations',
                description: 'Discover fresh food from donors in your area',
              ),
              const SizedBox(height: 12),
              _buildFeature(
                icon: Icons.security,
                title: 'Safe & Secure',
                description: 'Trusted community with verified users',
              ),

              const SizedBox(height: 32),

              // Action Buttons
              CustomButton(
                text: 'Get Started',
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
                },
                icon: Icons.arrow_forward,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.auth);
                },
                child: const Text(
                  'I already have an account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabletLayout(AppLocalizations l10n) {
    return Builder(
      builder: (context) => ResponsiveContainer(
        maxWidth: 800,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // Logo and Title
                _buildLogo(120),
                const SizedBox(height: 24),
                _buildAppTitle(36, l10n),
                const SizedBox(height: 16),
                _buildTagline(18, l10n),
                const SizedBox(height: 16),
                _buildDescription(l10n),

                const SizedBox(height: 32),

                // Features - Horizontal Layout
                Row(
                  children: [
                    Expanded(
                      child: _buildFeature(
                        icon: Icons.share,
                        title: 'Donate Surplus Food',
                        description:
                            'Share your excess food with those who need it',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildFeature(
                        icon: Icons.search,
                        title: 'Find Food Donations',
                        description:
                            'Discover fresh food from donors in your area',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildFeature(
                        icon: Icons.security,
                        title: 'Safe & Secure',
                        description: 'Trusted community with verified users',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Action Buttons
                SizedBox(
                  width: 300,
                  child: CustomButton(
                    text: 'Get Started',
                    onPressed: () {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.onboarding,
                      );
                    },
                    icon: Icons.arrow_forward,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, AppRoutes.auth);
                  },
                  child: const Text(
                    'I already have an account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(AppLocalizations l10n) {
    return Builder(
      builder: (context) => ResponsiveContainer(
        maxWidth: 1200,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(48),
            child: Row(
              children: [
                // Left Side - Content
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      _buildLogo(140),
                      const SizedBox(height: 32),
                      _buildAppTitle(42, l10n),
                      const SizedBox(height: 16),
                      _buildTagline(20, l10n),
                      const SizedBox(height: 24),
                      _buildDescription(l10n),
                      const SizedBox(height: 40),

                      // Action Buttons
                      Row(
                        children: [
                          SizedBox(
                            width: 180,
                            child: CustomButton(
                              text: 'Get Started',
                              onPressed: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  AppRoutes.onboarding,
                                );
                              },
                              icon: Icons.arrow_forward,
                            ),
                          ),
                          const SizedBox(width: 20),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.auth,
                              );
                            },
                            child: const Text(
                              'I already have an account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),

                const SizedBox(width: 60),

                // Right Side - Features
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      _buildFeature(
                        icon: Icons.share,
                        title: 'Donate Surplus Food',
                        description:
                            'Share your excess food with those who need it',
                      ),
                      const SizedBox(height: 24),
                      _buildFeature(
                        icon: Icons.search,
                        title: 'Find Food Donations',
                        description:
                            'Discover fresh food from donors in your area',
                      ),
                      const SizedBox(height: 24),
                      _buildFeature(
                        icon: Icons.security,
                        title: 'Safe & Secure',
                        description: 'Trusted community with verified users',
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Icon(Icons.restaurant, size: size * 0.5, color: Colors.white),
    );
  }

  Widget _buildAppTitle(double fontSize, AppLocalizations l10n) {
    return Text(
      l10n.appTitle,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildTagline(double fontSize, AppLocalizations l10n) {
    return Text(
      l10n.connectingCommunities,
      style: TextStyle(fontSize: fontSize, color: Colors.white70),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription(AppLocalizations l10n) {
    return Text(
      l10n.welcomeToMealMates,
      style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.3),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildFeature({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
