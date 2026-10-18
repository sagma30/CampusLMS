import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Campus LMS OTP Verification Screen
///
/// Matches the Figma reference design (`docs/ui-references/otp-verification.png`):
/// - Canvas: #F4F6F8
/// - Surface: #FFFFFF (24px border radius, 1px #E2E8F0 border)
/// - Brand crimson: #A61B25
/// - Text slate: #1E293B
/// - Muted text: #64748B / #94A3B8
/// - Active cell border: #2563EB
/// - Circular badge: #EBF0F7 with dark lock overlay
class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final int initialCountdownSeconds;
  final VoidCallback? onBack;
  final ValueChanged<String>? onVerifyCode;
  final VoidCallback? onResendCode;

  const OtpVerificationScreen({
    super.key,
    this.email = 'm••••••@college.edu',
    this.initialCountdownSeconds = 60,
    this.onBack,
    this.onVerifyCode,
    this.onResendCode,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const Color _canvasBg = Color(0xFFF4F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _brandRed = Color(0xFFA61B25);
  static const Color _textNavy = Color(0xFF1E293B);
  static const Color _textMuted = Color(0xFF64748B);
  static const Color _placeholderColor = Color(0xFF94A3B8);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _cardBorder = Color(0xFFE2E8F0);
  static const Color _focusBorder = Color(0xFF2563EB);
  static const Color _fieldErrorRed = Color(0xFFDC2626);
  static const Color _iconBadgeBg = Color(0xFFEBF0F7);
  static const Color _avatarBg = Color(0xFFEDF2F7);

  static const int _otpLength = 6;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  Timer? _resendTimer;
  late int _remainingSeconds;
  String? _otpError;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.initialCountdownSeconds;

    _controllers = List.generate(
      _otpLength,
      (index) => TextEditingController(),
    );

    _focusNodes = List.generate(
      _otpLength,
      (index) => FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.backspace) {
            if (_controllers[index].text.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
              _controllers[index - 1].clear();
              return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
      ),
    );

    for (int i = 0; i < _otpLength; i++) {
      _focusNodes[i].addListener(() {
        if (mounted) setState(() {});
      });
    }

    if (_remainingSeconds > 0) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.maybePop(context);
    }
  }

  String _formatMaskedEmail(String rawEmail) {
    if (rawEmail.contains('•')) {
      return rawEmail;
    }
    if (rawEmail.contains('@')) {
      final parts = rawEmail.split('@');
      final name = parts[0];
      final domain = parts[1];
      if (name.isNotEmpty) {
        return '${name[0]}••••••@$domain';
      }
    }
    return 'm••••••@college.edu';
  }

  String _formatTime(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _onDigitChanged(int index, String value) {
    if (_otpError != null) {
      setState(() => _otpError = null);
    }

    // Handle multi-character paste
    if (value.length > 1) {
      final String digitsOnly = value.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < digitsOnly.length && (index + i) < _otpLength; i++) {
        _controllers[index + i].text = digitsOnly[i];
      }
      final int nextFocusIndex = (index + digitsOnly.length).clamp(0, _otpLength - 1);
      _focusNodes[nextFocusIndex].requestFocus();
      return;
    }

    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  void _handleResendCode() {
    if (_remainingSeconds > 0 || widget.onResendCode == null) {
      return;
    }
    widget.onResendCode!();
    setState(() {
      _remainingSeconds = widget.initialCountdownSeconds > 0
          ? widget.initialCountdownSeconds
          : 60;
    });
    _startTimer();
  }

  void _handleVerify() {
    final String enteredOtp = _controllers.map((c) => c.text.trim()).join();

    if (enteredOtp.length < _otpLength) {
      setState(() {
        _otpError = 'Please enter the complete 6-digit verification code';
      });
      return;
    }

    setState(() {
      _otpError = null;
    });

    widget.onVerifyCode?.call(enteredOtp);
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

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // "< STEP 2 OF 4" Progress Action
                    _buildStepIndicator(),
                    const SizedBox(height: 16),

                    // Main Verification Card
                    _buildVerificationCard(),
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
            'OTP Verification',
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

  Widget _buildStepIndicator() {
    return GestureDetector(
      key: const Key('step_back_button'),
      onTap: _handleBack,
      behavior: HitTestBehavior.opaque,
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chevron_left,
              size: 20,
              color: _textMuted,
            ),
            SizedBox(width: 2),
            Text(
              'STEP 2 OF 4',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationCard() {
    final String maskedEmail = _formatMaskedEmail(widget.email);
    final bool isTimerActive = _remainingSeconds > 0;
    final bool canResend = !isTimerActive && widget.onResendCode != null;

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circular Badge with Lock Overlay
          _buildBadgeWithLock(),
          const SizedBox(height: 18),

          // Headline
          const Text(
            'Verify email',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: _textNavy,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle & Masked Email
          const Text(
            'Enter the 6–digit code sent to',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            maskedEmail,
            key: const Key('masked_email_text'),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _textNavy,
            ),
          ),
          const SizedBox(height: 24),

          // Six-Digit OTP Input Cells Row
          _buildOtpCellsRow(),

          // Inline Error Message
          if (_otpError != null) ...[
            const SizedBox(height: 8),
            Text(
              _otpError!,
              key: const Key('otp_error_text'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _fieldErrorRed,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 18),

          // Resend Code Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Timer countdown display
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 16,
                    color: _textMuted,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Resend code in ',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: _textMuted,
                    ),
                  ),
                  Text(
                    _formatTime(_remainingSeconds),
                    key: const Key('timer_countdown_text'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _textNavy,
                    ),
                  ),
                ],
              ),

              // Resend action button
              GestureDetector(
                key: const Key('resend_code_button'),
                onTap: canResend ? _handleResendCode : null,
                behavior: HitTestBehavior.opaque,
                child: Text(
                  'Resend code',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: canResend ? _textNavy : _placeholderColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Primary "Verify & Continue →" Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('verify_continue_button'),
              onPressed: _handleVerify,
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
                    'Verify & Continue',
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

  Widget _buildBadgeWithLock() {
    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Outer circular badge
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: _iconBadgeBg,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.mark_email_read_outlined,
                color: _textNavy,
                size: 26,
              ),
            ),
          ),

          // Mini Lock Overlay Badge
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: _textNavy,
                shape: BoxShape.circle,
                border: Border.all(color: _cardBg, width: 2),
              ),
              child: const Center(
                child: Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpCellsRow() {
    final bool hasError = _otpError != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_otpLength, (index) {
        final bool isFocused = _focusNodes[index].hasFocus;

        Color borderColor;
        double borderWidth;
        if (hasError) {
          borderColor = _fieldErrorRed;
          borderWidth = 1.5;
        } else if (isFocused) {
          borderColor = _focusBorder;
          borderWidth = 1.5;
        } else {
          borderColor = _borderLight;
          borderWidth = 1.0;
        }

        return Container(
          width: 44,
          height: 54,
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: Center(
            child: TextField(
              key: Key('otp_input_$index'),
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _textNavy,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              onChanged: (value) => _onDigitChanged(index, value),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
        );
      }),
    );
  }
}
