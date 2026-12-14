import 'package:flutter/material.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import 'ui_kit.dart';

/// Product card per design system:
/// white surface, 18px radius, blue-tinted shadow, 4:5 photo,
/// heart favourite top-right, size chip bottom-left, name/price/stock/+Add.
class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onQuickAdd;
  final String? heroTag;
  final int index;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onQuickAdd,
    this.heroTag,
    this.index = 0,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _hover = false;
  bool _favourite = false;
  bool _added = false;

  String get _stockText {
    if (widget.product.stock <= 0) return 'Sold out';
    if (widget.product.stock <= 5) return 'Only ${widget.product.stock} left';
    return 'In stock';
  }

  Color get _stockColor {
    if (widget.product.stock <= 0) return AppColors.onErrorContainer;
    if (widget.product.stock <= 5) return AppColors.accentOrange;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final tag = widget.heroTag ?? 'flower-${product.id}';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: AppMotion.surfaceEnter.inMilliseconds + (widget.index % 6) * 60),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.translate(
        offset: Offset(0, (1 - value) * 22),
        child: Opacity(opacity: value.clamp(0.0, 1.0).toDouble(), child: child),
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedSlide(
          duration: AppMotion.stateChange,
          curve: Curves.easeOut,
          offset: _hover ? const Offset(0, -0.02) : Offset.zero,
          child: AnimatedContainer(
            duration: AppMotion.stateChange,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.border),
              boxShadow: _hover
                  ? const [
                      BoxShadow(color: Color(0x292457D6), blurRadius: 36, offset: Offset(0, 12)),
                      BoxShadow(color: Color(0x142457D6), blurRadius: 12, offset: Offset(0, 6)),
                    ]
                  : AppShadow.card,
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ---- Photo 4:5 with overlays ----
                    AspectRatio(
                      aspectRatio: 4 / 5,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: tag,
                            child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                                ? Image.network(
                                    product.imageUrl!,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (_, child, progress) {
                                      if (progress == null) return child;
                                      return Container(
                                        color: AppColors.surfaceSubtle,
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (_, __, ___) => _fallback(),
                                  )
                                : _fallback(),
                          ),
                          // Heart favourite (top-right)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => setState(() => _favourite = !_favourite),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 6),
                                  ],
                                ),
                                child: Icon(
                                  _favourite ? Icons.favorite : Icons.favorite_border,
                                  size: 18,
                                  color: _favourite ? AppColors.error : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          // Size chip (bottom-left)
                          Positioned(
                            left: 8,
                            bottom: 8,
                            child: Container(
                              height: 24,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: SizeTypeColors.bg(product.sizeType).withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                product.sizeType.toUpperCase(),
                                style: AppText.caption(
                                  color: SizeTypeColors.fg(product.sizeType),
                                  fontSize: 11,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // ---- Body ----
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyBold(fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            inr(product.price),
                            style: AppText.price(fontSize: 20),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _stockText,
                            style: AppText.caption(
                              color: _stockColor,
                              fontSize: 12,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // + Add button
                          SizedBox(
                            height: 36,
                            child: TextButton(
                              onPressed: widget.product.stock <= 0
                                  ? null
                                  : () {
                                      widget.onQuickAdd?.call();
                                      setState(() => _added = true);
                                      Future.delayed(const Duration(seconds: 1), () {
                                        if (mounted) setState(() => _added = false);
                                      });
                                    },
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    _added ? AppColors.successContainer : AppColors.primary,
                                foregroundColor:
                                    _added ? AppColors.onSuccessContainer : Colors.white,
                                disabledBackgroundColor: AppColors.surfaceSubtle,
                                disabledForegroundColor: AppColors.textSecondary,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                widget.product.stock <= 0
                                    ? 'Sold out'
                                    : _added
                                        ? 'Added ✓'
                                        : '+ Add',
                                style: AppText.label(fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryContainer, Color(0xFFC5CCFF)],
        ),
      ),
      child: const Center(child: Text('💐', style: TextStyle(fontSize: 48))),
    );
  }
}
