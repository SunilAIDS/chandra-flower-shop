import 'package:flutter/material.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'home_screen.dart';

/// Order confirmed — celebration header, order details card,
/// 3-dot timeline, Track Order / WhatsApp / Continue shopping actions.
class OrderConfirmedScreen extends StatefulWidget {
  final int orderId;
  final double total;
  final List<OrderItem> items;

  const OrderConfirmedScreen({
    super.key,
    required this.orderId,
    required this.total,
    this.items = const [],
  });

  @override
  State<OrderConfirmedScreen> createState() => _OrderConfirmedScreenState();
}

class _OrderConfirmedScreenState extends State<OrderConfirmedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // 1. Decorative confetti petals.
          Positioned(
            top: -28,
            left: -28,
            child: ClipRect(
              child: Transform.rotate(
                angle: 0.6,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 48,
            left: 44,
            child: ClipRect(
              child: Transform.rotate(
                angle: -0.5,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: -36,
            right: -32,
            child: ClipRect(
              child: Transform.rotate(
                angle: -0.4,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 2. Celebration header.
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.elasticOut,
                        builder: (_, value, child) => Transform.scale(
                          scale: value,
                          child: child,
                        ),
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: AppColors.successContainer,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.success.withValues(alpha: 0.18),
                                blurRadius: 32,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_circle,
                            size: 44,
                            color: AppColors.onSuccessContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Order placed successfully!',
                        textAlign: TextAlign.center,
                        style: AppText.headlineLg(),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your flowers are being hand-tied with care.',
                        textAlign: TextAlign.center,
                        style: AppText.body(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  // 3. Order details card.
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: _detailsCard(),
                    ),
                  ),
                  // 4. Actions.
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrimaryButton(
                        label: 'Track Order',
                        onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HomeScreen(initialIndex: 2),
                          ),
                          (route) => false,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'WhatsApp us',
                        icon: Icons.chat,
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('WhatsApp support: +91 98765 43210')),
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HomeScreen(initialIndex: 1),
                          ),
                          (route) => false,
                        ),
                        child: Text('Continue shopping', style: AppText.label(color: AppColors.primary)),
                      ),
                      Text(
                        'Freshness guaranteed or full refund.',
                        style: AppText.caption(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard() {
    final items = widget.items;

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text('#ORD-${widget.orderId}', style: AppText.mono()),
              ),
              const Spacer(),
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.successContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'Arriving today, 4–6 PM',
                  style: AppText.caption(color: AppColors.onSuccessContainer, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),
          for (final item in items) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity} × ${item.productName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(inr(item.price * item.quantity), style: AppText.bodyBold()),
                ],
              ),
            ),
          ],
          if (items.isNotEmpty) ...[
            const Divider(color: AppColors.border),
            const SizedBox(height: 12),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total paid', style: AppText.titleLg()),
              Text(inr(widget.total), style: AppText.price(fontSize: 20)),
            ],
          ),
          const SizedBox(height: 16),
          // 3-dot timeline.
          Row(
            children: [
              Expanded(
                child: _timelineStep(
                  circle: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.successContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 14, color: AppColors.onSuccessContainer),
                  ),
                  label: 'Order placed',
                  labelStyle: AppText.caption(color: AppColors.onSuccessContainer),
                ),
              ),
              Expanded(
                child: _timelineStep(
                  circle: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, child) => Transform.scale(
                        scale: 1 + 0.25 * _pulse.value,
                        child: child,
                      ),
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  label: 'Being prepared',
                  labelStyle: AppText.caption(color: AppColors.primary),
                ),
              ),
              Expanded(
                child: _timelineStep(
                  circle: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  label: 'Out for delivery',
                  labelStyle: AppText.caption(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timelineStep({
    required Widget circle,
    required String label,
    required TextStyle labelStyle,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        circle,
        const SizedBox(height: 6),
        Text(label, textAlign: TextAlign.center, style: labelStyle),
      ],
    );
  }
}
