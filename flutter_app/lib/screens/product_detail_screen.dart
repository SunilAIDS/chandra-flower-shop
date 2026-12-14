import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../state/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'cart_screen.dart';
import 'shop_screen.dart';

/// Product detail — photo hero, content sheet (size chips, price,
/// freshness, stepper, accordions, reviews) and sticky add-to-cart bar.
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String? heroTag;

  const ProductDetailScreen({super.key, required this.product, this.heroTag});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  int _quantity = 1;
  bool _favourite = false;
  bool _showCheck = false;
  bool _openDelivery = false;
  bool _openCare = false;
  late final AnimationController _added;

  @override
  void initState() {
    super.initState();
    _added = AnimationController(duration: const Duration(milliseconds: 350), vsync: this);
  }

  @override
  void dispose() {
    _added.dispose();
    super.dispose();
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  void _addToCart() {
    context.read<CartProvider>().add(widget.product, _quantity);
    setState(() => _showCheck = true);
    _added.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showCheck = false);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$_quantity × ${widget.product.name} added to cart'),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: AppColors.accentOrange,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(product),
                Container(
                  margin: const EdgeInsets.only(top: -16),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.sheet),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                  child: _buildSheet(product),
                ),
              ],
            ),
          ),
          // Transparent app bar row — absolute top.
          Positioned(
            top: MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      _circleButton(
                        icon: Icons.share,
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Share link copied for ${product.name}')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _circleButton(
                        icon: _favourite ? Icons.favorite : Icons.favorite_border,
                        fg: _favourite ? AppColors.error : AppColors.textPrimary,
                        onTap: () => setState(() => _favourite = !_favourite),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(product),
    );
  }

  // ---------- A. Photo hero ----------

  Widget _buildHero(Product product) {
    return SizedBox(
      height: 340,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: widget.heroTag ?? 'flower-${product.id}',
            child: _heroImage(product),
          ),
          // Top scrim.
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 96,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x7300164D), Color(0x0000164D)],
                  ),
                ),
              ),
            ),
          ),
          // 20% OFF badge.
          Positioned(
            bottom: 32,
            left: 16,
            child: Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accentOrange,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text('20% OFF', style: AppText.label(fontSize: 13, color: AppColors.onAccentOrange)),
            ),
          ),
          // Carousel dots (static — single image).
          Positioned(
            bottom: 32,
            right: 16,
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white60,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white60,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroImage(Product product) {
    if (product.imageUrl == null || product.imageUrl!.isEmpty) return _heroFallback();
    return Image.network(
      product.imageUrl!,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _heroFallback(),
    );
  }

  Widget _heroFallback() {
    return Container(
      color: AppColors.primaryContainer,
      alignment: Alignment.center,
      child: const Text('💐', style: TextStyle(fontSize: 72)),
    );
  }

  Widget _circleButton({required IconData icon, VoidCallback? onTap, Color? fg}) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: fg ?? AppColors.textPrimary),
        ),
      ),
    );
  }

  // ---------- B. Content sheet ----------

  Widget _buildSheet(Product product) {
    final sizeType = product.sizeType.toLowerCase();
    final lowStock = product.stock > 0 && product.stock <= 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Size chips.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final size in const ['small', 'big', 'bulk'])
                  SizeChip(
                    sizeType: size,
                    selected: size == sizeType,
                    onTap: size == sizeType
                        ? null
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ShopScreen(size: size)),
                            ),
                  ),
              ],
            ),
            if (sizeType == 'bulk') ...[
              const SizedBox(height: 8),
              Text(
                'Wholesale tier — min 5 kg per order',
                style: AppText.caption(color: AppColors.onAccentOrangeContainer),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),

        // 2. Title + subtitle.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name, style: AppText.headlineLg()),
            const SizedBox(height: 4),
            Text(
              'Hand-tied same morning · ${_cap(product.location)}',
              style: AppText.body(color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 3. Price row.
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(inr(product.price), style: AppText.price(fontSize: 28)),
            if (lowStock) ...[
              const SizedBox(width: 12),
              Text(
                inr(product.price * 1.25),
                style: AppText.body(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ).copyWith(decoration: TextDecoration.lineThrough),
              ),
              const SizedBox(width: 8),
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accentOrangeContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'Save ${inr(product.price * 0.25)}',
                  style: AppText.label(fontSize: 12, color: AppColors.onAccentOrangeContainer),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),

        // 4. Freshness strip.
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.successContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              for (final label in const ['Farm fresh', 'Same-day delivery', '100% quality'])
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, size: 16, color: AppColors.onSuccessContainer),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption(color: AppColors.onSuccessContainer),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 5. Stock line.
        Text(
          product.stock == 0
              ? 'Sold out · Back 6 AM'
              : lowStock
                  ? 'Only ${product.stock} left — order before 6 PM for today\'s delivery'
                  : 'In stock · Fresh today',
          style: AppText.label(
            color: product.stock == 0
                ? AppColors.onErrorContainer
                : lowStock
                    ? AppColors.onAccentOrangeContainer
                    : AppColors.onSuccessContainer,
          ),
        ),
        const SizedBox(height: 16),

        // 6. Quantity stepper + delivery slot.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadow.cardSoft,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _stepButton(
                    bg: AppColors.surfaceSubtle,
                    fg: AppColors.textSecondary,
                    icon: Icons.remove,
                    onTap: () {
                      if (_quantity > 1) setState(() => _quantity -= 1);
                    },
                  ),
                  const SizedBox(width: 12),
                  AnimatedSwitcher(
                    duration: AppMotion.stateChange,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Text(
                      '$_quantity',
                      key: ValueKey(_quantity),
                      style: AppText.bodyBold(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _stepButton(
                    bg: AppColors.primaryContainer,
                    fg: AppColors.onPrimaryContainer,
                    icon: Icons.add,
                    onTap: () {
                      final max = product.stock > 0 ? product.stock : 99;
                      if (_quantity < max) setState(() => _quantity += 1);
                    },
                  ),
                ],
              ),
            ),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadow.cardSoft,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text('Today, 4–6 PM', style: AppText.label(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 7. Description.
        Text(product.description, style: AppText.body(color: AppColors.textSecondary)),
        const SizedBox(height: 16),

        // 8. Accordion card.
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _accordionRow(
                title: 'Delivery & Returns',
                open: _openDelivery,
                body: 'Delivered in breathable moisture-locked boxes across Salem. '
                    'Full freshness refund if petals arrive wilted.',
                onTap: () => setState(() => _openDelivery = !_openDelivery),
              ),
              const Divider(height: 1, color: AppColors.border),
              _accordionRow(
                title: 'Care instructions',
                open: _openCare,
                body: 'Mist lightly with cool water and store in a shaded spot or '
                    'refrigerator crisper until use.',
                onTap: () => setState(() => _openCare = !_openCare),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 9. Reviews card.
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, size: 20, color: AppColors.accentOrange),
                  const SizedBox(width: 8),
                  Text('4.9', style: AppText.titleLg()),
                  const SizedBox(width: 6),
                  Text('· 128 ratings', style: AppText.caption()),
                  const Spacer(),
                  Text('See all', style: AppText.label(color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kavitha R. · Fairlands, Salem', style: AppText.bodyBold()),
                    const SizedBox(height: 4),
                    Text(
                      'Super fresh roses and stayed fragrant all evening for our Griha Pravesam.',
                      style: AppText.body(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Karthik M. · Hasthampatti', style: AppText.bodyBold()),
                    const SizedBox(height: 4),
                    Text(
                      'Neat cotton-thread binding and arrived right on time at 4:15 PM.',
                      style: AppText.body(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepButton({
    required Color bg,
    required Color fg,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(icon, size: 18, color: fg),
      ),
    );
  }

  Widget _accordionRow({
    required String title,
    required bool open,
    required String body,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: AppText.bodyBold()),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: AppMotion.stateChange,
                  child: const Icon(Icons.expand_more, size: 20, color: AppColors.textSecondary),
                ),
              ],
            ),
            AnimatedSize(
              duration: AppMotion.stateChange,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(body, style: AppText.body(color: AppColors.textSecondary)),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- C. Sticky bottom bar ----------

  Widget _buildBottomBar(Product product) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.border)),
          boxShadow: AppShadow.upward,
        ),
        child: Row(
          children: [
            // WhatsApp.
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: const BorderSide(color: AppColors.whatsapp, width: 1.5),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('WhatsApp support: +91 98765 43210')),
                ),
                child: SizedBox(
                  width: 140,
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat, size: 18, color: AppColors.whatsapp),
                      const SizedBox(width: 8),
                      Text(
                        'WhatsApp',
                        style: AppText.label(fontSize: 15, color: AppColors.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Add to cart (scale pulse + check state).
            Expanded(
              child: AnimatedBuilder(
                animation: _added,
                builder: (_, child) => Transform.scale(
                  scale: 1 +
                      0.06 *
                          (_added.value < 0.5
                              ? _added.value * 2
                              : (1 - _added.value) * 2),
                  child: child,
                ),
                child: PrimaryButton(
                  label: _showCheck
                      ? 'Added to cart'
                      : 'Add to Cart · ${inr(product.price * _quantity)}',
                  icon: _showCheck ? Icons.check : null,
                  onPressed: _addToCart,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
