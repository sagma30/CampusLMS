import 'package:flutter/material.dart';

/// Campus LMS Reset Password Screen
///
/// Matches the Figma reference design (`docs/ui-references/reset-password.png`):
/// - Canvas: #F4F6F8
/// - Surface: #FFFFFF (24px border radius, 1px #E2E8F0 border)
/// - Brand crimson: #A61B25
/// - Text slate: #1E293B
/// - Muted text: #64748B / #94A3B8
/// - Success green: #059669
/// - Requirement badges: dynamic pill tags
class ResetPasswordScreen extends StatefulWidget {
  final String? email;
  final VoidCallback? onBack;
  final ValueChanged<String>? onResetPassword;

  const ResetPasswordScreen({
    super.key,
    this.email,
    this.onBack,
    this.onResetPassword,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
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
  static const Color _avatarBg = Color(0xFFEDF2F7);

  static const Color _successGreen = Color(0xFF059669);
  static const Color _successBg = Color(0xFFDCFCE7);
  static const Color _successBorder = Color(0xFF86EFAC);
  static const Color _successText = Color(0xFF065F46);

  static const Color _warningAmber = Color(0xFFF59E0B);
  static const Color _errorRed = Color(0xFFEF4444);

  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  String? _newPasswordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.maybePop(context);
    }
  }

  bool _hasMinLength(String p) => p.length >= 8;
  bool _hasNumber(String p) => RegExp(r'[0-9]').hasMatch(p);
  bool _hasSymbol(String p) => RegExp(r'[!@#$%^&*(),.?":{}|<>_\-=+~`\[\]\\/]').hasMatch(p);

  int _calculateRulesMet(String p) {
    int count = 0;
    if (_hasMinLength(p)) count++;
    if (_hasNumber(p)) count++;
    if (_hasSymbol(p)) count++;
    return count;
  }

  String _getStrengthLabel(int rulesMet, String password) {
    if (password.isEmpty) return '';
    if (rulesMet <= 1) return 'Weak';
    if (rulesMet == 2) return 'Fair';
    return 'Strong';
  }

  Color _getStrengthColor(int rulesMet, String password) {
    if (password.isEmpty) return Colors.transparent;
    if (rulesMet <= 1) return _errorRed;
    if (rulesMet == 2) return _warningAmber;
    return _successGreen;
  }

