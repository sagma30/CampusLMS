import 'package:flutter/material.dart';

/// Campus LMS Forgot Password Screen
///
/// Matches the Figma reference design (`docs/ui-references/forgot-password.png`):
/// - Canvas: #F4F6F8
/// - Surface: #FFFFFF (24px border radius, 1px #E2E8F0 border)
/// - Brand crimson: #A61B25
/// - Text slate: #1E293B
/// - Muted text: #64748B / #94A3B8
/// - Circular email icon badge: #EBF0F7
class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback? onBackToSignIn;
  final ValueChanged<String>? onSendCode;

  const ForgotPasswordScreen({
    super.key,
    this.onBackToSignIn,
    this.onSendCode,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const Color _canvasBg = Color(0xFFF4F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _brandRed = Color(0xFFA61B25);
  static const Color _textNavy = Color(0xFF1E293B);
  static const Color _textMuted = Color(0xFF64748B);
  static const Color _placeholderColor = Color(0xFF94A3B8);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _cardBorder = Color(0xFFE2E8F0);
  static const Color _fieldErrorRed = Color(0xFFDC2626);
  static const Color _iconBadgeBg = Color(0xFFEBF0F7);

  final TextEditingController _emailController = TextEditingController();
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleBackToSignIn() {
    if (widget.onBackToSignIn != null) {
      widget.onBackToSignIn!();
    } else {
      Navigator.maybePop(context);
    }
  }

  void _handleSendCode() {
    final String email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _emailError = 'College email is required';
      });
      return;
    }

    // Basic plausible institutional email format validation
    final RegExp emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _emailError = 'Please enter a valid email address';
      });
      return;
    }

    setState(() {
      _emailError = null;
    });

    widget.onSendCode?.call(email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvasBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar Header
            _buildHeader(),
            const Divider(height: 1, thickness: 1, color: _cardBorder),

            // Scrollable Body Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Column(
                  children: [
                    // Main Form Card Container
                    _buildFormCard(),
                    const SizedBox(height: 24),

                    // "Remember password? Sign in" Footer Row
                    _buildBottomFooter(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: _cardBg,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // "← Back to sign in" Button
          GestureDetector(
            key: const Key('back_to_sign_in_header_button'),
            onTap: _handleBackToSignIn,
            behavior: HitTestBehavior.opaque,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.arrow_back,
                  color: _textNavy,
                  size: 22,
                ),
                SizedBox(width: 8),
                Text(
                  'Back to sign in',
                  style: TextStyle(
                    color: _textNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),

          // MET Red Square Emblem
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(
              'assets/images/met_logo.png',
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    final bool hasError = _emailError != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular Email Icon Badge
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: _iconBadgeBg,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.email_outlined,
                color: _textNavy,
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Headline
          const Text(
            'Forgot password?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: _textNavy,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),

          // Subtitle
          const Text(
            'Enter your college email to receive a\nverification code.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: _textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),

          // College Email Label
          const Text(
            'College email',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textNavy,
            ),
          ),
          const SizedBox(height: 8),

          // College Email Input Box
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasError ? _fieldErrorRed : _borderLight,
                width: hasError ? 1.5 : 1.0,
              ),
            ),
            child: TextField(
              key: const Key('college_email_input'),
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(fontSize: 14, color: _textNavy),
              onChanged: (_) {
                if (_emailError != null) {
                  setState(() => _emailError = null);
                }
              },
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: InputBorder.none,
                prefixIcon: Icon(
                  Icons.email_outlined,
                  color: _textMuted,
                  size: 20,
                ),
                hintText: 'student@college.edu or faculty@',
                hintStyle: TextStyle(
                  color: _placeholderColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),

          // Field-Level Validation Error
          if (hasError) ...[
            const SizedBox(height: 4),
            Text(
              _emailError!,
              key: const Key('email_error_text'),
              style: const TextStyle(
                color: _fieldErrorRed,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],

          // Helper Text
          const SizedBox(height: 8),
          const Text(
            'Must use your registered institutional email.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 24),

          // Primary "Send code →" Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('send_code_button'),
              onPressed: _handleSendCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandRed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Send code',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Remember password? ',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: _textMuted,
          ),
        ),
        GestureDetector(
          key: const Key('bottom_sign_in_link'),
          onTap: _handleBackToSignIn,
          behavior: HitTestBehavior.opaque,
          child: const Text(
            'Sign in',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textNavy,
            ),
          ),
        ),
      ],
    );
  }
}
