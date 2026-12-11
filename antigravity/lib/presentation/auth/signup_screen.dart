import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/layout/content_frame.dart';
import '../../core/theme/app_theme.dart';
import '../common/widgets/animated_background.dart';
import '../common/widgets/custom_button.dart';
import '../common/widgets/custom_card.dart';
import '../common/widgets/custom_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController(); // Added for consistency with Login
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      if (mounted) {
        setState(() => _isLoading = false);
        // Navigate to Home upon successful sign up
        context.go('/home');
      }
    }
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: AnimatedBackground(
        colors: [
          theme.colorScheme.primary,
          theme.colorScheme.secondary,
          theme.colorScheme.tertiary,
        ],
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: ContentFrame.narrow(
                verticalPadding: AppTheme.spacingL,
                child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                   RepaintBoundary(
                    child: const Icon(
                      Icons.person_add,
                      size: 60,
                      color: Colors.white,
                    )
                        .animate()
                        .scale(duration: 600.ms, curve: Curves.easeOutBack)
                        .fadeIn(),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  
                  RepaintBoundary(
                    child: Text(
                      'Create Account',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                  ),
                  const SizedBox(height: AppTheme.spacingXL),

                  CustomCard(
                    type: CustomCardType.glassmorphic,
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                           Text(
                              'Sign Up',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          const SizedBox(height: AppTheme.spacingL),

                          CustomTextField(
                            controller: _usernameController,
                            label: 'Username',
                            hint: 'Enter your username',
                            prefixIcon: Icons.person_outline,
                            validator: _validateUsername,
                          ),
                          const SizedBox(height: AppTheme.spacingM),

                          CustomTextField(
                            controller: _emailController,
                            label: 'Email',
                            hint: 'Enter your email',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: AppTheme.spacingM),

                          CustomTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: 'Create a password',
                            prefixIcon: Icons.lock_outline,
                            obscureText: true,
                            showPasswordToggle: true,
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: AppTheme.spacingM),

                          CustomTextField(
                            controller: _confirmPasswordController,
                            label: 'Confirm Password',
                            hint: 'Confirm your password',
                            prefixIcon: Icons.verified_user_outlined,
                            obscureText: true,
                            showPasswordToggle: true,
                            validator: _validateConfirmPassword,
                          ),
                          const SizedBox(height: AppTheme.spacingL),

                          CustomButton(
                            text: 'Sign Up',
                            onPressed: _handleSignUp,
                            type: CustomButtonType.gradient,
                            fullWidth: true,
                            isLoading: _isLoading,
                          ),
                          
                          const SizedBox(height: AppTheme.spacingM),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Already have an account?'),
                              TextButton(
                                onPressed: () => context.pop(),
                                child: const Text('Login'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ).animate().slideY(
                        begin: 0.5,
                        end: 0,
                        delay: 400.ms,
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      ).fadeIn(),
                ],
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
