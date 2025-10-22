// =============================================================================
// SIGNUP SCREEN - USER REGISTRATION
// =============================================================================
// This screen handles user registration with name, email, and password.
// Users must select a role (donor/recipient) before signing up.
//
// KEY FEATURES:
// - Name, email, and password input fields
// - Role selection validation
// - Form validation and error handling
// - Loading states during registration
// - Navigation to login screen
// - Responsive design
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Screen title: Line 50 (change 'Create Account' to 'Sign Up', etc.)
// - Button text: Line 60 (change 'Sign Up' to 'Register', 'Create', etc.)
// - Form validation: Lines 80-90 (change validation rules)
// - Error messages: Lines 35-40 (change error text)
// - Add/remove fields: Add new input fields
// - Change colors: Modify theme colors
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/enhanced_theme.dart';
import '../../widgets/enhanced_components.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();

    // Check if role is selected
    if (auth.selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a role first',
          ), // VIVA TIP: CHANGE THIS - Error message (can change to 'Choose your role', etc.)
          backgroundColor: Colors
              .red, // VIVA TIP: CHANGE THIS - Error color (can change to Colors.orange, etc.)
        ),
      );
      return;
    }

    await auth.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
    );
    if (auth.error != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(auth.error!)));
      return;
    }
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      auth.selectedRole == 'donor' ? '/donor' : '/recipient',
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: EnhancedTheme.softGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(EnhancedTheme.spacingL),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: EnhancedTheme.spacingXL),

                  // Enhanced Header Section
                  Container(
                    padding: const EdgeInsets.all(EnhancedTheme.spacingL),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        EnhancedTheme.radiusXXL,
                      ),
                      boxShadow: EnhancedTheme.mediumShadow,
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(EnhancedTheme.spacingL),
                          decoration: BoxDecoration(
                            gradient: EnhancedTheme.accentGradient,
                            borderRadius: BorderRadius.circular(
                              EnhancedTheme.radiusXL,
                            ),
                            boxShadow: EnhancedTheme.greenShadow,
                          ),
                          child: const Icon(
                            Icons.person_add,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: EnhancedTheme.spacingL),
                        Text(
                          'Join MealMates!',
                          style: EnhancedTheme.heading1.copyWith(
                            color: EnhancedTheme.primaryGreen,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: EnhancedTheme.spacingS),
                        Text(
                          'Create your account and start making a difference',
                          style: EnhancedTheme.bodyLarge.copyWith(
                            color: EnhancedTheme.mediumGray,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: EnhancedTheme.spacingM),

                        // Role Display
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: EnhancedTheme.spacingM,
                            vertical: EnhancedTheme.spacingS,
                          ),
                          decoration: BoxDecoration(
                            color: EnhancedTheme.softGreen.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(
                              EnhancedTheme.radiusM,
                            ),
                            border: Border.all(
                              color: EnhancedTheme.primaryGreen.withOpacity(
                                0.3,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                auth.selectedRole == 'donor'
                                    ? Icons.volunteer_activism
                                    : Icons.favorite,
                                color: EnhancedTheme.primaryGreen,
                                size: 20,
                              ),
                              const SizedBox(width: EnhancedTheme.spacingS),
                              Text(
                                'Role: ${auth.selectedRole?.toUpperCase() ?? 'SELECT ROLE'}',
                                style: EnhancedTheme.bodyMedium.copyWith(
                                  color: EnhancedTheme.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: EnhancedTheme.spacingXXL),

                  // Enhanced Form Section
                  EnhancedCard(
                    padding: const EdgeInsets.all(EnhancedTheme.spacingXL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        EnhancedTextField(
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          prefixIcon: Icons.person_outline,
                          controller: _nameController,
                          keyboardType: TextInputType.name,
                          validator: (v) => v != null && v.isNotEmpty
                              ? null
                              : 'Enter your name',
                        ),

                        const SizedBox(height: EnhancedTheme.spacingL),

                        EnhancedTextField(
                          label: 'Email Address',
                          hint: 'Enter your email',
                          prefixIcon: Icons.email_outlined,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => v != null && v.contains('@')
                              ? null
                              : 'Enter valid email',
                        ),

                        const SizedBox(height: EnhancedTheme.spacingL),

                        EnhancedTextField(
                          label: 'Password',
                          hint: 'Create a strong password',
                          prefixIcon: Icons.lock_outline,
                          controller: _passwordController,
                          obscureText: true,
                          validator: (v) => v != null && v.length >= 8
                              ? null
                              : 'Min 8 characters',
                        ),

                        const SizedBox(height: EnhancedTheme.spacingXL),

                        EnhancedButton(
                          text: 'Create Account',
                          icon: Icons.person_add,
                          style: EnhancedButtonStyle.gradient,
                          isLoading: auth.isLoading,
                          onPressed: auth.isLoading ? null : _submit,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: EnhancedTheme.spacingL),

                  // Enhanced Sign In Section
                  EnhancedCard(
                    padding: const EdgeInsets.all(EnhancedTheme.spacingL),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: EnhancedTheme.bodyMedium.copyWith(
                            color: EnhancedTheme.mediumGray,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushReplacementNamed(context, '/login'),
                          style: TextButton.styleFrom(
                            foregroundColor: EnhancedTheme.primaryGreen,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Sign In'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
