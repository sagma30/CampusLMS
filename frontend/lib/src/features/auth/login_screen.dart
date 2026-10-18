import 'dart:async';
import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';

/// Campus LMS Login Screen
/// 
/// Matches the Figma reference design:
/// - Canvas: #F4F6F8
/// - Surface: #FFFFFF (24px border radius, 1px #E2E8F0 border)
/// - Brand crimson: #A61B25
/// - Text slate: #1E293B
/// - Muted text: #64748B / #94A3B8
/// - Alert banner: #FEF2F2 with #FECACA border and #991B1B text
class LoginScreen extends StatefulWidget {
  final bool initialShowInvalidCredentialsBanner;
  final VoidCallback? onForgotPassword;
  final VoidCallback? onBack;
  final FutureOr<void> Function(String collegeId, String password)? onSignIn;

  const LoginScreen({
    super.key,
    this.initialShowInvalidCredentialsBanner = true,
    this.onForgotPassword,
    this.onBack,
    this.onSignIn,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Theme color constants derived from visual reference
  static const Color _canvasBg = Color(0xFFF4F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _brandRed = Color(0xFFA61B25);
  static const Color _brandNavy = Color(0xFF314B6B);
  static const Color _textNavy = Color(0xFF1E293B);
  static const Color _textMuted = Color(0xFF64748B);
  static const Color _placeholderColor = Color(0xFF94A3B8);
  static const Color _borderLight = Color(0xFFCBD5E1);
  static const Color _cardBorder = Color(0xFFCBD5E1);
  static const Color _errorBannerBg = Color(0xFFFEF2F2);
  static const Color _errorBannerBorder = Color(0xFFFECACA);
  static const Color _errorBannerText = Color(0xFF991B1B);
  static const Color _errorIconRed = Color(0xFFDC2626);
  static const Color _fieldErrorRed = Color(0xFFDC2626);

  final TextEditingController _collegeIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _keepMeSignedIn = false;
  late bool _showInvalidCredentialsBanner;
  bool _isLoading = false;
  String? _generalError;

  String? _collegeIdError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _showInvalidCredentialsBanner = widget.initialShowInvalidCredentialsBanner;
  }

  @override
  void dispose() {
    _collegeIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_isLoading) return;

    final String collegeId = _collegeIdController.text.trim();
    final String password = _passwordController.text;

    setState(() {
      _collegeIdError = collegeId.isEmpty ? 'College ID is required' : null;
      _passwordError = password.isEmpty ? 'Password is required' : null;
      // Note: Empty-field validation does NOT trigger the invalid credentials banner.
    });

    if (collegeId.isNotEmpty && password.isNotEmpty) {
      if (widget.onSignIn == null) return;

      setState(() {
        _isLoading = true;
        _generalError = null;
        _showInvalidCredentialsBanner = false;
      });

      try {
        await widget.onSignIn!(collegeId, password);
      } on InvalidCredentialsException {
        if (!mounted) return;
        setState(() {
          _showInvalidCredentialsBanner = true;
          _generalError = null;
        });
      } on NetworkException catch (e) {
        if (!mounted) return;
        setState(() {
          _generalError = e.message;
          _showInvalidCredentialsBanner = false;
        });
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() {
          _generalError = e.message;
          _showInvalidCredentialsBanner = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _generalError = 'An unexpected error occurred. Please try again.';
          _showInvalidCredentialsBanner = false;
        });
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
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
            _buildHeader(),
            const Divider(height: 1, thickness: 1, color: _cardBorder),

            // Scrollable Body Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // Centered App Icon Emblem
                    _buildAppEmblem(),
                    const SizedBox(height: 12),

                    // "CampusLMS" Wordmark
                    _buildWordmark(),
                    const SizedBox(height: 26),

                    // Main Form Card Container
                    _buildFormCard(),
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
          // Back Arrow Button
          GestureDetector(
            key: const Key('header_back_button'),
            onTap: widget.onBack,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(
                Icons.arrow_back,
                color: _textNavy,
                size: 22,
              ),
            ),
          ),

          // MET Portal Badge & Title
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/images/met_logo.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'MET Portal',
                style: TextStyle(
                  color: _textNavy,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppEmblem() {
    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Image.asset(
            'assets/images/met_logo.png',
            width: 42,
            height: 42,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  Widget _buildWordmark() {
    return RichText(
      text: const TextSpan(
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        children: [
          TextSpan(
            text: 'Campus',
            style: TextStyle(color: _brandNavy),
          ),
          TextSpan(
            text: 'LMS',
            style: TextStyle(color: _brandRed),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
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
          // Headline
          const Text(
            'Welcome back',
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
            'Sign in to continue',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: _textMuted,
            ),
          ),

          // Controllable Invalid Credentials Alert Banner
          if (_showInvalidCredentialsBanner) ...[
            const SizedBox(height: 18),
            _buildInvalidCredentialsBanner(),
          ],

          // General / Network / Server Error Alert Banner
          if (_generalError != null) ...[
            const SizedBox(height: 18),
            _buildGeneralErrorBanner(),
          ],

          const SizedBox(height: 20),

          // College ID Input Field
          _buildCollegeIdField(),
          const SizedBox(height: 18),

          // Password Input Field
          _buildPasswordField(),
          const SizedBox(height: 16),

          // "Keep me signed in" Checkbox Row
          _buildKeepMeSignedInRow(),
          const SizedBox(height: 24),

          // Primary "Sign in →" Button
          _buildSignInButton(),
        ],
      ),
    );
  }

  Widget _buildInvalidCredentialsBanner() {
    return Container(
      key: const Key('invalid_credentials_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _errorBannerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _errorBannerBorder, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.error,
            color: _errorIconRed,
            size: 18,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Incorrect ID or password. Please try again.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _errorBannerText,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            key: const Key('dismiss_error_banner_button'),
            onTap: () {
              setState(() {
                _showInvalidCredentialsBanner = false;
              });
            },
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.close,
                color: _errorBannerText,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralErrorBanner() {
    return Container(
      key: const Key('general_error_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _errorBannerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _errorBannerBorder, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.error,
            color: _errorIconRed,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _generalError!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _errorBannerText,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            key: const Key('dismiss_general_error_banner_button'),
            onTap: () {
              setState(() {
                _generalError = null;
              });
            },
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.close,
                color: _errorBannerText,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollegeIdField() {
    final bool hasError = _collegeIdError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'College ID',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _textNavy,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError ? _fieldErrorRed : _borderLight,
              width: hasError ? 1.5 : 1.0,
            ),
          ),
          child: TextField(
            key: const Key('college_id_input'),
            controller: _collegeIdController,
            style: const TextStyle(fontSize: 14, color: _textNavy),
            onChanged: (_) {
              if (_collegeIdError != null) {
                setState(() => _collegeIdError = null);
              }
            },
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              border: InputBorder.none,
              prefixIcon: Icon(
                Icons.badge_outlined,
                color: _textMuted,
                size: 20,
              ),
              hintText: 'e.g. STU-2024-889 or name@college.edu',
              hintStyle: TextStyle(
                color: _placeholderColor,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            _collegeIdError!,
            key: const Key('college_id_error_text'),
            style: const TextStyle(
              color: _fieldErrorRed,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPasswordField() {
    final bool hasError = _passwordError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Password',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textNavy,
              ),
            ),
            GestureDetector(
              key: const Key('forgot_password_link'),
              onTap: widget.onForgotPassword,
              behavior: HitTestBehavior.opaque,
              child: const Text(
                'Forgot password?',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _brandNavy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError ? _fieldErrorRed : _borderLight,
              width: hasError ? 1.5 : 1.0,
            ),
          ),
          child: TextField(
            key: const Key('password_input'),
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: const TextStyle(fontSize: 14, color: _textNavy),
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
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
              hintText: 'Enter institutional password',
              hintStyle: const TextStyle(
                color: _placeholderColor,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              suffixIcon: GestureDetector(
                key: const Key('toggle_password_visibility_button'),
                onTap: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: _textMuted,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            _passwordError!,
            key: const Key('password_error_text'),
            style: const TextStyle(
              color: _fieldErrorRed,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKeepMeSignedInRow() {
    return GestureDetector(
      key: const Key('keep_me_signed_in_row'),
      onTap: () {
        setState(() {
          _keepMeSignedIn = !_keepMeSignedIn;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              key: const Key('keep_me_signed_in_checkbox'),
              value: _keepMeSignedIn,
              activeColor: _brandRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              side: const BorderSide(color: _borderLight, width: 1.5),
              onChanged: (bool? value) {
                setState(() {
                  _keepMeSignedIn = value ?? false;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Keep me signed in',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        key: const Key('sign_in_button'),
        onPressed: _isLoading ? null : _handleSignIn,
        style: ElevatedButton.styleFrom(
          backgroundColor: _brandRed,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xB3A61B25),
          disabledForegroundColor: const Color(0xCCFFFFFF),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: _isLoading
            ? const SizedBox(
                key: Key('sign_in_loading_indicator'),
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Sign in',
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
    );
  }
}
