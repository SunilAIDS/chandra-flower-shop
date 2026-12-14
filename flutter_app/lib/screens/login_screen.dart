import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'home_screen.dart';
import 'otp_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLogin = true;
  bool _obscure = true;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _location = 'salem';
  bool _loading = false;
  String? _error;

  static const List<String> _locations = [
    'salem',
    'chennai',
    'coimbatore',
    'madurai',
    'trichy',
    'mysore',
    'bangalore',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final user = _isLogin
          ? await ApiService.login(_emailController.text.trim(), _passwordController.text, _location)
          : await ApiService.register(
              _nameController.text.trim(),
              _emailController.text.trim(),
              _passwordController.text,
              _location,
            );

      if (!mounted) return;
      context.read<UserProvider>().user = user;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _switchTab(bool login) {
    if (_isLogin == login) return;
    setState(() {
      _isLogin = login;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PetalBackground(child: SizedBox.expand()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.local_florist, size: 24, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isLogin ? 'Welcome back' : 'Create your account',
                    style: AppText.headlineLg(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isLogin
                        ? 'Sign in to browse fresh flowers in your city.'
                        : 'Create an account to order fresh flowers in your city.',
                    style: AppText.body(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),

                  // Segmented Log in / Sign up switch
                  _buildTabs(),
                  const SizedBox(height: 16),

                  // Form card
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!_isLogin)
                          _labeled(
                            'Full name',
                            TextField(
                              controller: _nameController,
                              style: AppText.body(),
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(hintText: 'Priya Sundaram'),
                            ),
                          ),
                        if (!_isLogin) const SizedBox(height: 12),
                        _labeled(
                          'Email',
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: AppText.body(),
                            decoration: const InputDecoration(hintText: 'priya@email.com'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _labeled(
                          'Password',
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscure,
                            style: AppText.body(),
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure ? Icons.visibility : Icons.visibility_off,
                                  size: 20,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (!_isLogin) ...[
                          const SizedBox(height: 12),
                          _labeled(
                            'City',
                            DropdownButtonFormField<String>(
                              initialValue: _locations.contains(_location) ? _location : _locations.first,
                              style: AppText.body(),
                              decoration: InputDecoration(
                                hintText: 'Select your city',
                                prefixIcon: const Icon(Icons.location_on, size: 20, color: AppColors.textSecondary),
                                helperText: 'Shows flowers & garlands fresh in your city',
                                helperStyle: AppText.caption(),
                              ),
                              items: _locations
                                  .map((l) => DropdownMenuItem(
                                        value: l,
                                        child: Text(l[0].toUpperCase() + l.substring(1)),
                                      ))
                                  .toList(),
                              onChanged: (v) => setState(() => _location = v ?? 'salem'),
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: AppText.caption(color: AppColors.error, fontSize: 13),
                          ),
                          if (_error!.contains('already'))
                            TextButton(
                              onPressed: () => setState(() {
                                _isLogin = true;
                                _error = null;
                              }),
                              child: Text(
                                'Login instead',
                                style: AppText.label(color: AppColors.primary),
                              ),
                            ),
                        ],
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: _isLogin ? 'Log In' : 'Create Account',
                          loading: _loading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Divider
                  Row(
                    children: [
                      const Expanded(child: Divider(color: AppColors.border, height: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or continue with', style: AppText.caption()),
                      ),
                      const Expanded(child: Divider(color: AppColors.border, height: 1)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Social login grid
                  Row(
                    children: [
                      Expanded(child: _socialButton('Google', Icons.mail, AppColors.primary)),
                      const SizedBox(width: 12),
                      Expanded(child: _socialButton('Phone OTP', Icons.smartphone, AppColors.secondary)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Footer
                  Text(
                    'By continuing, you agree to our Terms & Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: AppText.caption(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _labeled(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label()),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadow.cardSoft,
      ),
      child: Row(
        children: [
          Expanded(child: _tab('Log in', _isLogin, () => _switchTab(true))),
          Expanded(child: _tab('Sign up', !_isLogin, () => _switchTab(false))),
        ],
      ),
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      height: 40,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Center(
          child: Text(
            label,
            style: active
                ? AppText.label(color: Colors.white, fontSize: 13)
                : AppText.label(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
      ),
    );
  }

  Widget _socialButton(String label, IconData icon, Color color) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadow.cardSoft,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            if (label == 'Phone OTP') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OtpLoginScreen()),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coming soon')),
              );
            }
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(label, style: AppText.label(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