  void _handleReset() {
    final String newPassword = _newPasswordController.text;
    final String confirmPassword = _confirmPasswordController.text;
    final int rulesMet = _calculateRulesMet(newPassword);

    String? newErr;
    String? confirmErr;

    if (newPassword.isEmpty) {
      newErr = 'New password is required';
    } else if (rulesMet < 3) {
      newErr = 'Password does not meet all requirements';
    }

    if (confirmPassword.isEmpty) {
      confirmErr = 'Please confirm your password';
    } else if (newPassword.isNotEmpty && newPassword != confirmPassword) {
      confirmErr = 'Passwords do not match';
    }

    setState(() {
      _newPasswordError = newErr;
      _confirmPasswordError = confirmErr;
    });

    if (newErr == null && confirmErr == null) {
      widget.onResetPassword?.call(newPassword);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String newPass = _newPasswordController.text;
    final String confirmPass = _confirmPasswordController.text;

    final bool ruleLength = _hasMinLength(newPass);
    final bool ruleNumber = _hasNumber(newPass);
    final bool ruleSymbol = _hasSymbol(newPass);

    final int rulesMet = _calculateRulesMet(newPass);
    final String strengthLabel = _getStrengthLabel(rulesMet, newPass);
    final Color strengthColor = _getStrengthColor(rulesMet, newPass);

    final bool hasBoth = newPass.isNotEmpty && confirmPass.isNotEmpty;
    final bool passwordsMatch = hasBoth && (newPass == confirmPass);
    final bool passwordsMismatch = hasBoth && (newPass != confirmPass);

    return Scaffold(
      backgroundColor: _canvasBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar Header
            _buildHeader(),
            const Divider(height: 1, thickness: 1, color: _cardBorder),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Circular Reload / Lock Reset Icon Badge
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: _iconBadgeBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.lock_reset,
                          color: _textNavy,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Headline
                    const Text(
                      'Create new password',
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
                      'Choose a strong password to secure your\nacademic account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: _textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Main Form Card Container
                    _buildFormCard(
                      newPass: newPass,
                      confirmPass: confirmPass,
                      rulesMet: rulesMet,
                      strengthLabel: strengthLabel,
                      strengthColor: strengthColor,
                      ruleLength: ruleLength,
                      ruleNumber: ruleNumber,
                      ruleSymbol: ruleSymbol,
                      passwordsMatch: passwordsMatch,
                      passwordsMismatch: passwordsMismatch,
                    ),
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
          // Left: Back button + MET Logo
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                key: const Key('header_back_button'),
                onTap: _handleBack,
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
            'Reset Password',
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

  Widget _buildFormCard({
    required String newPass,
    required String confirmPass,
    required int rulesMet,
    required String strengthLabel,
    required Color strengthColor,
    required bool ruleLength,
    required bool ruleNumber,
    required bool ruleSymbol,
    required bool passwordsMatch,
    required bool passwordsMismatch,
  }) {
    final bool hasNewPassError = _newPasswordError != null;
    final bool hasConfirmPassError = _confirmPasswordError != null;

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
          // NEW PASSWORD Header Row (Label + Strength)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'NEW PASSWORD',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _textNavy,
                  letterSpacing: 0.5,
                ),
              ),
              if (strengthLabel.isNotEmpty)
                RichText(
                  key: const Key('password_strength_indicator'),
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _textNavy,
                    ),
                    children: [
                      const TextSpan(text: 'Strength: '),
                      TextSpan(
                        text: strengthLabel,
                        style: TextStyle(
                          color: strengthColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // New Password Input Container
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasNewPassError ? _fieldErrorRed : _borderLight,
                width: hasNewPassError ? 1.5 : 1.0,
              ),
            ),
            child: TextField(
              key: const Key('new_password_input'),
              controller: _newPasswordController,
              obscureText: _obscureNewPassword,
              style: const TextStyle(fontSize: 14, color: _textNavy),
              onChanged: (_) {
                if (_newPasswordError != null) {
                  setState(() => _newPasswordError = null);
                } else {
                  setState(() {});
                }
              },
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: InputBorder.none,
                prefixIcon: const Icon(
                  Icons.vpn_key_outlined,
                  color: _textMuted,
                  size: 20,
                ),
                hintText: 'Enter new password',
                hintStyle: const TextStyle(
                  color: _placeholderColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                suffixIcon: GestureDetector(
                  key: const Key('toggle_new_password_visibility_button'),
                  onTap: () {
                    setState(() {
                      _obscureNewPassword = !_obscureNewPassword;
                    });
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Icon(
                    _obscureNewPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: _textMuted,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          if (hasNewPassError) ...[
            const SizedBox(height: 4),
            Text(
              _newPasswordError!,
              key: const Key('new_password_error_text'),
              style: const TextStyle(
                color: _fieldErrorRed,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 10),

          // 3-Segment Strength Bar
          _buildStrengthSegments(rulesMet, newPass),
          const SizedBox(height: 20),

          // PASSWORD REQUIREMENTS Checklist
          const Text(
            'PASSWORD REQUIREMENTS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildRequirementChip(
                label: '8+ characters',
                isMet: ruleLength,
                key: const Key('requirement_chip_length'),
              ),
              _buildRequirementChip(
                label: '1 number',
                isMet: ruleNumber,
                key: const Key('requirement_chip_number'),
              ),
              _buildRequirementChip(
                label: '1 symbol',
                isMet: ruleSymbol,
                key: const Key('requirement_chip_symbol'),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // CONFIRM PASSWORD Header
          const Text(
            'CONFIRM PASSWORD',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _textNavy,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),

          // Confirm Password Input Container
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasConfirmPassError ? _fieldErrorRed : _borderLight,
                width: hasConfirmPassError ? 1.5 : 1.0,
              ),
            ),
            child: TextField(
              key: const Key('confirm_password_input'),
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              style: const TextStyle(fontSize: 14, color: _textNavy),
              onChanged: (_) {
                if (_confirmPasswordError != null) {
                  setState(() => _confirmPasswordError = null);
                } else {
                  setState(() {});
                }
              },
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: InputBorder.none,
                prefixIcon: const Icon(
                  Icons.lock_outline,
                  color: _textMuted,
                  size: 20,
                ),
                hintText: 'Confirm new password',
                hintStyle: const TextStyle(
                  color: _placeholderColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                suffixIcon: GestureDetector(
                  key: const Key('toggle_confirm_password_visibility_button'),
                  onTap: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: _textMuted,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          if (hasConfirmPassError) ...[
            const SizedBox(height: 4),
            Text(
              _confirmPasswordError!,
              key: const Key('confirm_password_error_text'),
              style: const TextStyle(
                color: _fieldErrorRed,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],

          // Password Match Feedback
          if (passwordsMatch) ...[
            const SizedBox(height: 8),
            const Row(
              key: Key('passwords_match_indicator'),
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: _successGreen,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  'Passwords match',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _successGreen,
                  ),
                ),
              ],
            ),
          ] else if (passwordsMismatch) ...[
            const SizedBox(height: 8),
            const Row(
              key: Key('passwords_mismatch_indicator'),
              children: [
                Icon(
                  Icons.cancel_outlined,
                  color: _fieldErrorRed,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  'Passwords do not match',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _fieldErrorRed,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),

          // Primary "Reset password" Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('reset_password_button'),
              onPressed: _handleReset,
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
                  Icon(
                    Icons.check,
                    size: 18,
                    color: Colors.white,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Reset password',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrengthSegments(int rulesMet, String password) {
    Color segColor = _borderLight;
    if (password.isNotEmpty) {
      if (rulesMet <= 1) {
        segColor = _errorRed;
      } else if (rulesMet == 2) {
        segColor = _warningAmber;
      } else {
        segColor = _successGreen;
      }
    }

    return Row(
      children: List.generate(3, (index) {
        final bool isFilled = password.isNotEmpty && index < rulesMet;
        return Expanded(
          child: Container(
            key: Key('strength_segment_$index'),
            height: 4,
            margin: EdgeInsets.only(
              left: index == 0 ? 0 : 3,
              right: index == 2 ? 0 : 3,
            ),
            decoration: BoxDecoration(
              color: isFilled ? segColor : _borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRequirementChip({
    required String label,
    required bool isMet,
    required Key key,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isMet ? _successBg : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMet ? _successBorder : _borderLight,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isMet ? Icons.check_circle_outline : Icons.circle_outlined,
            size: 14,
            color: isMet ? _successGreen : _placeholderColor,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isMet ? _successText : _textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
