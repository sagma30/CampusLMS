import 'package:flutter/material.dart';

/// Campus LMS Password Reset Success Screen
///
/// Matches the Figma reference design (`docs/ui-references/password-reset-success.png`):
/// - Canvas: #F4F6F8
/// - Header: #FFFFFF with 1px #E2E8F0 bottom border
/// - Title: "Password Reset Success"
/// - Outer success badge: 80x80 #EBF0F7 with subtle border
/// - Inner check badge: 38x38 #1E293B with white check icon
/// - Headline: "Password reset"
/// - Subtitle: "Your password has been updated."
/// - Primary action: Brand crimson #A61B25 "Back to sign in →"
class PasswordResetSuccessScreen extends StatelessWidget {
  final VoidCallback? onBackToSignIn;

  const PasswordResetSuccessScreen({
    super.key,
    this.onBackToSignIn,
  });

  static const Color _canvasBg = Color(0xFFF4F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _brandRed = Color(0xFFA61B25);
  static const Color _textNavy = Color(0xFF1E293B);
  static const Color _textMuted = Color(0xFF64748B);
  static const Color _cardBorder = Color(0xFFE2E8F0);
  static const Color _iconBadgeBg = Color(0xFFEBF0F7);
  static const Color _badgeBorder = Color(0xFFDDE5F0);
  static const Color _avatarBg = Color(0xFFEDF2F7);

  void _handleBack(BuildContext context) {
    if (onBackToSignIn != null) {
      onBackToSignIn!();
    } else {
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvasBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar Header
            _buildHeader(context),
            const Divider(height: 1, thickness: 1, color: _cardBorder),

            // Canvas Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),

                    // Double Circle Success Badge
                    Container(
                      key: const Key('success_check_badge'),
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _iconBadgeBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: _badgeBorder, width: 1),
                      ),
                      child: Center(
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: _textNavy,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Headline
                    const Text(
                      'Password reset',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: _textNavy,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    const Text(
                      'Your password has been updated.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: _textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Primary Action Button: "Back to sign in →"
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        key: const Key('back_to_sign_in_button'),
                        onPressed: () => _handleBack(context),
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
                              'Back to sign in',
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: _cardBg,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Back button + MET Logo
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                key: const Key('header_back_button'),
                onTap: () => _handleBack(context),
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(
                    Icons.arrow_back,
                    color: _textNavy,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 8),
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

          // Center: Title
          const Text(
            'Password Reset Success',
            style: TextStyle(
              color: _textNavy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),

          // Right: Avatar placeholder
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: _avatarBg,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.person_outline,
                color: _textNavy,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
