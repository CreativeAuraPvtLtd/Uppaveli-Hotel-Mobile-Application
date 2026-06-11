import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/widgets/page_routes.dart';
import '../core/widgets/apple_name_prompt.dart';

import 'homeP.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  bool _acceptTerms = false;
  bool _optInOffers = false;

  String _countryCode = '+94';

  static const List<_CountryCodeItem> _countryCodes = [
    _CountryCodeItem(flag: '🇱🇰', code: '+94', label: 'Sri Lanka'),
    _CountryCodeItem(flag: '🇮🇳', code: '+91', label: 'India'),
    _CountryCodeItem(flag: '🇺🇸', code: '+1', label: 'United States'),
    _CountryCodeItem(flag: '🇬🇧', code: '+44', label: 'United Kingdom'),
    _CountryCodeItem(flag: '🇨🇦', code: '+1', label: 'Canada'),
    _CountryCodeItem(flag: '🇦🇺', code: '+61', label: 'Australia'),
    _CountryCodeItem(flag: '🇳🇿', code: '+64', label: 'New Zealand'),
    _CountryCodeItem(flag: '🇦🇪', code: '+971', label: 'UAE'),
    _CountryCodeItem(flag: '🇸🇦', code: '+966', label: 'Saudi Arabia'),
    _CountryCodeItem(flag: '🇶🇦', code: '+974', label: 'Qatar'),
    _CountryCodeItem(flag: '🇴🇲', code: '+968', label: 'Oman'),
    _CountryCodeItem(flag: '🇰🇼', code: '+965', label: 'Kuwait'),
    _CountryCodeItem(flag: '🇲🇾', code: '+60', label: 'Malaysia'),
    _CountryCodeItem(flag: '🇸🇬', code: '+65', label: 'Singapore'),
    _CountryCodeItem(flag: '🇹🇭', code: '+66', label: 'Thailand'),
    _CountryCodeItem(flag: '🇮🇩', code: '+62', label: 'Indonesia'),
    _CountryCodeItem(flag: '🇵🇭', code: '+63', label: 'Philippines'),
    _CountryCodeItem(flag: '🇯🇵', code: '+81', label: 'Japan'),
    _CountryCodeItem(flag: '🇰🇷', code: '+82', label: 'South Korea'),
    _CountryCodeItem(flag: '🇨🇳', code: '+86', label: 'China'),
    _CountryCodeItem(flag: '🇭🇰', code: '+852', label: 'Hong Kong'),
    _CountryCodeItem(flag: '🇫🇷', code: '+33', label: 'France'),
    _CountryCodeItem(flag: '🇩🇪', code: '+49', label: 'Germany'),
    _CountryCodeItem(flag: '🇮🇹', code: '+39', label: 'Italy'),
    _CountryCodeItem(flag: '🇪🇸', code: '+34', label: 'Spain'),
    _CountryCodeItem(flag: '🇳🇱', code: '+31', label: 'Netherlands'),
    _CountryCodeItem(flag: '🇸🇪', code: '+46', label: 'Sweden'),
    _CountryCodeItem(flag: '🇳🇴', code: '+47', label: 'Norway'),
    _CountryCodeItem(flag: '🇩🇰', code: '+45', label: 'Denmark'),
    _CountryCodeItem(flag: '🇨🇭', code: '+41', label: 'Switzerland'),
  ];

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) async {
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }

      if (next.isAuthenticated && next.user != null) {
        if (previous?.isAuthenticated != true) {

          if (needsAppleNamePrompt(next.user)) {
            await showAppleNamePrompt(context, next.user!);
          }

          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            FadeInOutPageRoute(
              page: HomePage(
                initialTabIndex: 0,
              ),
            ),
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/splash_bg_new.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.6),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back,
                                    color: Colors.white),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Center(
                          child: Column(
                            children: [
                              Text(
                                'Create Account',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                  fontFamily: 'Playfair Display',
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Join Uppuveli Beach Resort',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.8),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        _buildForm(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    final authState = ref.watch(authProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _modernField(
                controller: _firstName,
                hint: 'First Name',
                icon: Icons.person_outline,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _modernField(
                controller: _lastName,
                hint: 'Last Name',
                icon: Icons.person_outline,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        _modernField(
          controller: _email,
          hint: 'Email Address',
          icon: Icons.email_outlined,
          inputType: TextInputType.emailAddress,
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _countryCode,
                  dropdownColor: const Color(0xFF2C2C2C),
                  icon:
                      const Icon(Icons.arrow_drop_down, color: Colors.white70),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  items: _countryCodes
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.code,
                          child: Text('${c.flag} ${c.code}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _countryCode = v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _modernField(
                controller: _phone,
                hint: 'Phone Number',
                icon: Icons.phone_outlined,
                inputType: TextInputType.phone,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        _modernField(
          controller: _password,
          hint: 'Password',
          icon: Icons.lock_outline,
          isPassword: true,
          obscureText: _obscurePassword,
          onToggleObscure: () =>
              setState(() => _obscurePassword = !_obscurePassword),
        ),

        const SizedBox(height: 12),

        _modernField(
          controller: _confirmPassword,
          hint: 'Confirm Password',
          icon: Icons.lock_outline,
          isPassword: true,
          obscureText: _obscureConfirm,
          onToggleObscure: () =>
              setState(() => _obscureConfirm = !_obscureConfirm),
          inputAction: TextInputAction.done,
        ),

        const SizedBox(height: 16),

        _checkboxRow(
          value: _acceptTerms,
          onChanged: (v) => setState(() => _acceptTerms = v ?? false),
          textWidget: Row(
            children: [
              Text(
                'I accept the ',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.9), fontSize: 13),
              ),
              GestureDetector(
                onTap: _onTermsTap,
                child: Text(
                  'terms & conditions',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.gold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        _checkboxRow(
          value: _optInOffers,
          onChanged: (v) => setState(() => _optInOffers = v ?? false),
          textWidget: Text(
            'Opt-in for exclusive promotions and offers',
            style:
                TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13),
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            onPressed: authState.isLoading ? null : _onCreateAccount,
            child: authState.isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        _buildSocialLogin(),
      ],
    );
  }

  Widget _modernField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
    TextInputAction inputAction = TextInputAction.next,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: inputType,
        textInputAction: inputAction,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        cursorColor: AppColors.gold,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
          prefixIcon: Icon(icon, color: Colors.white70, size: 22),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white70,
                    size: 22,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _checkboxRow({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required Widget textWidget,
  }) {
    return Row(
      children: [
        SizedBox(
          height: 24,
          width: 24,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.gold,
            checkColor: Colors.black,
            side: BorderSide(color: Colors.white.withOpacity(0.5), width: 2),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: textWidget),
      ],
    );
  }

  void _onTermsTap() {
  }

  Future<void> _onCreateAccount() async {
    final first = _firstName.text.trim();
    final last = _lastName.text.trim();
    final email = _email.text.trim();
    final password = _password.text.trim();
    final confirm = _confirmPassword.text.trim();
    final phone = _phone.text.trim();

    if (first.isEmpty ||
        last.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must accept the terms & conditions')),
      );
      return;
    }

    final displayName = '$first $last';
    final fullPhone = '$_countryCode$phone';

    await ref.read(authProvider.notifier).signUpWithEmail(
          email: email,
          password: password,
          displayName: displayName,
          phoneNumber: fullPhone,
        );
  }

  Future<void> _onGoogleLogin() async {
    await ref.read(authProvider.notifier).signInWithGoogle();
  }

  Future<void> _onAppleLogin() async {
    await ref.read(authProvider.notifier).signInWithApple();
  }

  Widget _buildSocialLogin() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: Colors.white24)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Or continue with',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ),
            Expanded(child: Divider(color: Colors.white24)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _socialButton(
              child: Image.asset('assets/icons/googlelogo.png'),
              onTap: _onGoogleLogin,
            ),
            if (!Platform.isAndroid) ...[
              const SizedBox(width: 20),
              _socialButton(
                child: const Icon(Icons.apple, color: Colors.white, size: 30),
                onTap: _onAppleLogin,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _socialButton({required Widget child, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _CountryCodeItem {
  final String flag;
  final String code;
  final String label;
  const _CountryCodeItem({
    required this.flag,
    required this.code,
    required this.label,
  });
}
