import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../state/cart_provider.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'order_confirmed_screen.dart';

/// Checkout — 3-step progress, delivery address, slot picker,
/// order summary, payment method, bill details, sticky pay bar.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _slot = 0;
  int _payment = 0;
  bool _processing = false;

  Future<void> _pay(CartProvider cart) async {
    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty')),
      );
      return;
    }
    setState(() => _processing = true);
    try {
      final token = await ApiService.getToken();
      if (token == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please sign in to place your order')),
        );
        return;
      }
      // Snapshot items BEFORE clearing the cart.
      final snapshot = cart.items
          .map(
            (i) => OrderItem(
              productId: i.product.id,
              productName: i.product.name,
              price: i.product.price,
              quantity: i.quantity,
              imageUrl: i.product.imageUrl,
            ),
          )
          .toList();
      final order = await ApiService.createOrder(
        token,
        cart.items
            .map((i) => {'productId': i.product.id, 'quantity': i.quantity})
            .toList(),
        discount: cart.discount,
      );
      cart.clear();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmedScreen(
            orderId: order.id,
            total: order.totalAmount,
            items: snapshot,
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment failed: ${e.toString().replaceAll('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final discount = cart.discount;
    final subtotal = cart.total;
    final total = cart.payable;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.pop(context),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(Icons.arrow_back, size: 20, color: AppColors.textPrimary),
                    ),
                  ),
                ),
              )
            : null,
        title: Text('Checkout', style: AppText.headlineMd()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _progressCard(),
          const SizedBox(height: 16),
          _addressCard(),
          const SizedBox(height: 16),
          _slotCard(),
          const SizedBox(height: 16),
          _orderSummaryCard(cart),
          const SizedBox(height: 16),
          _paymentCard(),
          const SizedBox(height: 16),
          _billCard(subtotal, discount, total),
          const SizedBox(height: 8),
        ],
      ),
      bottomNavigationBar: _payBar(cart, total),
    );
  }

  // ---------- 1. Progress ----------

  Widget _progressCard() {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(child: _step(1, 'Delivery', _StepState.done)),
          Expanded(child: _step(2, 'Payment', _StepState.current)),
          Expanded(child: _step(3, 'Confirm', _StepState.upcoming)),
        ],
      ),
    );
  }

  Widget _step(int number, String label, _StepState state) {
    final Widget circle;
    switch (state) {
      case _StepState.done:
        circle = Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: AppColors.successContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 14, color: AppColors.onSuccessContainer),
        );
        break;
      case _StepState.current:
        circle = Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Text('$number', style: AppText.caption(color: Colors.white, weight: FontWeight.w700)),
        );
        break;
      case _StepState.upcoming:
        circle = Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.surfaceSubtle,
            shape: BoxShape.circle,
          ),
          child: Text('$number', style: AppText.caption(color: AppColors.textSecondary)),
        );
        break;
    }

    final labelStyle = state == _StepState.done
        ? AppText.label(color: AppColors.onSuccessContainer)
        : state == _StepState.current
            ? AppText.label(color: AppColors.primary)
            : AppText.caption(color: AppColors.textSecondary);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        circle,
        const SizedBox(height: 6),
        Text(label, style: labelStyle),
      ],
    );
  }

  // ---------- 2. Address ----------

  Widget _addressCard() {
    final user = context.watch<UserProvider>().user;
    final name = (user?.name == null || user!.name.isEmpty) ? 'Guest' : user.name;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Delivery address', style: AppText.titleLg()),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Address book coming soon')),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Text('Change', style: AppText.label(color: AppColors.primary)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('$name · +91 98427 41209', style: AppText.bodyBold()),
          const SizedBox(height: 4),
          Text(
            '42 Fairlands Main Road, Near Saradha College, Salem 636016',
            style: AppText.body(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Add a new address — coming soon')),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Text('+ Add address', style: AppText.label(color: AppColors.primary)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 3. Slot ----------

  Widget _slotCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delivery slot', style: AppText.titleLg()),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _slotOption(
                  index: 0,
                  title: 'Today, 4–6 PM',
                  child: Container(
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      'On time',
                      style: AppText.caption(color: AppColors.onSuccessContainer),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _slotOption(
                  index: 1,
                  title: 'Tomorrow, 8–10 AM',
                  child: Text('Morning pooja', style: AppText.caption()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _slotOption({required int index, required String title, required Widget child}) {
    final selected = _slot == index;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => setState(() => _slot = index),
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryContainer.withValues(alpha: 0.4)
              : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.bodyBold()),
            const SizedBox(height: 4),
            child,
          ],
        ),
      ),
    );
  }

  // ---------- 4. Order summary ----------

  Widget _orderSummaryCard(CartProvider cart) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order summary', style: AppText.titleLg()),
              Text(
                'View all ${cart.itemCount} items',
                style: AppText.label(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final item in cart.items) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity} × ${item.product.name} '
                      '(${item.product.sizeType.toUpperCase()})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(inr(item.total), style: AppText.bodyBold()),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------- 5. Payment ----------

  Widget _paymentCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment method', style: AppText.titleLg()),
          const SizedBox(height: 12),
          _payOption(
            index: 0,
            title: 'UPI / Google Pay',
            subtitle: 'Recommended · Instant',
            subtitleColor: AppColors.primary,
            trailing: Text('GPay', style: AppText.mono(color: AppColors.primary)),
          ),
          const SizedBox(height: 8),
          _payOption(
            index: 1,
            title: 'Credit / Debit Card',
            trailing: const Icon(Icons.credit_card, size: 20, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          _payOption(
            index: 2,
            title: 'Cash on Delivery',
            subtitle: '+₹0 extra fee',
            trailing: const Icon(Icons.payments, size: 20, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _payOption({
    required int index,
    required String title,
    String? subtitle,
    Color? subtitleColor,
    required Widget trailing,
  }) {
    final selected = _payment == index;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => setState(() => _payment = index),
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryContainer.withValues(alpha: 0.35)
              : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Radio-style indicator.
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  width: selected ? 2 : 1.5,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary : Colors.transparent,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.bodyBold()),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppText.caption(
                        color: selected && subtitleColor != null
                            ? subtitleColor
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }

  // ---------- 6. Bill details ----------

  Widget _billCard(double subtotal, double discount, double total) {
    return AppCard(
      child: Column(
        children: [
          _billRow('Subtotal', inr(subtotal), AppText.body(color: AppColors.textSecondary), AppText.bodyBold()),
          const SizedBox(height: 8),
          _billRow(
            'Delivery',
            'FREE',
            AppText.body(color: AppColors.textSecondary),
            AppText.label(color: AppColors.onSuccessContainer),
          ),
          if (discount > 0) ...[
            const SizedBox(height: 8),
            _billRow(
              'Festival discount',
              '−${inr(discount)}',
              AppText.body(color: AppColors.textSecondary),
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
              Text(inr(total), style: AppText.headlineMd(color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _billRow(String label, String value, TextStyle labelStyle, TextStyle valueStyle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        Text(value, style: valueStyle),
      ],
    );
  }

  // ---------- Sticky pay bar ----------

  Widget _payBar(CartProvider cart, double total) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.border)),
          boxShadow: AppShadow.upward,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: 'Pay ${inr(total)} securely',
              icon: Icons.lock,
              loading: _processing,
              onPressed: () => _pay(cart),
            ),
            const SizedBox(height: 4),
            Text('100% secure payment', style: AppText.caption()),
          ],
        ),
      ),
    );
  }
}

enum _StepState { done, current, upcoming }
