import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../common/widgets/animated_background.dart';
import '../common/widgets/custom_button.dart';
import '../common/widgets/custom_card.dart';
import '../common/widgets/custom_text_field.dart';
import 'login_controller.dart';
import '../../core/layout/content_frame.dart';
import '../../core/theme/app_theme.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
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

  Future<void> _handleResetPassword() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref
          .read(loginControllerProvider.notifier)
          .forgotPassword(_emailController.text.trim());

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset email sent'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginControllerProvider);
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
                  RepaintBoundary(
                    child: CustomCard(
                      type: CustomCardType.glassmorphic,
                      padding: const EdgeInsets.all(AppTheme.spacingL),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Forgot Password',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppTheme.spacingM),
                            Center(
                              child: ReadableText(
                                child: Text(
                                  'Enter your email address and we will send you a link to reset your password.',
                                  style: theme.textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingL),

                            // Email Field
                            CustomTextField(
                              controller: _emailController,
                              label: 'Email',
                              hint: 'Enter your email',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: _validateEmail,
                            ),
                            const SizedBox(height: AppTheme.spacingL),

                            // Error Message
                            if (loginState.error != null)
                              Container(
                                padding:
                                    const EdgeInsets.all(AppTheme.spacingM),
                                margin: const EdgeInsets.only(
                                    bottom: AppTheme.spacingM),
                                decoration: BoxDecoration(
                                  color: AppTheme.criticalColor
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.radiusSmall),
                                  border: Border.all(
                                    color: AppTheme.criticalColor,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: AppTheme.criticalColor,
                                    ),
                                    const SizedBox(width: AppTheme.spacingS),
                                    Expanded(
                                      child: Text(
                                        loginState.error!,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: AppTheme.criticalColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Reset Button
                            CustomButton(
                              text: 'Reset Password',
                              onPressed: _handleResetPassword,
                              type: CustomButtonType.gradient,
                              fullWidth: true,
                              isLoading: loginState.isLoading,
                            ),
                            const SizedBox(height: AppTheme.spacingM),

                            // Back to Login
                            TextButton(
                              onPressed: () => context.pop(),
                              child: const Text('Back to Login'),
                            ),
                          ],
                        ),
                      ),
                    )
                        .animate()
                        .slideY(
                            begin: 0.5,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOutBack)
                        .fadeIn(),
                  ),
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
