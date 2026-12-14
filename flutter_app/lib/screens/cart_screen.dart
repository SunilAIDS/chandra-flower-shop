import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/cart_provider.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'checkout_screen.dart';
import 'home_screen.dart';
import 'shop_screen.dart';

/// Cart — delivery note, item cards with steppers, bulk suggestion,
/// coupon (FRESH20), summary and sticky proceed bar.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  void _applyCoupon() {
    final code = _couponCtrl.text.trim().toUpperCase();
    final applied = context.read<CartProvider>().applyCoupon(code);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          applied ? 'Coupon FRESH20 applied — 20% off' : 'Invalid coupon',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? Padding(
                padding: const EdgeInsets.only(left: 16),
                child: _backButton(context),
              )
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Cart', style: AppText.headlineMd()),
            Text('${cart.itemCount} items', style: AppText.caption()),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.shopping_bag, size: 22, color: AppColors.primary),
          ),
        ],
      ),
      body: cart.items.isEmpty ? _emptyCart() : _cartBody(cart),
      bottomNavigationBar: cart.items.isEmpty ? null : _bottomBar(cart),
    );
  }

  Widget _backButton(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.pop(context),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.arrow_back, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }

  // ---------- Body ----------

  Widget _cartBody(CartProvider cart) {
    final user = context.watch<UserProvider>().user;
    final city = _cap(user?.location ?? 'salem');
    final subtotal = cart.total;
    final discount = cart.discount;
    final total = cart.payable;

    final children = <Widget>[
      // 1. Delivery note strip.
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.successContainer.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: AppColors.onSuccessContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Delivering to $city · Today, 4–6 PM',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(color: AppColors.onSuccessContainer),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Delivery slot picker coming soon')),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Text('Change', style: AppText.label(color: AppColors.primary)),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
    ];

    // 2. Cart item cards (+ bulk suggestion after the first when > 2 items).
    for (var i = 0; i < cart.items.length; i++) {
      children.add(_itemCard(cart, cart.items[i]));
      if (i == 0 && cart.items.length > 2) {
        children.add(const SizedBox(height: 16));
        children.add(_bulkSuggestion());
      }
      children.add(const SizedBox(height: 16));
    }

    // 3. Coupon card.
    children.add(_couponCard(cart));
    children.add(const SizedBox(height: 16));

    // 4. Summary card.
    children.add(
      AppCard(
        child: Column(
          children: [
            _summaryRow('Subtotal', inr(subtotal), AppText.bodyBold()),
            const SizedBox(height: 8),
            _summaryRow(
              'Delivery',
              'FREE',
              AppText.label(color: AppColors.onSuccessContainer),
            ),
            if (discount > 0) ...[
              const SizedBox(height: 8),
              _summaryRow(
                'Festival discount',
                '−${inr(discount)}',
                AppText.label(color: AppColors.onAccentOrangeContainer),
              ),
            ],
            const SizedBox(height: 8),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: AppText.titleLg()),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: total),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOut,
                  builder: (_, value, __) => Text(
                    inr(value),
                    style: AppText.headlineMd(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    children.add(const SizedBox(height: 8));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }

  Widget _summaryRow(String label, String value, TextStyle valueStyle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.body(color: AppColors.textSecondary)),
        Text(value, style: valueStyle),
      ],
    );
  }

  Widget _itemCard(CartProvider cart, CartItem item) {
    final product = item.product;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail.
          Hero(
            tag: 'cart-${product.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: _thumb(product.imageUrl),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                // Top: name + size pill + delete.
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyBold(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: SizeTypeColors.bg(product.sizeType),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        '${product.sizeType.toUpperCase()} · ${inr(product.price)}',
                        style: AppText.caption(
                          color: SizeTypeColors.fg(product.sizeType),
                          weight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => cart.remove(product),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(Icons.delete, size: 18, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Bottom: qty stepper + line total.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _qtyButton(
                            bg: AppColors.surface,
                            fg: AppColors.textPrimary,
                            icon: Icons.remove,
                            onTap: () => cart.decrement(product),
                          ),
                          const SizedBox(width: 8),
                          AnimatedSwitcher(
                            duration: AppMotion.stateChange,
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(scale: animation, child: child),
                            child: Text(
                              '${item.quantity}',
                              key: ValueKey(item.quantity),
                              style: AppText.label(fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _qtyButton(
                            bg: AppColors.primaryContainer,
                            fg: AppColors.onPrimaryContainer,
                            icon: Icons.add,
                            onTap: () => cart.add(product, 1),
                          ),
                        ],
                      ),
                    ),
                    Text(inr(item.total), style: AppText.price(fontSize: 20)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyButton({
    required Color bg,
    required Color fg,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(icon, size: 14, color: fg),
      ),
    );
  }

  Widget _thumb(String? url) {
    if (url == null || url.isEmpty) return _thumbFallback();
    return Image.network(
      url,
      width: 80,
      height: 100,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _thumbFallback(),
    );
  }

  Widget _thumbFallback() {
    return Container(
      width: 80,
      height: 100,
      color: AppColors.primaryContainer,
      alignment: Alignment.center,
      child: const Text('💐', style: TextStyle(fontSize: 34)),
    );
  }

  Widget _bulkSuggestion() {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.card),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ShopScreen(size: 'bulk')),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.accentOrangeContainer,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.accentOrange.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer, size: 20, color: AppColors.onAccentOrangeContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Buying for an event? Add 5 kg marigold and save 15%',
                style: AppText.label(color: AppColors.onAccentOrangeContainer),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 18, color: AppColors.onAccentOrangeContainer),
          ],
        ),
      ),
    );
  }

  Widget _couponCard(CartProvider cart) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponCtrl,
                  style: AppText.body(fontSize: 14),
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Apply coupon',
                    fillColor: AppColors.surfaceSubtle,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: _applyCoupon,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    'Apply',
                    style: AppText.label(fontSize: 13, color: AppColors.onPrimaryContainer),
                  ),
                ),
              ),
            ],
          ),
          if (cart.hasCoupon) ...[
            const SizedBox(height: 8),
            Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.successContainer,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 12, color: AppColors.onSuccessContainer),
                  const SizedBox(width: 6),
                  Text(
                    'FRESH20 applied — 20% off',
                    style: AppText.caption(color: AppColors.onSuccessContainer),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------- Bottom bar ----------

  Widget _bottomBar(CartProvider cart) {
    final total = cart.payable;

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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total', style: AppText.caption()),
                Text(inr(total), style: AppText.price(fontSize: 20)),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PrimaryButton(
                label: 'Proceed to Checkout',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Empty state ----------

  Widget _emptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_florist, size: 100, color: AppColors.primaryContainer),
            const SizedBox(height: 16),
            Text('Your cart is empty', style: AppText.headlineMd(color: AppColors.primary)),
            const SizedBox(height: 8),
            Text(
              'Pick a fresh bunch and it will show up right here.',
              textAlign: TextAlign.center,
              style: AppText.body(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Browse fresh flowers',
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen(initialIndex: 1)),
                (route) => false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
