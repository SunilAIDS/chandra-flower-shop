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

/// Shop — app bar with filter/cart badges, search, size segmented control,
/// sort + view toggles, product grid (2-col) or list, pull-to-refresh.
class ShopScreen extends StatefulWidget {
  final String? size;
  final String? category;

  const ShopScreen({super.key, this.size, this.category});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with SingleTickerProviderStateMixin {
  String _selectedSize = 'all';
  String _selectedCategory = 'All';
  String _search = '';
  String _sort = 'popular'; // popular | low | high
  bool _gridMode = true;
  List<Product> _allProducts = [];
  bool _loading = true;
  String? _error;
  late final AnimationController _anim;

  static const List<List<String>> _sizeTabs = [
    ['all', 'All'],
    ['small', 'SMALL'],
    ['big', 'BIG'],
    ['bulk', 'BULK'],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.size != null && widget.size!.trim().isNotEmpty) {
      _selectedSize = widget.size!.trim().toLowerCase();
    }
    if (widget.category != null && widget.category!.trim().isNotEmpty) {
      _selectedCategory = widget.category!.trim();
    }
    _anim = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _loadProducts();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final user = context.read<UserProvider>().user;
    final token = await ApiService.getToken();
    if (!mounted) return;
    setState(() {
      _error = null;
      if (_allProducts.isEmpty) _loading = true;
    });
    try {
      final products = await ApiService.getProducts(
        size: _selectedSize == 'all' ? null : _selectedSize,
        category: _selectedCategory.toLowerCase() == 'all'
            ? null
            : _selectedCategory,
        location: user?.location,
        token: token,
        auth: true,
      );
      if (!mounted) return;
      setState(() {
        _allProducts = products;
        _loading = false;
        _error = null;
        _anim.forward(from: 0);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'error';
      });
    }
  }

  // ---------- Derived data ----------

  int get _filterCount =>
      (_selectedSize != 'all' ? 1 : 0) +
      (_selectedCategory.toLowerCase() != 'all' ? 1 : 0);

  List<Product> get _products {
    final q = _search.trim().toLowerCase();
    final list = _allProducts
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
    switch (_sort) {
      case 'low':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'high':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      default:
        break; // popular → API order
    }
    return list;
  }

  String get _sortLabel {
    switch (_sort) {
      case 'low':
        return 'Price: Low → High';
      case 'high':
        return 'Price: High → Low';
      default:
        return 'Popular';
    }
  }

  String _stockText(Product p) {
    if (p.stock <= 0) return 'Sold out';
    if (p.stock <= 5) return 'Only ${p.stock} left';
    return 'In stock';
  }

  Color _stockColor(Product p) {
    if (p.stock <= 0) return AppColors.onErrorContainer;
    if (p.stock <= 5) return AppColors.accentOrange;
    return AppColors.success;
  }

  // ---------- Actions ----------

  void _onSizeSelected(String size) {
    if (_selectedSize == size) return;
    setState(() => _selectedSize = size);
    _loadProducts();
  }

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

  void _clearFilters() {
    setState(() {
      _search = '';
      _selectedSize = 'all';
      _selectedCategory = 'All';
    });
    _loadProducts();
  }

  // ---------- Stagger (first 8 items) ----------

