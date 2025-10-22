// =============================================================================
// SPLASH SCREEN - APP LAUNCH SCREEN
// =============================================================================
// This screen is shown when the app starts, featuring animated logo,
// gradient background, and smooth transitions to the next screen.
//
// KEY FEATURES:
// - Animated logo with scale and opacity effects
// - Gradient background with smooth transitions
// - Text animations and slide effects
// - Automatic navigation to next screen
// - Status bar styling
// - Responsive design
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Animation duration: Line 50 (change Duration(milliseconds: 2000))
// - Splash delay: Line 60 (change Duration(seconds: 3))
// - Logo size: Line 70 (change scale values)
// - Background colors: Lines 80-90 (change gradient colors)
// - App name: Line 100 (change 'MealMates' to different name)
// - Add new animations: Add new animation effects
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../widgets/mealmates_logo.dart';
import '../config/colors.dart';
import '../utils/enhanced_responsive.dart';
import '../providers/auth_provider.dart';
import '../config/app_config.dart';

/// Professional splash screen with modern design
/// Features animated logo, gradient background, and smooth transitions
class ProfessionalSplashScreen extends StatefulWidget {
  const ProfessionalSplashScreen({super.key});

  @override
  State<ProfessionalSplashScreen> createState() =>
      _ProfessionalSplashScreenState();
}

