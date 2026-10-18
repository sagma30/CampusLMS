import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/auth/forgot_password_screen.dart';
import 'package:frontend/src/features/auth/login_screen.dart';
import 'package:frontend/src/features/auth/otp_verification_screen.dart';
import 'package:frontend/src/features/auth/password_reset_success_screen.dart';
import 'package:frontend/src/features/auth/reset_password_screen.dart';

void main() {
  testWidgets('LoginScreen renders all core elements matching Figma design', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(initialShowInvalidCredentialsBanner: true),
      ),
    );

    // Verify header elements
    expect(find.byKey(const Key('header_back_button')), findsOneWidget);
    expect(find.text('MET Portal'), findsOneWidget);

    // Verify branding wordmark
    expect(find.textContaining('Campus', findRichText: true), findsOneWidget);
    expect(find.textContaining('LMS', findRichText: true), findsOneWidget);

    // Verify card titles
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in to continue'), findsOneWidget);

    // Verify inputs & actions
    expect(find.byKey(const Key('college_id_input')), findsOneWidget);
    expect(find.byKey(const Key('password_input')), findsOneWidget);
    expect(find.byKey(const Key('forgot_password_link')), findsOneWidget);
    expect(find.byKey(const Key('keep_me_signed_in_checkbox')), findsOneWidget);
    expect(find.byKey(const Key('sign_in_button')), findsOneWidget);
  });

  testWidgets('Incorrect credentials banner can be dismissed via close icon', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(initialShowInvalidCredentialsBanner: true),
      ),
    );

    // Banner should initially be visible
    expect(find.byKey(const Key('invalid_credentials_banner')), findsOneWidget);
    expect(find.text('Incorrect ID or password. Please try again.'), findsOneWidget);

    // Tap dismiss button
    await tester.tap(find.byKey(const Key('dismiss_error_banner_button')));
    await tester.pumpAndSettle();

    // Banner should now be dismissed
    expect(find.byKey(const Key('invalid_credentials_banner')), findsNothing);
  });

  testWidgets('Empty fields show required-field feedback without triggering credentials banner', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(initialShowInvalidCredentialsBanner: false),
      ),
    );

    // Initially no banner and no field errors
    expect(find.byKey(const Key('invalid_credentials_banner')), findsNothing);
    expect(find.byKey(const Key('college_id_error_text')), findsNothing);
    expect(find.byKey(const Key('password_error_text')), findsNothing);

    // Tap "Sign in" with empty fields
    await tester.tap(find.byKey(const Key('sign_in_button')));
    await tester.pumpAndSettle();

    // Field-level errors must appear
    expect(find.text('College ID is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // Credentials banner must NOT be displayed merely for empty fields
    expect(find.byKey(const Key('invalid_credentials_banner')), findsNothing);

    // Typing into College ID field clears its error
    await tester.enterText(find.byKey(const Key('college_id_input')), 'STU-2024-001');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('college_id_error_text')), findsNothing);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Password obscure toggle changes visibility', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    // Find TextField for password
    final TextField passwordTextFieldInitial = tester.widget<TextField>(
      find.byKey(const Key('password_input')),
    );
    expect(passwordTextFieldInitial.obscureText, isTrue);

    // Tap toggle visibility
    await tester.tap(find.byKey(const Key('toggle_password_visibility_button')));
    await tester.pumpAndSettle();

    final TextField passwordTextFieldRevealed = tester.widget<TextField>(
      find.byKey(const Key('password_input')),
    );
    expect(passwordTextFieldRevealed.obscureText, isFalse);
  });

  testWidgets('Keep me signed in checkbox toggles state', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    final Checkbox checkboxBefore = tester.widget<Checkbox>(
      find.byKey(const Key('keep_me_signed_in_checkbox')),
    );
    expect(checkboxBefore.value, isFalse);

    // Tap row
    await tester.tap(find.byKey(const Key('keep_me_signed_in_row')));
    await tester.pumpAndSettle();

    final Checkbox checkboxAfter = tester.widget<Checkbox>(
      find.byKey(const Key('keep_me_signed_in_checkbox')),
    );
    expect(checkboxAfter.value, isTrue);
  });

  // --- ForgotPasswordScreen Tests ---

  testWidgets('ForgotPasswordScreen renders all core elements matching reference', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ForgotPasswordScreen(),
      ),
    );

    // Header elements
    expect(find.byKey(const Key('back_to_sign_in_header_button')), findsOneWidget);
    expect(find.text('Back to sign in'), findsOneWidget);

    // Card headline & subtitle
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.textContaining('Enter your college email'), findsOneWidget);

    // Input & helper text
    expect(find.text('College email'), findsOneWidget);
    expect(find.byKey(const Key('college_email_input')), findsOneWidget);
    expect(find.text('Must use your registered institutional email.'), findsOneWidget);

    // Action button
    expect(find.byKey(const Key('send_code_button')), findsOneWidget);
    expect(find.text('Send code'), findsOneWidget);

    // Bottom footer link
    expect(find.text('Remember password? '), findsOneWidget);
    expect(find.byKey(const Key('bottom_sign_in_link')), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen validates empty and invalid email formats', (WidgetTester tester) async {
    String? submittedEmail;
    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(
          onSendCode: (email) => submittedEmail = email,
        ),
      ),
    );

    // Initial state: no errors
    expect(find.byKey(const Key('email_error_text')), findsNothing);

    // 1. Submit empty email
    await tester.tap(find.byKey(const Key('send_code_button')));
    await tester.pumpAndSettle();

    expect(find.text('College email is required'), findsOneWidget);
    expect(submittedEmail, isNull);

    // 2. Submit invalid format
    await tester.enterText(find.byKey(const Key('college_email_input')), 'not-an-email');
    await tester.tap(find.byKey(const Key('send_code_button')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(submittedEmail, isNull);

    // 3. Typing clears error
    await tester.enterText(find.byKey(const Key('college_email_input')), 's');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('email_error_text')), findsNothing);

    // 4. Submit valid institutional email
    await tester.enterText(find.byKey(const Key('college_email_input')), 'student@college.edu');
    await tester.tap(find.byKey(const Key('send_code_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('email_error_text')), findsNothing);
    expect(submittedEmail, equals('student@college.edu'));
  });

  testWidgets('ForgotPasswordScreen triggers back-to-sign-in navigation callbacks', (WidgetTester tester) async {
    int backClickCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(
          onBackToSignIn: () => backClickCount++,
        ),
      ),
    );

    // Tap header back button
    await tester.tap(find.byKey(const Key('back_to_sign_in_header_button')));
    await tester.pumpAndSettle();
    expect(backClickCount, equals(1));

    // Tap bottom sign in link
    await tester.tap(find.byKey(const Key('bottom_sign_in_link')));
    await tester.pumpAndSettle();
    expect(backClickCount, equals(2));
  });

  // --- OtpVerificationScreen Tests ---

  testWidgets('OtpVerificationScreen renders all core elements matching reference', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: OtpVerificationScreen(
          email: 'student@college.edu',
        ),
      ),
    );

    // Header elements
    expect(find.byKey(const Key('header_back_button')), findsOneWidget);
    expect(find.text('OTP Verification'), findsOneWidget);

    // Step progress action
    expect(find.byKey(const Key('step_back_button')), findsOneWidget);
    expect(find.text('STEP 2 OF 4'), findsOneWidget);

    // Card headline, subtitle and masked email
    expect(find.text('Verify email'), findsOneWidget);
    expect(find.text('Enter the 6–digit code sent to'), findsOneWidget);
    expect(find.text('s••••••@college.edu'), findsOneWidget);

    // Six OTP cells
    for (int i = 0; i < 6; i++) {
      expect(find.byKey(Key('otp_input_$i')), findsOneWidget);
    }

    // Timer & resend row
    expect(find.text('Resend code in '), findsOneWidget);
    expect(find.text('01:00'), findsOneWidget);
    expect(find.byKey(const Key('resend_code_button')), findsOneWidget);

    // Primary action button
    expect(find.byKey(const Key('verify_continue_button')), findsOneWidget);
    expect(find.text('Verify & Continue'), findsOneWidget);
  });

  testWidgets('OtpVerificationScreen validates incomplete 6-digit code', (WidgetTester tester) async {
    String? submittedOtp;
    await tester.pumpWidget(
      MaterialApp(
        home: OtpVerificationScreen(
          onVerifyCode: (code) => submittedOtp = code,
        ),
      ),
    );

    // 1. Submit empty OTP
    await tester.tap(find.byKey(const Key('verify_continue_button')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter the complete 6-digit verification code'), findsOneWidget);
    expect(submittedOtp, isNull);

    // 2. Submit partial OTP (3 digits)
    await tester.enterText(find.byKey(const Key('otp_input_0')), '1');
    await tester.enterText(find.byKey(const Key('otp_input_1')), '2');
    await tester.enterText(find.byKey(const Key('otp_input_2')), '3');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('verify_continue_button')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter the complete 6-digit verification code'), findsOneWidget);
    expect(submittedOtp, isNull);
  });

  testWidgets('OtpVerificationScreen accepts 6-digit entry and invokes onVerifyCode', (WidgetTester tester) async {
    String? submittedOtp;
    await tester.pumpWidget(
      MaterialApp(
        home: OtpVerificationScreen(
          onVerifyCode: (code) => submittedOtp = code,
        ),
      ),
    );

    // Enter all 6 digits
    for (int i = 0; i < 6; i++) {
      await tester.enterText(find.byKey(Key('otp_input_$i')), '$i');
    }
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('verify_continue_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('otp_error_text')), findsNothing);
    expect(submittedOtp, equals('012345'));
  });

  testWidgets('OtpVerificationScreen supports multi-digit paste into first cell', (WidgetTester tester) async {
    String? submittedOtp;
    await tester.pumpWidget(
      MaterialApp(
        home: OtpVerificationScreen(
          onVerifyCode: (code) => submittedOtp = code,
        ),
      ),
    );

    // Paste 6 digits into first cell
    await tester.enterText(find.byKey(const Key('otp_input_0')), '987654');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('verify_continue_button')));
    await tester.pumpAndSettle();

    expect(submittedOtp, equals('987654'));
  });

  testWidgets('OtpVerificationScreen handles countdown states and resend code interaction', (WidgetTester tester) async {
    int resendClickCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: OtpVerificationScreen(
          initialCountdownSeconds: 2,
          onResendCode: () => resendClickCount++,
        ),
      ),
    );

    // Initial state: 00:02, resend is disabled while countdown is active
    expect(find.text('00:02'), findsOneWidget);
    await tester.tap(find.byKey(const Key('resend_code_button')));
    await tester.pump();
    expect(resendClickCount, equals(0));

    // Tick 1 second: 00:01, still disabled
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:01'), findsOneWidget);
    await tester.tap(find.byKey(const Key('resend_code_button')));
    await tester.pump();
    expect(resendClickCount, equals(0));

    // Tick to zero: 00:00, resend is now enabled
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:00'), findsOneWidget);

    // Tapping resend invokes callback and restarts countdown
    await tester.tap(find.byKey(const Key('resend_code_button')));
    await tester.pump();
    expect(resendClickCount, equals(1));
    expect(find.text('00:02'), findsOneWidget);

    // Resend is disabled again after restart
    await tester.tap(find.byKey(const Key('resend_code_button')));
    await tester.pump();
    expect(resendClickCount, equals(1));

    // Fast-forward to 00:00 to complete timer before tear-down
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('OtpVerificationScreen keeps resend disabled at 00:00 when onResendCode is null', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: OtpVerificationScreen(
          initialCountdownSeconds: 0,
          onResendCode: null,
        ),
      ),
    );

    expect(find.text('00:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('resend_code_button')));
    await tester.pumpAndSettle();

    // Still 00:00 and no exceptions
    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('OtpVerificationScreen navigates back via header and step action', (WidgetTester tester) async {
    int backClickCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: OtpVerificationScreen(
          onBack: () => backClickCount++,
        ),
      ),
    );

    // Tap header back
    await tester.tap(find.byKey(const Key('header_back_button')));
    await tester.pumpAndSettle();
    expect(backClickCount, equals(1));

    // Tap step back
    await tester.tap(find.byKey(const Key('step_back_button')));
    await tester.pumpAndSettle();
    expect(backClickCount, equals(2));
  });

  testWidgets('ResetPasswordScreen renders all core elements matching design reference', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ResetPasswordScreen(),
      ),
    );

    // Header elements
    expect(find.byKey(const Key('header_back_button')), findsOneWidget);
    expect(find.text('Reset Password'), findsOneWidget);

    // Canvas elements (Lock badge, heading, subtitle)
    expect(find.byIcon(Icons.lock_reset), findsOneWidget);
    expect(find.text('Create new password'), findsOneWidget);
    expect(find.textContaining('Choose a strong password to secure your'), findsOneWidget);

    // Input fields & labels
    expect(find.text('NEW PASSWORD'), findsOneWidget);
    expect(find.byKey(const Key('new_password_input')), findsOneWidget);
    expect(find.byKey(const Key('toggle_new_password_visibility_button')), findsOneWidget);

    // Strength indicators
    expect(find.byKey(const Key('strength_segment_0')), findsOneWidget);
    expect(find.byKey(const Key('strength_segment_1')), findsOneWidget);
    expect(find.byKey(const Key('strength_segment_2')), findsOneWidget);

    // Requirement chips
    expect(find.text('PASSWORD REQUIREMENTS'), findsOneWidget);
    expect(find.byKey(const Key('requirement_chip_length')), findsOneWidget);
    expect(find.byKey(const Key('requirement_chip_number')), findsOneWidget);
    expect(find.byKey(const Key('requirement_chip_symbol')), findsOneWidget);
    expect(find.text('8+ characters'), findsOneWidget);
    expect(find.text('1 number'), findsOneWidget);
    expect(find.text('1 symbol'), findsOneWidget);

    // Confirm password & action button
    expect(find.text('CONFIRM PASSWORD'), findsOneWidget);
    expect(find.byKey(const Key('confirm_password_input')), findsOneWidget);
    expect(find.byKey(const Key('toggle_confirm_password_visibility_button')), findsOneWidget);
    expect(find.byKey(const Key('reset_password_button')), findsOneWidget);
    expect(find.text('Reset password'), findsOneWidget);
  });

  testWidgets('ResetPasswordScreen supports independent obscure toggles for both fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ResetPasswordScreen(),
      ),
    );

    // Both fields initially obscured
    TextField newField = tester.widget(find.byKey(const Key('new_password_input')));
    TextField confirmField = tester.widget(find.byKey(const Key('confirm_password_input')));
    expect(newField.obscureText, isTrue);
    expect(confirmField.obscureText, isTrue);

    // Toggle new password visibility
    await tester.tap(find.byKey(const Key('toggle_new_password_visibility_button')));
    await tester.pumpAndSettle();

    newField = tester.widget(find.byKey(const Key('new_password_input')));
    confirmField = tester.widget(find.byKey(const Key('confirm_password_input')));
    expect(newField.obscureText, isFalse);
    expect(confirmField.obscureText, isTrue);

    // Toggle confirm password visibility
    await tester.tap(find.byKey(const Key('toggle_confirm_password_visibility_button')));
    await tester.pumpAndSettle();

    newField = tester.widget(find.byKey(const Key('new_password_input')));
    confirmField = tester.widget(find.byKey(const Key('confirm_password_input')));
    expect(newField.obscureText, isFalse);
    expect(confirmField.obscureText, isFalse);

    // Toggle new password back to obscured
    await tester.tap(find.byKey(const Key('toggle_new_password_visibility_button')));
    await tester.pumpAndSettle();

    newField = tester.widget(find.byKey(const Key('new_password_input')));
    confirmField = tester.widget(find.byKey(const Key('confirm_password_input')));
    expect(newField.obscureText, isTrue);
    expect(confirmField.obscureText, isFalse);
  });

  testWidgets('ResetPasswordScreen dynamically updates strength indicator and requirement chips as user types', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ResetPasswordScreen(),
      ),
    );

    // Initially, strength text indicator is not visible
    expect(find.byKey(const Key('password_strength_indicator')), findsNothing);

    // Type 6 lowercase characters: meets 0 rules -> Weak
    await tester.enterText(find.byKey(const Key('new_password_input')), 'simple');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('password_strength_indicator')), findsOneWidget);
    expect(find.textContaining('Weak', findRichText: true), findsOneWidget);

    // Type 8 characters (no number, no symbol): meets length rule (1 rule) -> Weak
    await tester.enterText(find.byKey(const Key('new_password_input')), 'password');
    await tester.pumpAndSettle();

    expect(find.textContaining('Weak', findRichText: true), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('requirement_chip_length')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('requirement_chip_number')),
        matching: find.byIcon(Icons.circle_outlined),
      ),
      findsOneWidget,
    );

    // Type 8 characters + 1 number (2 rules) -> Fair
    await tester.enterText(find.byKey(const Key('new_password_input')), 'password1');
    await tester.pumpAndSettle();

    expect(find.textContaining('Fair', findRichText: true), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('requirement_chip_number')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('requirement_chip_symbol')),
        matching: find.byIcon(Icons.circle_outlined),
      ),
      findsOneWidget,
    );

    // Type 8 characters + 1 number + 1 symbol (3 rules) -> Strong
    await tester.enterText(find.byKey(const Key('new_password_input')), 'password1!');
    await tester.pumpAndSettle();

    expect(find.textContaining('Strong', findRichText: true), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('requirement_chip_symbol')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ResetPasswordScreen displays matching and non-matching feedback dynamically', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ResetPasswordScreen(),
      ),
    );

    // Enter new password
    await tester.enterText(find.byKey(const Key('new_password_input')), 'SecurePass123!');
    await tester.pumpAndSettle();

    // Confirm password is still empty: neither match nor mismatch indicator shown
    expect(find.byKey(const Key('passwords_match_indicator')), findsNothing);
    expect(find.byKey(const Key('passwords_mismatch_indicator')), findsNothing);

    // Enter mismatching confirm password
    await tester.enterText(find.byKey(const Key('confirm_password_input')), 'DifferentPass123!');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('passwords_mismatch_indicator')), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(find.byKey(const Key('passwords_match_indicator')), findsNothing);

    // Update confirm password to match
    await tester.enterText(find.byKey(const Key('confirm_password_input')), 'SecurePass123!');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('passwords_match_indicator')), findsOneWidget);
    expect(find.text('Passwords match'), findsOneWidget);
    expect(find.byKey(const Key('passwords_mismatch_indicator')), findsNothing);
  });

  testWidgets('ResetPasswordScreen validates requirements and password match on submission', (WidgetTester tester) async {
    String? submittedPassword;
    await tester.pumpWidget(
      MaterialApp(
        home: ResetPasswordScreen(
          onResetPassword: (pwd) => submittedPassword = pwd,
        ),
      ),
    );

    // 1. Submit empty fields
    await tester.ensureVisible(find.byKey(const Key('reset_password_button')));
    await tester.tap(find.byKey(const Key('reset_password_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('new_password_error_text')), findsOneWidget);
    expect(find.text('New password is required'), findsOneWidget);
    expect(find.byKey(const Key('confirm_password_error_text')), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
    expect(submittedPassword, isNull);

    // 2. Submit with new password that doesn't meet all requirements
    await tester.enterText(find.byKey(const Key('new_password_input')), 'short');
    await tester.enterText(find.byKey(const Key('confirm_password_input')), 'short');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reset_password_button')));
    await tester.tap(find.byKey(const Key('reset_password_button')));
    await tester.pumpAndSettle();

    expect(find.text('Password does not meet all requirements'), findsOneWidget);
    expect(submittedPassword, isNull);

    // 3. Submit with strong password but mismatched confirm password
    await tester.enterText(find.byKey(const Key('new_password_input')), 'ValidPassword1@');
    await tester.enterText(find.byKey(const Key('confirm_password_input')), 'MismatchPassword2#');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reset_password_button')));
    await tester.tap(find.byKey(const Key('reset_password_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('confirm_password_error_text')), findsOneWidget);
    expect(find.text('Passwords do not match'), findsWidgets);
    expect(submittedPassword, isNull);
  });

  testWidgets('ResetPasswordScreen triggers onResetPassword on valid submission and handles back button', (WidgetTester tester) async {
    String? submittedPassword;
    int backClickCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: ResetPasswordScreen(
          onResetPassword: (pwd) => submittedPassword = pwd,
          onBack: () => backClickCount++,
        ),
      ),
    );

    // Test header back button
    await tester.tap(find.byKey(const Key('header_back_button')));
    await tester.pumpAndSettle();
    expect(backClickCount, equals(1));

    // Fill valid matching password
    await tester.enterText(find.byKey(const Key('new_password_input')), 'CampusLMS#2026');
    await tester.enterText(find.byKey(const Key('confirm_password_input')), 'CampusLMS#2026');
    await tester.pumpAndSettle();

    // Tap reset password button
    await tester.ensureVisible(find.byKey(const Key('reset_password_button')));
    await tester.tap(find.byKey(const Key('reset_password_button')));
    await tester.pumpAndSettle();

    // Verify callback was triggered with exact password
    expect(submittedPassword, equals('CampusLMS#2026'));
    expect(find.byKey(const Key('new_password_error_text')), findsNothing);
    expect(find.byKey(const Key('confirm_password_error_text')), findsNothing);
  });

  // --- PasswordResetSuccessScreen Tests ---

  testWidgets('PasswordResetSuccessScreen renders all core elements matching design reference', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PasswordResetSuccessScreen(),
      ),
    );

    // Header elements
    expect(find.byKey(const Key('header_back_button')), findsOneWidget);
    expect(find.text('Password Reset Success'), findsOneWidget);

    // Success badge elements
    expect(find.byKey(const Key('success_check_badge')), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);

    // Headline and subtitle
    expect(find.text('Password reset'), findsOneWidget);
    expect(find.text('Your password has been updated.'), findsOneWidget);

    // Action button
    expect(find.byKey(const Key('back_to_sign_in_button')), findsOneWidget);
    expect(find.text('Back to sign in'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });

  testWidgets('PasswordResetSuccessScreen triggers onBackToSignIn when action button is tapped', (WidgetTester tester) async {
    int backToSignInCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PasswordResetSuccessScreen(
          onBackToSignIn: () => backToSignInCount++,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('back_to_sign_in_button')));
    await tester.pumpAndSettle();

    expect(backToSignInCount, equals(1));
  });

  testWidgets('PasswordResetSuccessScreen triggers onBackToSignIn when header back button is tapped', (WidgetTester tester) async {
    int backToSignInCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PasswordResetSuccessScreen(
          onBackToSignIn: () => backToSignInCount++,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('header_back_button')));
    await tester.pumpAndSettle();

    expect(backToSignInCount, equals(1));
  });
}