  Widget _staggered(int index, Widget child) {
    if (index >= 8) return child;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, c) {
        final raw = (_anim.value - index * 0.05).clamp(0.0, 1.0).toDouble();
        final eased = Curves.easeOutBack.transform(raw);
        return Transform.translate(
          offset: Offset(0, (1 - eased) * 18),
          child: Opacity(opacity: raw, child: c),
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
          RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () => _loadProducts(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _appBar(),
                  const SizedBox(height: 16),
                  _searchField(),
                  const SizedBox(height: 16),
                  _filterBlock(),
                  const SizedBox(height: 8),
                  _productArea(),
                ],
              ),
            ),
          ),
          // The shell hosts both Home and Shop tabs in one route; the shell's
          // Home tab owns the single 'whatsapp-fab' hero. Disabling this one
          // avoids a duplicate-hero-tag assertion during navigation.
          const Positioned(
            bottom: 92,
            right: 16,
            child: HeroMode(
              enabled: false,
              child: WhatsAppFab(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 1. App bar ----------

  Widget _appBar() {
    final user = context.watch<UserProvider>().user;
    final cartCount = context.watch<CartProvider>().itemCount;
    final canPop = Navigator.canPop(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 10,
        16,
        12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (canPop) ...[
            InkWell(
              onTap: () => Navigator.maybePop(context),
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
                child: const Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              'Shop',
              style: AppText.headlineLg(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          CityChip(city: user?.location ?? ''),
          const SizedBox(width: 8),
          _circleButton(
            icon: Icons.tune,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _filterCount == 0
                      ? 'No filters applied'
                      : '$_filterCount filter${_filterCount == 1 ? '' : 's'} applied',
                ),
                duration: const Duration(seconds: 1),
              ),
            ),
            badge: Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$_filterCount',
                  style: AppText.caption(
                    color: Colors.white,
                    fontSize: 11,
                    weight: FontWeight.w700,
                  ),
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
              child: Container(
                constraints: const BoxConstraints(minWidth: 16),
                height: 16,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$cartCount',
                  style: AppText.caption(
                    color: Colors.white,
                    fontSize: 10,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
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

  // ---------- 3. Filter block ----------

  Widget _filterBlock() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _segmentedSizes(),
          const SizedBox(height: 12),
          _resultSortRow(),
        ],
      ),
    );
  }

  Widget _segmentedSizes() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadow.cardSoft,
      ),
      child: Row(
        children: [
          for (final tab in _sizeTabs)
            Expanded(child: _sizeTab(tab[0], tab[1])),
        ],
      ),
    );
  }

  ({Color bg, Color fg}) _sizeColors(String value, bool active) {
    if (!active) return (bg: Colors.transparent, fg: AppColors.textSecondary);
    switch (value) {
      case 'small':
        return (bg: AppColors.primaryContainer, fg: AppColors.onPrimaryContainer);
      case 'big':
        return (bg: AppColors.secondaryContainer, fg: AppColors.onSecondaryContainer);
      case 'bulk':
        return (
          bg: AppColors.accentOrangeContainer,
          fg: AppColors.onAccentOrangeContainer
        );
      default:
        return (bg: AppColors.primary, fg: AppColors.onPrimary);
    }
  }

  Widget _sizeTab(String value, String label) {
    final active = _selectedSize == value;
    final colors = _sizeColors(value, active);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _onSizeSelected(value),
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: Curves.easeOut,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: AppText.label(color: colors.fg, fontSize: 13),
        ),
      ),
    );
  }

  Widget _resultSortRow() {
    final count = _products.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          _loading ? 'Loading…' : '$count fresh item${count == 1 ? '' : 's'}',
          style: AppText.caption(),
        ),
        Row(
          children: [
            _sortPill(),
            const SizedBox(width: 8),
            _viewToggle(),
          ],
        ),
      ],
    );
  }

  Widget _sortPill() {
    return PopupMenuButton<String>(
      onSelected: (value) => setState(() => _sort = value),
      tooltip: 'Sort',
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'popular',
          child: Text('Popular', style: AppText.label()),
        ),
        PopupMenuItem(
          value: 'low',
          child: Text('Price: Low → High', style: AppText.label()),
        ),
        PopupMenuItem(
          value: 'high',
          child: Text('Price: High → Low', style: AppText.label()),
        ),
      ],
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.unfold_more,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(_sortLabel, style: AppText.label(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _viewToggle() {
    return InkWell(
      onTap: () => setState(() => _gridMode = !_gridMode),
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(
          _gridMode ? Icons.view_list : Icons.grid_view,
          size: 18,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  // ---------- 4. Product area ----------

  Widget _productArea() {
    if (_loading) return _skeletonGrid();
    if (_error != null && _allProducts.isEmpty) return _errorState();
    final products = _products;
    if (products.isEmpty) return _emptyState();
    if (_gridMode) return _productGrid(products);
    return _productList(products);
  }

  Widget _productGrid(List<Product> products) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
        itemCount: products.length,
        itemBuilder: (context, index) {
          final p = products[index];
          return _staggered(
            index,
            ProductCard(
              product: p,
              index: index,
              heroTag: 'shop-${p.id}',
              onTap: () => _openDetail(p, 'shop-${p.id}'),
              onQuickAdd: () => _quickAdd(p),
            ),
          );
        },
      ),
    );
  }

  Widget _productList(List<Product> products) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < products.length; i++)
            _staggered(i, _listCard(products[i])),
        ],
      ),
    );
  }

  Widget _listCard(Product p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadow.cardSoft,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => _openDetail(p, 'shop-${p.id}'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 80,
                  height: 100,
                  child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                      ? Image.network(
                          p.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _listFallback(),
                        )
                      : _listFallback(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyBold(),
                      ),
                      const SizedBox(height: 4),
                      Text(inr(p.price), style: AppText.price(fontSize: 17)),
                      const SizedBox(height: 4),
                      Text(
                        _stockText(p),
                        style: AppText.caption(
                          color: _stockColor(p),
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 32,
                child: TextButton(
                  onPressed: p.stock <= 0
                      ? null
                      : () {
                          _quickAdd(p);
                        },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.surfaceSubtle,
                    disabledForegroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    p.stock <= 0 ? 'Sold out' : '+ Add',
                    style: AppText.label(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listFallback() {
    return Container(
      color: AppColors.primaryContainer,
      alignment: Alignment.center,
      child: const Text('💐', style: TextStyle(fontSize: 28)),
    );
  }

  Widget _skeletonGrid() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
              label: 'Clear filters',
              onPressed: _clearFilters,
            ),
          ),
          const SizedBox(height: 24),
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
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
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
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatefulWidget {
  const _SkeletonBox();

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
          decoration: const BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
          ),
        ),
      ),
    );
  }
}
