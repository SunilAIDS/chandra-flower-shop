import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'home_screen.dart';

/// Phone OTP login (Twilio SMS via backend).
/// Step 1: enter mobile number -> OTP sent by SMS.
/// Step 2: enter the 6-digit code -> auto-register on first login.
class OtpLoginScreen extends StatefulWidget {
  const OtpLoginScreen({super.key});

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _codeSent = false;
  bool _loading = false;
  String? _error;
  String? _devCode;
  int _resendIn = 0;
  Timer? _timer;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _nameCtrl.dispose();
    _otpCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendIn = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_resendIn <= 1) {
        t.cancel();
        setState(() => _resendIn = 0);
      } else {
        setState(() => _resendIn--);
      }
    });
  }

  String _cleanPhone() => _phoneCtrl.text.replaceAll(RegExp(r'[\s-]'), '');

  Future<void> _sendOtp() async {
    final phone = _cleanPhone();
    if (phone.length < 10) {
      setState(() => _error = 'Enter a valid 10-digit mobile number');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.requestPhoneOtp(phone);
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _devCode = res['devCode'] as String?;
      });
      _startResendTimer();
      if (_devCode != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dev mode (SMS not configured): OTP is $_devCode')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify() async {
    final code = _otpCtrl.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-digit OTP');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await ApiService.verifyPhoneOtp(
        _cleanPhone(),
        code,
        name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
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

  Widget _labeled(String label, Widget field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.label()),
          const SizedBox(height: 6),
          field,
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PetalBackground(child: SizedBox.expand()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.smartphone, size: 24, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  Text('Login with Phone OTP', style: AppText.headlineLg()),
                  const SizedBox(height: 6),
                  Text(
                    _codeSent
                        ? 'We sent a 6-digit code to ${_cleanPhone()}.'
                        : 'No password needed. We will SMS a one-time code to your mobile number.',
                    style: AppText.body(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _labeled(
                          'Mobile number',
                          TextField(
                            controller: _phoneCtrl,
                            enabled: !_codeSent,
                            keyboardType: TextInputType.phone,
                            style: AppText.body(),
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(
                              hintText: '9876543210',
                              prefixIcon: Icon(Icons.phone_android, size: 20, color: AppColors.textSecondary),
                            ),
                          ),
                        ),
                        if (_codeSent) ...[
                          const SizedBox(height: 12),
                          _labeled(
                            'Your name (new users)',
                            TextField(
                              controller: _nameCtrl,
                              style: AppText.body(),
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(hintText: 'Priya Sundaram'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _labeled(
                            'OTP code',
                            TextField(
                              controller: _otpCtrl,
                              keyboardType: TextInputType.number,
                              style: AppText.body(),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: const InputDecoration(
                                hintText: '••••••',
                                prefixIcon: Icon(Icons.lock_outline, size: 20, color: AppColors.textSecondary),
                              ),
                            ),
                          ),
                          if (_devCode != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Dev mode — OTP: $_devCode (SMS not configured yet)',
                              style: AppText.caption(color: AppColors.secondary, fontSize: 13),
                            ),
                          ],
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: AppText.caption(color: AppColors.error, fontSize: 13),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (!_codeSent)
                          PrimaryButton(
                            label: 'Send OTP',
                            icon: Icons.sms,
                            loading: _loading,
                            onPressed: _loading ? null : _sendOtp,
                          )
                        else ...[
                          PrimaryButton(
                            label: 'Verify & Login',
                            icon: Icons.check_circle,
                            loading: _loading,
                            onPressed: _loading ? null : _verify,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _resendIn > 0 || _loading
                                ? null
                                : () {
                                    setState(() => _codeSent = false);
                                    _sendOtp();
                                  },
                            child: Text(
                              _resendIn > 0 ? 'Resend OTP in ${_resendIn}s' : 'Resend OTP',
                              style: AppText.label(
                                color: _resendIn > 0 ? AppColors.textSecondary : AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'OTP is valid for 10 minutes. Max 5 attempts per code.',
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
}
