import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Animated welcome / landing page shown before login.
class LandingPage extends StatefulWidget {
  static const String routeName = '/landing';
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with SingleTickerProviderStateMixin {
  late final AnimationController _reveal;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    // Sheet slides up + fades in after 400ms.
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _reveal.forward();
    });
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _goLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _goStart() {
    final user = context.read<UserProvider>().user;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => user == null ? const LoginScreen() : const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Hero — full-bleed garland image with scrim + headline.
          Expanded(flex: 55, child: _buildHero(context)),
          _buildSheet(),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          'https://images.unsplash.com/photo-1490750967868-88aa4486c946?w=900&q=80&fit=crop',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: AppColors.primaryContainer,
            alignment: Alignment.center,
            child: const Text('💐', style: TextStyle(fontSize: 56)),
          ),
        ),
        // Scrim for text legibility.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0x5900164D), Color(0xE600164D)],
            ),
          ),
        ),
        // Bottom-aligned content: pagination dashes + headline.
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 16, 32, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Fresh flowers for every beautiful moment',
                  style: AppText.display(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Garlands, bouquets & pooja flowers — delivered fresh across Salem.',
                  style: AppText.body(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// White sheet overlapping the hero by -16px, animated in after 400ms.
  Widget _buildSheet() {
    return AnimatedBuilder(
      animation: _reveal,
      builder: (context, _) {
        final sheet = CurvedAnimation(
          parent: _reveal,
          curve: const Interval(0, 0.5, curve: Curves.easeOutCubic),
        );
        return Opacity(
          opacity: sheet.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - sheet.value)),
            child: _sheetContent(),
          ),
        );
      },
    );
  }

  Widget _sheetContent() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: -16),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: AppShadow.upward,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _features.length; i++) _buildFeatureRow(i),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Get Started', onPressed: _goStart),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            width: double.infinity,
            child: TextButton(
              onPressed: _goLogin,
              style: TextButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: AppColors.primary,
                splashFactory: InkRipple.splashFactory,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: Text(
                'I already have an account',
                style: AppText.bodyBold(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const List<_Feature> _features = [
    _Feature(
      icon: Icons.local_shipping,
      bg: AppColors.primaryContainer,
      fg: AppColors.onPrimaryContainer,
      title: 'Same-day delivery',
      subtitle: 'Morning & evening slots across Salem',
    ),
    _Feature(
      icon: Icons.eco,
      bg: AppColors.successContainer,
      fg: AppColors.onSuccessContainer,
      title: 'Farm-fresh guarantee',
      subtitle: 'Hand-picked at 5 AM from local growers',
    ),
    _Feature(
      icon: Icons.inventory_2,
      bg: AppColors.secondaryContainer,
      fg: AppColors.onSecondaryContainer,
      title: 'Small, big & bulk orders',
      subtitle: 'Daily pooja, weddings & wholesale events',
    ),
  ];

  /// Feature row with staggered entrance (0.15 stagger on the reveal controller).
  Widget _buildFeatureRow(int index) {
    return AnimatedBuilder(
      animation: _reveal,
      builder: (context, _) {
        final start = 0.35 + index * 0.15;
        final curve = CurvedAnimation(
          parent: _reveal,
          curve: Interval(start, start + 0.35, curve: Curves.easeOutCubic),
        );
        final f = _features[index];
        return Opacity(
          opacity: curve.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - curve.value)),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: f.bg, shape: BoxShape.circle),
                    child: Icon(f.icon, size: 20, color: f.fg),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.title, style: AppText.bodyBold()),
                        const SizedBox(height: 2),
                        Text(f.subtitle, style: AppText.caption()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Feature {
  final IconData icon;
  final Color bg;
  final Color fg;
  final String title;
  final String subtitle;

  const _Feature({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.title,
    required this.subtitle,
  });
}
