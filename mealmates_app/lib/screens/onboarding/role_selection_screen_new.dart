import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/colors.dart';
import '../../widgets/mealmates_logo.dart';
import '../../providers/auth_provider.dart';
import '../../utils/enhanced_responsive.dart';
import '../../config/app_config.dart';

/// Professional role selection screen with modern design
/// Allows users to choose between donor and recipient roles
class ProfessionalRoleSelectionScreen extends StatefulWidget {
  const ProfessionalRoleSelectionScreen({super.key});

  @override
  State<ProfessionalRoleSelectionScreen> createState() =>
      _ProfessionalRoleSelectionScreenState();
}

class _ProfessionalRoleSelectionScreenState
    extends State<ProfessionalRoleSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  String? _selectedRole;

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();

    // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _selectRole(String role) {
    setState(() {
      _selectedRole = role;
    });
  }

  void _continue() async {
    if (_selectedRole != null) {
      // Store the selected role in AuthProvider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.setUserRole(_selectedRole!);

      // If user is already logged in, update Firestore immediately
      if (authProvider.user != null) {
        AppLogger.debug(
          'User already logged in, updating Firestore with role: $_selectedRole',
        );
        try {
          await _firestore
              .collection('users')
              .doc(authProvider.user!.uid)
              .update({
                'role': _selectedRole!,
                'updatedAt': FieldValue.serverTimestamp(),
              });
          AppLogger.debug('Role updated in Firestore successfully');
        } catch (e) {
          AppLogger.error('Error updating role in Firestore', e);
        }
      }

      // Navigate to authentication screen (sign-in/sign-up)
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/auth');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EnhancedResponsive.getPadding(
              context,
              base: const EdgeInsets.all(24),
              xs: const EdgeInsets.all(16),
              sm: const EdgeInsets.all(20),
              md: const EdgeInsets.all(28),
              lg: const EdgeInsets.all(32),
              onePlusNordCE2: const EdgeInsets.all(26),
            ),
            child: Column(
              children: [
                // Header
                AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Column(
                        children: [
                          SizedBox(
                            height: EnhancedResponsive.getSpacing(
                              context,
                              base: 20.0,
                              xs: 16.0,
                              sm: 18.0,
                              md: 24.0,
                              lg: 28.0,
                              onePlusNordCE2: 22.0,
                            ),
                          ),
                          MealMatesLogo(
                            size: EnhancedResponsive.getWidth(
                              context,
                              base: 80.0,
                              xs: 60.0,
                              sm: 70.0,
                              md: 90.0,
                              lg: 100.0,
                              onePlusNordCE2: 85.0,
                            ),
                            showText: true,
                          ),
                          SizedBox(
                            height: EnhancedResponsive.getSpacing(
                              context,
                              base: 40.0,
                              xs: 30.0,
                              sm: 35.0,
                              md: 50.0,
                              lg: 60.0,
                              onePlusNordCE2: 45.0,
                            ),
                          ),
                          Text(
                            'Choose Your Role',
                            style: TextStyle(
                              fontSize: EnhancedResponsive.getFontSize(
                                context,
                                base: 32.0,
                                xs: 24.0,
                                sm: 28.0,
                                md: 36.0,
                                lg: 40.0,
                                onePlusNordCE2: 34.0,
                              ),
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              letterSpacing: EnhancedResponsive.getSpacing(
                                context,
                                base: 0.5,
                                xs: 0.3,
                                sm: 0.4,
                                md: 0.6,
                                lg: 0.7,
                                onePlusNordCE2: 0.55,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: EnhancedResponsive.getSpacing(
                              context,
                              base: 16.0,
                              xs: 12.0,
                              sm: 14.0,
                              md: 20.0,
                              lg: 24.0,
                              onePlusNordCE2: 18.0,
                            ),
                          ),
                          Text(
                            'How would you like to participate in our community?',
                            style: TextStyle(
                              fontSize: EnhancedResponsive.getFontSize(
                                context,
                                base: 18.0,
                                xs: 16.0,
                                sm: 17.0,
                                md: 20.0,
                                lg: 22.0,
                                onePlusNordCE2: 19.0,
                              ),
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(
                  height: EnhancedResponsive.getSpacing(
                    context,
                    base: 60.0,
                    xs: 40.0,
                    sm: 50.0,
                    md: 70.0,
                    lg: 80.0,
                    onePlusNordCE2: 65.0,
                  ),
                ),

                // Role selection cards
                AnimatedBuilder(
                  animation: _slideAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _slideAnimation.value),
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Column(
                          children: [
                            // Donor card
                            _buildRoleCard(
                              title: 'I\'m a Donor',
                              subtitle: 'I want to share food',
                              description:
                                  'Help reduce food waste by sharing excess food with those in need.',
                              icon: Icons.share,
                              color: AppColors.primary,
                              role: 'donor',
                              isSelected: _selectedRole == 'donor',
                            ),

                            SizedBox(
                              height: EnhancedResponsive.getSpacing(
                                context,
                                base: 24.0,
                                xs: 20.0,
                                sm: 22.0,
                                md: 28.0,
                                lg: 32.0,
                                onePlusNordCE2: 26.0,
                              ),
                            ),

                            // Recipient card
                            _buildRoleCard(
                              title: 'I\'m a Recipient',
                              subtitle: 'I need food assistance',
                              description:
                                  'Find and receive food donations from generous community members.',
                              icon: Icons.food_bank,
                              color: AppColors.secondary,
                              role: 'recipient',
                              isSelected: _selectedRole == 'recipient',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(
                  height: EnhancedResponsive.getSpacing(
                    context,
                    base: 40.0,
                    xs: 30.0,
                    sm: 35.0,
                    md: 50.0,
                    lg: 60.0,
                    onePlusNordCE2: 45.0,
                  ),
                ),

                // Continue button
                AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: SizedBox(
                        width: double.infinity,
                        height: EnhancedResponsive.getButtonHeight(context),
                        child: ElevatedButton(
                          onPressed: _selectedRole != null ? _continue : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                EnhancedResponsive.getBorderRadius(
                                  context,
                                  base: 16.0,
                                  xs: 12.0,
                                  sm: 14.0,
                                  md: 18.0,
                                  lg: 20.0,
                                  onePlusNordCE2: 17.0,
                                ),
                              ),
                            ),
                            elevation: _selectedRole != null ? 4 : 0,
                          ),
                          child: Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: EnhancedResponsive.getFontSize(
                                context,
                                base: 18.0,
                                xs: 16.0,
                                sm: 17.0,
                                md: 20.0,
                                lg: 22.0,
                                onePlusNordCE2: 19.0,
                              ),
                              fontWeight: FontWeight.w600,
                              letterSpacing: EnhancedResponsive.getSpacing(
                                context,
                                base: 0.5,
                                xs: 0.3,
                                sm: 0.4,
                                md: 0.6,
                                lg: 0.7,
                                onePlusNordCE2: 0.55,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(
                  height: EnhancedResponsive.getSpacing(
                    context,
                    base: 20.0,
                    xs: 16.0,
                    sm: 18.0,
                    md: 24.0,
                    lg: 28.0,
                    onePlusNordCE2: 22.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required String role,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _selectRole(role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? color.withOpacity(0.2)
                  : Colors.black.withOpacity(0.05),
              blurRadius: isSelected ? 20 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isSelected ? color : color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 30,
                color: isSelected ? Colors.white : color,
              ),
            ),

            const SizedBox(width: 20),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? color : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // Selection indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? color : AppColors.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
