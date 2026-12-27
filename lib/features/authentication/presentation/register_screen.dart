import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/pmcc_colors.dart';
import '../../../core/theme/pmcc_theme.dart';
import '../../../shared/widgets/pmcc_app_background.dart';
import '../../../shared/widgets/pmcc_logo_widget.dart';
import 'providers/auth_providers.dart';
import 'login_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final errorMsg = await ref.read(authProvider.notifier).signUpWithEmail(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          phoneNumber: _phoneController.text.trim(),
        );
    setState(() => _isLoading = false);

    if (mounted) {
      if (errorMsg == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully! Welcome to PMCC.'),
            backgroundColor: PMCCColors.deepAubergine,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg.isNotEmpty ? errorMsg : 'Registration failed. Please try again.'),
            backgroundColor: PMCCColors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PMCCAppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: isDark ? PMCCColors.deepAubergine : PMCCColors.cleanWhite,
          title: Text('Member Registration', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary)),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.all(28.0),
                decoration: BoxDecoration(
                  color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                  borderRadius: PMCCCorners.cardRadius,
                  border: Border.all(
                    color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: PMCCColors.deepAubergine.withValues(alpha: isDark ? 0.3 : 0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: PMCCLogoWidget(size: 80, showBackgroundAura: true)),
                      const SizedBox(height: 12),
                      Text(
                        'PMCC',
                        textAlign: TextAlign.center,
                        style: PMCCTypography.inspirational(
                          fontSize: 22,
                          color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'PMCC Mobile',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create an account to stay connected with fellowship, prayer wall, and devotions.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Tab Switcher between Sign In and Create Account
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? PMCCColors.darkSurface : PMCCColors.paleLavender,
                          borderRadius: PMCCCorners.buttonRadius,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LoginScreen(),
                                    ),
                                  );
                                },
                                borderRadius: PMCCCorners.buttonRadius,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                    'Sign In',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                      color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: PMCCColors.brandPurple,
                                  borderRadius: PMCCCorners.buttonRadius,
                                ),
                                child: const Text(
                                  'Create Account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                    color: PMCCColors.cleanWhite,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Full Name
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: const Icon(Icons.person_outline_rounded, color: PMCCColors.brandPurple),
                          border: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.borderLight, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.brandPurple, width: 2),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter your full name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Email
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: const Icon(Icons.email_outlined, color: PMCCColors.brandPurple),
                          border: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.borderLight, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.brandPurple, width: 2),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!val.contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Phone Number
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Phone Number (Optional)',
                          prefixIcon: const Icon(Icons.phone_outlined, color: PMCCColors.brandPurple),
                          border: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.borderLight, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.brandPurple, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: PMCCColors.brandPurple),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() => _obscurePassword = !_obscurePassword);
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.borderLight, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.brandPurple, width: 2),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter a password';
                          }
                          if (val.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: const Icon(Icons.lock_reset_rounded, color: PMCCColors.brandPurple),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.borderLight, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: PMCCCorners.inputRadius,
                            borderSide: const BorderSide(color: PMCCColors.brandPurple, width: 2),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (val != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 28),

                      // Register Button
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: PMCCColors.brandPurple,
                          foregroundColor: PMCCColors.cleanWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: PMCCCorners.buttonRadius,
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: PMCCColors.cleanWhite,
                                ),
                              )
                            : const Text(
                                'Create Account',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                      const SizedBox(height: 18),

                      // Already have account row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Already have an account?', style: TextStyle(color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody)),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LoginScreen(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: PMCCColors.brandPurple,
                              shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                            ),
                            child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
