import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

// ─────────────────────────────────────────────
// Artisan Authentication Screen
// ─────────────────────────────────────────────
class ArtisanAuthScreen extends StatefulWidget {
  final VoidCallback? onAuthSuccess;
  final VoidCallback? onBackToTypeSelection;

  const ArtisanAuthScreen({
    super.key,
    this.onAuthSuccess,
    this.onBackToTypeSelection,
  });

  @override
  State<ArtisanAuthScreen> createState() => _ArtisanAuthScreenState();
}

class _ArtisanAuthScreenState extends State<ArtisanAuthScreen> {
  bool _isLogin = true;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _craftTypeController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _craftTypeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    bool ok;
    if (_isLogin) {
      ok = await AuthService().login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
    } else {
      final username = _emailController.text.trim().split('@').first;
      ok = await AuthService().register(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
        username,
        role: 'artisan',
      );
    }

    if (!mounted) return;
    if (ok) {
      widget.onAuthSuccess?.call();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AuthService().errorMessage ?? 'Authentication failed'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 32),
              
              // Back button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: widget.onBackToTypeSelection,
                      icon: const Icon(Icons.arrow_back, color: AppColors.culturalHeritage),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // White card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 36, 28, 32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: AppColors.culturalHeritage.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.handyman,
                                color: AppColors.culturalHeritage,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isLogin ? 'Welcome Back' : 'Join Artisans',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    _isLogin ? 'Artisan Portal' : 'Register your craft',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Name field (sign up only)
                        if (!_isLogin) ...[
                          _AuthTextField(
                            label: 'FULL NAME',
                            hint: 'Enter your full name',
                            controller: _nameController,
                            icon: Icons.person,
                          ),
                          const SizedBox(height: 20),
                        ],
                        
                        // Craft type field (sign up only)
                        if (!_isLogin) ...[
                          _AuthTextField(
                            label: 'CRAFT TYPE',
                            hint: 'e.g., Pottery, Weaving, Woodwork',
                            controller: _craftTypeController,
                            icon: Icons.handyman,
                          ),
                          const SizedBox(height: 20),
                        ],
                        
                        // Location field (sign up only)
                        if (!_isLogin) ...[
                          _AuthTextField(
                            label: 'WORKSHOP LOCATION',
                            hint: 'City, Region',
                            controller: _locationController,
                            icon: Icons.location_on,
                          ),
                          const SizedBox(height: 20),
                        ],
                        
                        // Email field
                        _AuthTextField(
                          label: 'EMAIL',
                          hint: 'Enter your email',
                          controller: _emailController,
                          icon: Icons.email,
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Enter a valid email'
                              : null,
                        ),
                        const SizedBox(height: 20),
                        
                        // Password field
                        _AuthTextField(
                          label: 'PASSWORD',
                          hint: 'Enter your password',
                          controller: _passwordController,
                          icon: Icons.lock,
                          isPassword: true,
                          validator: (v) => (v == null || v.length < 8)
                              ? 'Min 8 characters'
                              : null,
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Auth button
                        _AuthButton(
                          label: _isLogin ? 'LOGIN AS ARTISAN' : 'REGISTER AS ARTISAN',
                          onTap: _handleAuth,
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Toggle auth mode
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isLogin ? 'Not an artisan yet? ' : 'Already have an account? ',
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _isLogin = !_isLogin),
                              child: Text(
                                _isLogin ? 'Sign Up' : 'Login',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.culturalHeritage,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Custom Widgets
// ─────────────────────────────────────────────
class _AuthTextField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const _AuthTextField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8EAED)),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: isPassword,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
              prefixIcon: Icon(icon, color: AppColors.culturalHeritage, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AuthButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.culturalHeritage,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.culturalHeritage.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
