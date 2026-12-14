import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'landing_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  bool _checking = true;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    try {
      final token = await ApiService.getToken();
      if (token != null) {
        final user = await ApiService.getMe(token);
        if (!mounted) return;
        context.read<UserProvider>().user = user;
      }
    } catch (_) {
      // token invalid -> stay logged out
    }
    if (!mounted) return;
    setState(() => _checking = false);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LandingPage()));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// Staggered breathing pulse — 0.2s offset per dot over the 1.2s loop.
  double _dotOpacity(int index) {
    const stagger = 0.2 / 1.2;
    final t = _pulse.value;
    final phase = ((t - index * stagger) % 1.0 + 1.0) % 1.0;
    final wave = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    return 0.3 + 0.7 * Curves.easeInOut.transform(wave);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PetalBackground(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.96 + 0.04 * value, child: child),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo ring — gradient ring around a white circle flower mark.
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: AppColors.signatureGradient,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.22),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.local_florist, size: 48, color: AppColors.primary),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.local_florist, size: 14, color: AppColors.accentOrange),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Chandra Flower Shop',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(),
                ),
                const SizedBox(height: 24),
                Text(
                  'Every Flower Tells a Beautiful Story.',
                  textAlign: TextAlign.center,
                  style: AppText.body(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                // Loading dots — staggered pulse while auth check runs.
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) {
                    const dotColors = [
                      AppColors.primary,
                      AppColors.secondary,
                      AppColors.accentOrange,
                    ];
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < dotColors.length; i++) ...[
                          Opacity(
                            opacity: _checking ? _dotOpacity(i) : 1,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: dotColors[i],
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                            ),
                          ),
                          if (i < dotColors.length - 1) const SizedBox(width: 8),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Fresh flowers, delivered same day',
                  textAlign: TextAlign.center,
                  style: AppText.caption(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
