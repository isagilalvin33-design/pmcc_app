import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/pmcc_colors.dart';
import '../../../core/theme/pmcc_theme.dart';
import '../../../shared/widgets/pmcc_app_background.dart';
import '../../../shared/widgets/pmcc_logo_widget.dart';
import 'providers/auth_providers.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final errorMsg = await ref.read(authProvider.notifier).signInWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    setState(() => _isLoading = false);

    if (mounted) {
      if (errorMsg == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Welcome back! Signed in successfully.'),
            backgroundColor: PMCCColors.deepAubergine,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg.isNotEmpty ? errorMsg : 'Sign in failed. Please check credentials.'),
            backgroundColor: PMCCColors.red,
          ),
        );
      }
    }
  }

  void _continueAsGuest() {
    ref.read(authProvider.notifier).continueAsGuest();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PMCCAppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: isDark ? PMCCColors.deepAubergine : PMCCColors.cleanWhite,
          title: Text('Member Sign In', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary)),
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
                      const Center(
                        child: PMCCLogoWidget(
                          size: 80,
                          showBackgroundAura: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'PMCC',
                        textAlign: TextAlign.center,
                        style: PMCCTypography.inspirational(
                          fontSize: 24,
                          color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'PMCC Mobile',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to sync your bookmarks, prayer requests, and community features.',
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
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: PMCCColors.brandPurple,
                                  borderRadius: PMCCCorners.buttonRadius,
                                ),
                                child: const Text(
                                  'Sign In',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                    color: PMCCColors.cleanWhite,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                borderRadius: PMCCCorners.buttonRadius,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                    'Create Account',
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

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
                      const SizedBox(height: 18),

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
                            return 'Please enter your password';
                          }
                          if (val.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: PMCCColors.brandPurple,
                            shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                          ),
                          child: const Text('Forgot Password?'),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Sign In Button
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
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
                                'Sign In',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                      const SizedBox(height: 18),

                      // Register row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Don\'t have an account?', style: TextStyle(color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody)),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: PMCCColors.brandPurple,
                              shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                            ),
                            child: const Text('Register', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),

                      const Divider(height: 28, thickness: 1),

                      // Guest Browsing option
                      OutlinedButton.icon(
                        onPressed: _continueAsGuest,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: PMCCColors.brandPurple, width: 1.5),
                          foregroundColor: PMCCColors.brandPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: PMCCCorners.buttonRadius,
                          ),
                        ),
                        icon: const Icon(Icons.person_outline_rounded),
                        label: const Text('Continue as Guest Watchman'),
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
