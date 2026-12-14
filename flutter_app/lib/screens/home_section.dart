import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../state/cart_provider.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/ui_kit.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';
import 'shop_screen.dart';

/// Home section — greeting app bar, search, festival banner, category pills,
/// size tiles, trending row, fresh picks grid, trust strip.
class HomeSection extends StatefulWidget {
  const HomeSection({super.key});

  @override
  State<HomeSection> createState() => _HomeSectionState();
}

class _HomeSectionState extends State<HomeSection> {
  static const List<String> _fallbackCategories = [
    'All',
    'Jasmine',
    'Rose',
    'Marigold',
    'Chrysanthemum',
    'Tuberose',
    'Kanakambaram',
    'Traditional',
    'Bouquet',
    'Seasonal',
    'Pooja',
  ];

  List<String> _categories = List<String>.of(_fallbackCategories);
  String _selectedCategory = 'All';
  List<Product> _products = [];
  bool _loading = true;
  String? _error;
  String _search = '';
  bool _bannerHover = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadCategories();
  }

  Future<void> _loadProducts() async {
    final user = context.read<UserProvider>().user;
    final token = await ApiService.getToken();
    try {
      final products = await ApiService.getProducts(
        location: user?.location,
        token: token,
        auth: true,
      );
      if (!mounted) return;
      setState(() {
        _products = products;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'error';
      });
    }
  }

  Future<void> _loadCategories() async {
    try {
      final user = context.read<UserProvider>().user;
      final token = await ApiService.getToken();
      final cats = await ApiService.getCategories(
        location: user?.location,
        token: token,
      );
      final names = <String>[];
      for (final c in cats) {
        final name = (c['category'] ?? c['name'] ?? c['title'] ?? '').toString();
        if (name.isNotEmpty && !names.contains(name)) names.add(name);
      }
      if (!mounted || names.isEmpty) return;
      setState(() => _categories = <String>['All', ...names]);
    } catch (_) {
      // Keep the static fallback list.
    }
  }

  // ---------- Derived data ----------

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _cityLabel {
    final loc = context.read<UserProvider>().user?.location ?? 'Salem';
    if (loc.trim().isEmpty) return 'Salem';
    final clean = loc.trim();
    return clean[0].toUpperCase() + clean.substring(1);
  }

  List<Product> get _searchFiltered {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return _products;
    return _products
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
  }

  List<Product> get _freshPicks {
    final sel = _selectedCategory.toLowerCase();
    return _searchFiltered
        .where((p) => sel == 'all' || p.category.toLowerCase() == sel)
        .take(8)
        .toList();
  }

  /// Low-stock urgency first, then small-size staples, max 6.
  List<Product> get _trending {
    final pool = _searchFiltered;
    final urgent = pool.where((p) => p.stock > 0 && p.stock <= 5).toList();
    final small = pool.where((p) => p.sizeType.toLowerCase() == 'small').toList();
    final merged = <Product>[];
    for (final p in [...urgent, ...small, ...pool]) {
      if (merged.length >= 6) break;
      if (!merged.any((e) => e.id == p.id)) merged.add(p);
    }
    return merged;
  }

  // ---------- Entrance stagger ----------

  Widget _stagger(int index, Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(
        milliseconds: AppMotion.surfaceEnter.inMilliseconds + index * 70,
      ),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        final t = value.clamp(0.0, 1.0).toDouble();
        return Transform.translate(
          offset: Offset(0, (1 - t) * 18),
          child: Opacity(opacity: t, child: child),
        );
      },
      child: child,
    );
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _appBar(),
                const SizedBox(height: 24),
                _searchField(),
                const SizedBox(height: 24),
                _stagger(0, _festivalBanner()),
                const SizedBox(height: 24),
                _categoryPills(),
                const SizedBox(height: 24),
                _sizeSection(),
                const SizedBox(height: 24),
                _trendingSection(),
                const SizedBox(height: 24),
                _freshPicksSection(),
                const SizedBox(height: 24),
                _stagger(3, _trustStrip()),
              ],
            ),
          ),
          const Positioned(bottom: 92, right: 16, child: WhatsAppFab()),
        ],
      ),
    );
  }

  // ---------- 1. App bar ----------

  Widget _appBar() {
    final user = context.watch<UserProvider>().user;
    final cartCount = context.watch<CartProvider>().itemCount;
    final name = user?.name.trim() ?? '';
    final greeting = name.isEmpty
        ? '$_greeting, friend'
        : '$_greeting, $name';

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 10,
        16,
        12,
      ),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.95),
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('What blooms today?', style: AppText.caption()),
                const SizedBox(height: 2),
                Text(
                  greeting,
                  style: AppText.headlineMd(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CityChip(city: user?.location ?? ''),
          const SizedBox(width: 8),
          _circleButton(
            icon: Icons.notifications,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No new notifications'),
                duration: Duration(seconds: 1),
              ),
            ),
            badge: Positioned(
              top: 7,
              right: 7,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.accentOrange,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.white, spreadRadius: 2),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _circleButton(
            icon: Icons.shopping_bag_outlined,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
            badge: Positioned(
              top: 2,
              right: 2,
              child: _countBadge(cartCount),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    Widget? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadow.cardSoft,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(child: Icon(icon, size: 20, color: AppColors.textPrimary)),
            if (badge != null) badge,
          ],
        ),
      ),
    );
  }

  Widget _countBadge(int count) {
    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      height: 16,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$count',
        style: AppText.caption(
          color: Colors.white,
          fontSize: 10,
          weight: FontWeight.w700,
        ),
      ),
    );
  }

  // ---------- 2. Search ----------

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppSearchField(
        hint: 'Search roses, garlands, bouquets…',
        onChanged: (value) => setState(() => _search = value),
      ),
    );
  }

  // ---------- 3. Festival offer banner ----------

  Widget _festivalBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: MouseRegion(
        onEnter: (_) => setState(() => _bannerHover = true),
        onExit: (_) => setState(() => _bannerHover = false),
        child: AnimatedScale(
          scale: _bannerHover ? 1.02 : 1.0,
          duration: AppMotion.stateChange,
          curve: Curves.easeOut,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ShopScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.festivalGradient,
                borderRadius: BorderRadius.circular(AppRadius.card),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x24743500),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FESTIVAL FRESH',
                          style: AppText.caption(
                            color: AppColors.onAccentOrangeContainer,
                            weight: FontWeight.w700,
                          ).copyWith(letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '20% off wedding garlands',
                          style: AppText.headlineMd(
                            color: AppColors.onAccentOrangeContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x24743500),
                                blurRadius: 14,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Shop now',
                                style: AppText.label(
                                  color: AppColors.onAccentOrangeContainer,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward,
                                size: 15,
                                color: AppColors.onAccentOrangeContainer,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Transform.rotate(
                    angle: -4 * math.pi / 180,
                    child: Container(
                      width: 96,
                      height: 96,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppRadius.card - 2),
                        child: Image.network(
                          'https://images.pexels.com/photos/14304140/pexels-photo-14304140.jpeg?auto=compress&cs=tinysrgb&w=400',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.accentOrangeContainer,
                            alignment: Alignment.center,
                            child: const Text('💐',
                                style: TextStyle(fontSize: 32)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- 4. Category pill row ----------

  Widget _categoryPills() {
    return SizedBox(
      height: 36,
      child: ScrollConfiguration(
        behavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final cat = _categories[index];
            final active =
                _selectedCategory.toLowerCase() == cat.toLowerCase();
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: AppMotion.stateChange,
                curve: Curves.easeOut,
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  cat,
                  style: AppText.label(
                    color: active
                        ? AppColors.onPrimary
                        : AppColors.textPrimary,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------- 5. Size for every occasion ----------

  List<_SizeTileSpec> get _sizeTiles => [
        _SizeTileSpec(
          icon: Icons.spa,
          label: 'SMALL',
          caption: 'Daily pooja',
          size: 'small',
          bg: AppColors.primaryContainer.withValues(alpha: 0.65),
          border: AppColors.primary.withValues(alpha: 0.15),
          fg: AppColors.onPrimaryContainer,
          iconColor: AppColors.primary,
        ),
        _SizeTileSpec(
          icon: Icons.celebration,
          label: 'BIG',
          caption: 'Weddings',
          size: 'big',
          bg: AppColors.secondaryContainer.withValues(alpha: 0.75),
          border: AppColors.secondary.withValues(alpha: 0.15),
          fg: AppColors.onSecondaryContainer,
          iconColor: AppColors.secondary,
        ),
        _SizeTileSpec(
          icon: Icons.inventory_2,
          label: 'BULK',
          caption: 'Wholesale',
          size: 'bulk',
          bg: AppColors.accentOrangeContainer.withValues(alpha: 0.85),
          border: AppColors.accentOrange.withValues(alpha: 0.2),
          fg: AppColors.onAccentOrangeContainer,
          iconColor: AppColors.onAccentOrangeContainer,
        ),
      ];

  Widget _sizeSection() {
    final tiles = _sizeTiles;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Size for every occasion', style: AppText.titleLg()),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _sizeTile(tiles[i], i)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _sizeTile(_SizeTileSpec spec, int index) {
    return _stagger(
      index,
      SizedBox(
        height: 118,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShopScreen(size: spec.size),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: spec.bg,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(color: spec.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(spec.icon, size: 18, color: spec.iconColor),
                      const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spec.label, style: AppText.label(color: spec.fg)),
                      const SizedBox(height: 4),
                      Text(spec.caption, style: AppText.caption()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- 6. Trending today ----------

  Widget _trendingSection() {
    if (!_loading && _error != null && _products.isEmpty) {
      return const SizedBox.shrink();
    }
    final items = _trending;
    if (!_loading && items.isEmpty) return const SizedBox.shrink();

    return _stagger(
      1,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              title: 'Trending today',
              trailing: 'See all',
              onTrailing: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopScreen()),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 350,
            child: _loading
                ? ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: 3,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, __) =>
                        const _SkeletonBox(width: 164, height: 344),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final p = items[index];
                      return SizedBox(
                        width: 164,
                        child: ProductCard(
                          product: p,
                          index: index,
                          heroTag: 'home-trending-${p.id}',
                          onTap: () => _openDetail(p, 'home-trending-${p.id}'),
                          onQuickAdd: () => _quickAdd(p),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ---------- 7. Fresh picks ----------

  Widget _freshPicksSection() {
    return _stagger(
      2,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    'Fresh picks for $_cityLabel',
                    style: AppText.titleLg(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text('Picked 5 AM', style: AppText.caption()),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            _picksSkeleton()
          else if (_error != null && _products.isEmpty)
            _errorState()
          else if (_freshPicks.isEmpty)
            _emptyState()
          else
            _picksGrid(),
        ],
      ),
    );
  }

  Widget _picksGrid() {
    final picks = _freshPicks;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.46,
        ),
        itemCount: picks.length,
        itemBuilder: (context, index) {
          final p = picks[index];
          return ProductCard(
            product: p,
            index: index,
            heroTag: 'home-pick-${p.id}',
            onTap: () => _openDetail(p, 'home-pick-${p.id}'),
            onQuickAdd: () => _quickAdd(p),
          );
        },
      ),
    );
  }

  Widget _picksSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.46,
        children: List<Widget>.generate(6, (_) => const _SkeletonBox()),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          const Icon(
            Icons.local_florist,
            size: 48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          Text(
            'No flowers match yet',
            style: AppText.titleLg(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Try another search or category',
            style: AppText.caption(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: PrimaryButton(
              label: 'Browse shop',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopScreen()),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _errorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          const Icon(
            Icons.error_outline,
            size: 48,
            color: AppColors.error,
          ),
          const SizedBox(height: 10),
          Text(
            "Couldn't load flowers",
            style: AppText.titleLg(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Check your connection and try again',
            style: AppText.caption(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: PrimaryButton(label: 'Retry', onPressed: _loadProducts),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ---------- 8. Trust strip ----------

  Widget _trustStrip() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _trustItem(
                Icons.local_shipping,
                'Same-day delivery',
                AppColors.primary,
              ),
            ),
            Expanded(
              child: _trustItem(
                Icons.eco,
                'Farm fresh',
                AppColors.onSuccessContainer,
              ),
            ),
            Expanded(
              child: _trustItem(
                Icons.verified,
                '100% quality',
                AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trustItem(IconData icon, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.caption(
            color: AppColors.textPrimary,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ---------- Shared actions ----------

  void _openDetail(Product p, String heroTag) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: p, heroTag: heroTag),
      ),
    );
  }

  void _quickAdd(Product p) {
    context.read<CartProvider>().add(p, 1);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.name} added to cart'),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

// ---------- Helpers ----------

class _SizeTileSpec {
  final IconData icon;
  final String label;
  final String caption;
  final String size;
  final Color bg;
  final Color border;
  final Color fg;
  final Color iconColor;

  const _SizeTileSpec({
    required this.icon,
    required this.label,
    required this.caption,
    required this.size,
    required this.bg,
    required this.border,
    required this.fg,
    required this.iconColor,
  });
}

class _SkeletonBox extends StatefulWidget {
  final double width;
  final double height;

  const _SkeletonBox({
    this.width = double.infinity,
    this.height = double.infinity,
  });

  @override
  State<_SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<_SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => Opacity(
        opacity: 0.55 + _pulse.value * 0.45,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: const BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
          ),
        ),
      ),
    );
  }
}