class _ProfessionalSplashScreenState extends State<ProfessionalSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _backgroundController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _textOpacityAnimation;
  late Animation<double> _textSlideAnimation;

  @override
  void initState() {
    super.initState();

    // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _initializeAnimations();
    _startAnimations();
    _navigateToNext();
  }

  void _initializeAnimations() {
    // Logo animations
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _logoOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    // Text animations
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _textOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    _textSlideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );

    // Background animation
    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
  }

  void _startAnimations() async {
    await _backgroundController.forward();
    await _logoController.forward();
    await _textController.forward();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  Future<void> _navigateToNext() async {
    try {
      await Future.delayed(Duration(seconds: AppConfig.splashDurationSeconds));

      if (mounted) {
        // Check authentication state
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        // Wait for auth provider to initialize with configurable timeout
        int attempts = 0;
        final maxAttempts = AppConfig.roleLoadingTimeoutMs ~/ 100;
        while (authProvider.isLoading && attempts < maxAttempts) {
          await Future.delayed(const Duration(milliseconds: 100));
          attempts++;
        }

        AppLogger.debug(
          'Splash screen navigation - User: ${authProvider.user?.email}, Role: ${authProvider.selectedRole}',
        );

        // Check if user is properly authenticated and has a role
        if (mounted) {
          if (authProvider.user != null && authProvider.selectedRole != null) {
            // User is logged in and has a role, go to dashboard
            final route = authProvider.selectedRole == 'donor'
                ? '/donor'
                : '/recipient';
            AppLogger.debug(
              'Navigating to $route for role: ${authProvider.selectedRole}',
            );
            Navigator.of(context).pushReplacementNamed(route);
          } else if (authProvider.user != null &&
              authProvider.selectedRole == null) {
            // User is logged in but no role, go to role selection
            AppLogger.debug(
              'User logged in but no role, going to role selection',
            );
            Navigator.of(context).pushReplacementNamed('/role');
          } else {
            // User not logged in, go to onboarding
            AppLogger.debug('No user logged in, going to onboarding');
            Navigator.of(context).pushReplacementNamed('/onboarding');
          }
        }
      }
    } catch (e) {
      AppLogger.error('Error in splash navigation', e);
      // Fallback to onboarding if there's an error
      if (mounted) {
        try {
          Navigator.of(context).pushReplacementNamed('/onboarding');
        } catch (navError) {
          AppLogger.error('Navigation error', navError);
          // If even fallback fails, just continue
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primaryDark,
                  AppColors.primaryLight,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Background pattern
                _buildBackgroundPattern(),

                // Main content
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo with animations
                      AnimatedBuilder(
                        animation: _logoController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _logoScaleAnimation.value,
                            child: Opacity(
                              opacity: _logoOpacityAnimation.value,
                              child: Container(
                                padding: EnhancedResponsive.getPadding(
                                  context,
                                  base: const EdgeInsets.all(20),
                                  xs: const EdgeInsets.all(16),
                                  sm: const EdgeInsets.all(18),
                                  md: const EdgeInsets.all(24),
                                  lg: const EdgeInsets.all(28),
                                  onePlusNordCE2: const EdgeInsets.all(22),
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.1),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: EnhancedResponsive.getSpacing(
                                        context,
                                        base: 20.0,
                                        xs: 16.0,
                                        sm: 18.0,
                                        md: 24.0,
                                        lg: 28.0,
                                        onePlusNordCE2: 22.0,
                                      ),
                                      spreadRadius:
                                          EnhancedResponsive.getSpacing(
                                            context,
                                            base: 5.0,
                                            xs: 4.0,
                                            sm: 4.5,
                                            md: 6.0,
                                            lg: 7.0,
                                            onePlusNordCE2: 5.5,
                                          ),
                                    ),
                                  ],
                                ),
                                child: MealMatesLogo(
                                  size: EnhancedResponsive.getWidth(
                                    context,
                                    base: 120.0,
                                    xs: 100.0,
                                    sm: 110.0,
                                    md: 140.0,
                                    lg: 160.0,
                                    onePlusNordCE2: 130.0,
                                  ),
                                  primaryColor: Colors.white,
                                  secondaryColor: Colors.white.withOpacity(0.9),
                                  showText: false,
                                ),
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

                      // App name with animations
                      AnimatedBuilder(
                        animation: _textController,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _textSlideAnimation.value),
                            child: Opacity(
                              opacity: _textOpacityAnimation.value,
                              child: Column(
                                children: [
                                  Text(
                                    'MealMates',
                                    style: TextStyle(
                                      fontSize: EnhancedResponsive.getFontSize(
                                        context,
                                        base: 42.0,
                                        xs: 32.0,
                                        sm: 36.0,
                                        md: 48.0,
                                        lg: 54.0,
                                        onePlusNordCE2: 44.0,
                                      ),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing:
                                          EnhancedResponsive.getSpacing(
                                            context,
                                            base: 3.0,
                                            xs: 2.0,
                                            sm: 2.5,
                                            md: 3.5,
                                            lg: 4.0,
                                            onePlusNordCE2: 3.2,
                                          ),
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black26,
                                          offset: Offset(2, 2),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: EnhancedResponsive.getSpacing(
                                      context,
                                      base: 12.0,
                                      xs: 8.0,
                                      sm: 10.0,
                                      md: 16.0,
                                      lg: 20.0,
                                      onePlusNordCE2: 14.0,
                                    ),
                                  ),
                                  Text(
                                    'Share Food, Share Love',
                                    style: TextStyle(
                                      fontSize: EnhancedResponsive.getFontSize(
                                        context,
                                        base: 18.0,
                                        xs: 14.0,
                                        sm: 16.0,
                                        md: 20.0,
                                        lg: 22.0,
                                        onePlusNordCE2: 19.0,
                                      ),
                                      color: Colors.white.withOpacity(0.9),
                                      fontStyle: FontStyle.italic,
                                      letterSpacing:
                                          EnhancedResponsive.getSpacing(
                                            context,
                                            base: 1.5,
                                            xs: 1.0,
                                            sm: 1.2,
                                            md: 1.8,
                                            lg: 2.0,
                                            onePlusNordCE2: 1.6,
                                          ),
                                      fontWeight: FontWeight.w300,
                                    ),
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
                          base: 60.0,
                          xs: 40.0,
                          sm: 50.0,
                          md: 70.0,
                          lg: 80.0,
                          onePlusNordCE2: 65.0,
                        ),
                      ),

                      // Loading indicator
                      AnimatedBuilder(
                        animation: _textController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _textOpacityAnimation.value,
                            child: Column(
                              children: [
                                SizedBox(
                                  width: EnhancedResponsive.getWidth(
                                    context,
                                    base: 30.0,
                                    xs: 24.0,
                                    sm: 27.0,
                                    md: 36.0,
                                    lg: 40.0,
                                    onePlusNordCE2: 32.0,
                                  ),
                                  height: EnhancedResponsive.getHeight(
                                    context,
                                    base: 30.0,
                                    xs: 24.0,
                                    sm: 27.0,
                                    md: 36.0,
                                    lg: 40.0,
                                    onePlusNordCE2: 32.0,
                                  ),
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white.withOpacity(0.8),
                                    ),
                                    strokeWidth: EnhancedResponsive.getSpacing(
                                      context,
                                      base: 3.0,
                                      xs: 2.5,
                                      sm: 2.8,
                                      md: 3.5,
                                      lg: 4.0,
                                      onePlusNordCE2: 3.2,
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
                                  'Loading...',
                                  style: TextStyle(
                                    fontSize: EnhancedResponsive.getFontSize(
                                      context,
                                      base: 16.0,
                                      xs: 14.0,
                                      sm: 15.0,
                                      md: 18.0,
                                      lg: 20.0,
                                      onePlusNordCE2: 17.0,
                                    ),
                                    color: Colors.white.withOpacity(0.8),
                                    fontWeight: FontWeight.w500,
                                    letterSpacing:
                                        EnhancedResponsive.getSpacing(
                                          context,
                                          base: 1.0,
                                          xs: 0.8,
                                          sm: 0.9,
                                          md: 1.2,
                                          lg: 1.4,
                                          onePlusNordCE2: 1.1,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Bottom branding
                Positioned(
                  bottom: 50,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: _textController,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _textOpacityAnimation.value,
                        child: Text(
                          'Connecting Communities Through Food',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                            fontWeight: FontWeight.w300,
                            letterSpacing: 1.0,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBackgroundPattern() {
    return CustomPaint(
      painter: BackgroundPatternPainter(),
      size: Size.infinite,
    );
  }
}

/// Custom painter for background pattern
class BackgroundPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    // Draw circles pattern
    for (int i = 0; i < 20; i++) {
      final x = (i * 100.0) % size.width;
      final y = (i * 80.0) % size.height;
      final radius = 20 + (i % 3) * 10;

      canvas.drawCircle(Offset(x, y), radius.toDouble(), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
