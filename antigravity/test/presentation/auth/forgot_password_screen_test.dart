import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:antigravity/presentation/auth/forgot_password_screen.dart';
import 'package:antigravity/presentation/auth/login_controller.dart';
import 'package:antigravity/presentation/common/widgets/custom_text_field.dart';
import 'package:antigravity/presentation/common/widgets/custom_button.dart';

// Mock LoginController
class MockLoginController extends Notifier<LoginState>
    with Mock
    implements LoginController {
  @override
  LoginState build() => const LoginState();
}

void main() {
  late MockLoginController mockLoginController;

  setUp(() {
    mockLoginController = MockLoginController();
  });

  testWidgets('ForgotPasswordScreen UI test', (WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          loginControllerProvider.overrideWith(() => mockLoginController),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // Verify UI elements
    expect(find.text('Forgot Password'), findsOneWidget);
    expect(find.text('Enter your email address and we will send you a link to reset your password.'), findsOneWidget);
    expect(find.byType(CustomTextField), findsOneWidget);
    expect(find.byType(CustomButton), findsOneWidget);
    expect(find.text('Back to Login'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen validation test', (WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          loginControllerProvider.overrideWith(() => mockLoginController),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // Tap reset button without email
    await tester.tap(find.text('Reset Password'));
    await tester.pump();

    // Verify validation error
    expect(find.text('Email is required'), findsOneWidget);

    // Enter invalid email
    await tester.enterText(find.byType(TextFormField), 'invalid-email');
    await tester.tap(find.text('Reset Password'));
    await tester.pump();

    // Verify validation error
    expect(find.text('Enter a valid email'), findsOneWidget);
    
    // Enter valid email and submit
    when(mockLoginController.forgotPassword(any)).thenAnswer((_) async => true);
    
    await tester.enterText(find.byType(TextFormField), 'test@example.com');
    await tester.tap(find.text('Reset Password'));
    await tester.pump();
    
    verify(mockLoginController.forgotPassword(any)).called(1);
  });
}
