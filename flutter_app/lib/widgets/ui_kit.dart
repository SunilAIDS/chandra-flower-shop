import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Organic petal/blob silhouettes for background depth (≤6% opacity).
class PetalBackground extends StatelessWidget {
  final Widget child;

  const PetalBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(
          top: -48,
          right: -64,
          child: _Petal(color: AppColors.primary, size: 224, opacity: 0.05),
        ),
        const Positioned(
          bottom: 96,
          left: -48,
          child: _Petal(color: AppColors.secondary, size: 192, opacity: 0.05),
        ),
        child,
      ],
    );
  }
}

class _Petal extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _Petal({required this.color, required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(
        size: Size(size, size),
        painter: _PetalPainter(color),
      ),
    );
  }
}

class _PetalPainter extends CustomPainter {
  final Color color;

  _PetalPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, 0)
      ..cubicTo(w * 0.8, h * 0.1, w, h * 0.35, w * 0.9, h * 0.6)
      ..cubicTo(w * 0.8, h * 0.85, w * 0.55, h, w * 0.35, h * 0.92)
      ..cubicTo(w * 0.1, h * 0.8, 0, h * 0.5, w * 0.12, h * 0.28)
      ..cubicTo(w * 0.22, h * 0.08, w * 0.35, h * 0.02, w * 0.5, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PetalPainter oldDelegate) => oldDelegate.color != color;
}

/// Floating rounded bottom navigation — 12px above bottom edge.
class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FloatingNavItem> items;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.nav),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadow.floatingNav,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavTab(
                    item: items[i],
                    active: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class FloatingNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const FloatingNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _NavTab extends StatelessWidget {
  final FloatingNavItem item;
  final bool active;
  final VoidCallback onTap;

  const _NavTab({required this.item, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            active ? item.activeIcon : item.icon,
            color: color,
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            style: AppText.caption(
              color: color,
              fontSize: 12,
              weight: active ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// WhatsApp floating action button (Home / Shop / Product screens).
class WhatsAppFab extends StatelessWidget {
  final VoidCallback? onPressed;

  const WhatsAppFab({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'whatsapp-fab',
      onPressed: onPressed ??
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('WhatsApp support: +91 98765 43210')),
            );
          },
      backgroundColor: AppColors.whatsapp,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: const CircleBorder(),
      child: const Icon(Icons.chat, size: 24),
    );
  }
}

/// Pill size-type chip (SMALL / BIG / BULK).
class SizeChip extends StatelessWidget {
  final String sizeType;
  final bool selected;
  final VoidCallback? onTap;
  final String? label;

  const SizeChip({
    super.key,
    required this.sizeType,
    this.selected = false,
    this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? SizeTypeColors.bg(sizeType) : AppColors.surface;
    final fg = selected ? SizeTypeColors.fg(sizeType) : AppColors.textPrimary;
    final border = selected
        ? AppColors.primary.withValues(alpha: 0.3)
        : AppColors.border;

    final chip = Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: border),
      ),
      alignment: Alignment.center,
      child: Text(
        label ?? sizeType.toUpperCase(),
        style: AppText.label(color: fg, fontSize: 12),
      ),
    );

    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}

/// Order status badge pill.
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: StatusColors.bg(status),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      alignment: Alignment.center,
      child: Text(
        status.toUpperCase(),
        style: AppText.caption(
          color: StatusColors.fg(status),
          fontSize: 12,
          weight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Primary CTA — 48px, radius 14, blue fill, press scale 0.98.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return AnimatedScale(
      scale: enabled ? 1 : 0.98,
      duration: AppMotion.pressScale,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          child: loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Text(label, style: AppText.label(fontSize: 15)),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Secondary CTA — white fill, 1.5px blue border.
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? borderColor;
  final Color? textColor;
  final double height;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.borderColor,
    this.textColor,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor ?? AppColors.primary,
          side: BorderSide(
            color: borderColor ?? AppColors.primary,
            width: 1.5,
          ),
          backgroundColor: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 8),
            ],
            Text(label, style: AppText.label(fontSize: 15, color: textColor)),
          ],
        ),
      ),
    );
  }
}

/// Standard search field — 48px, subtle fill, blue focus ring.
class AppSearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  const AppSearchField({
    super.key,
    required this.hint,
    this.onChanged,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppText.body(),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
        fillColor: AppColors.surfaceSubtle,
      ),
    );
  }
}

/// City selector chip — location pin + city name.
class CityChip extends StatelessWidget {
  final String city;
  final VoidCallback? onTap;

  const CityChip({super.key, required this.city, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        height: 36,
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
            const Icon(Icons.location_on, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              city.isEmpty ? 'Salem' : city[0].toUpperCase() + city.substring(1),
              style: AppText.label(fontSize: 13),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.expand_more, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Elevated white card with blue-tinted shadow (radius 18).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadow.card,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: card,
    );
  }
}

/// Section header — title + optional trailing action.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppText.titleLg()),
        if (trailing != null)
          InkWell(
            onTap: onTrailing,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(trailing!, style: AppText.label(color: AppColors.primary)),
            ),
          ),
      ],
    );
  }
}

/// Money formatting — Indian grouping (₹18,420).
String inr(double amount) {
  final rounded = amount.roundToDouble();
  final isWhole = rounded == amount;
  final number = isWhole ? rounded.toInt() : amount;
  final parts = number.toString().split('.');
  var intPart = parts[0];
  var result = '';
  while (intPart.length > 3) {
    result = ',${intPart.substring(intPart.length - 3)}$result';
    intPart = intPart.substring(0, intPart.length - 3);
  }
  result = intPart + result;
  if (parts.length > 1) return '₹$result.${parts[1]}';
  return '₹$result';
}
