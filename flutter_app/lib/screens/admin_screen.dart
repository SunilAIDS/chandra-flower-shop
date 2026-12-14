import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/admin_stats.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';

/// Admin Dashboard — 4 internal tabs (Dashboard / Orders / Products / Settings)
/// with its own floating bottom navigation (pushed as a full-screen route).
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const _categories = [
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
    'other',
  ];

  static const _navItems = [
    FloatingNavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'Dashboard',
    ),
    FloatingNavItem(
      icon: Icons.receipt_long,
      activeIcon: Icons.receipt_long,
      label: 'Orders',
    ),
    FloatingNavItem(
      icon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2,
      label: 'Products',
    ),
    FloatingNavItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      label: 'Settings',
    ),
  ];

  AdminStats? _stats;
  List<Order> _orders = [];
  List<Product> _products = [];
  bool _loading = true;

  int _tab = 0;
  String _search = '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  String _sizeType = 'small';
  String _location = 'salem';
  String _category = 'other';
  bool _saving = false;

  bool _notifOrders = true;
  bool _notifPromos = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final user = context.read<UserProvider>().user;
    final token = await ApiService.getToken();
    if (user == null || token == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final stats = await ApiService.getAdminStats(token);
      final orders = await ApiService.getAllOrders(token);
      final products = await ApiService.getAllProducts(token);
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _orders = orders;
        _products = products;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addProduct() async {
    final token = await ApiService.getToken();
    if (token == null) return;
    setState(() => _saving = true);
    try {
      await ApiService.createProduct(token, {
        'name': _nameController.text.trim(),
        'description': '${_nameController.text.trim()} fresh flower arrangement',
        'price': double.tryParse(_priceController.text) ?? 0,
        'stock': int.tryParse(_stockController.text) ?? 0,
        'sizeType': _sizeType,
        'location': _location,
        'category': _category,
        'imageUrl': _imageUrlController.text.trim(),
      });
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameController.clear();
        _priceController.clear();
        _stockController.clear();
        _imageUrlController.clear();
      });
      await _loadData();
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteProduct(int id) async {
    final token = await ApiService.getToken();
    if (token == null) return;
    try {
      await ApiService.deleteProduct(token, id);
      await _loadData();
    } catch (_) {}
  }

  Future<void> _confirmDelete(Product p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
        ),
        title: Text('Delete product?', style: AppText.headlineMd()),
        content: Text(
          '${p.name} will be removed from the store.',
          style: AppText.body(color: AppColors.textSecondary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Cancel',
                  height: 44,
                  onPressed: () => Navigator.pop(ctx, false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: 'Delete',
                  height: 44,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed == true) await _deleteProduct(p.id);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  List<Product> get _lowStockProducts =>
      _products.where((p) => p.stock <= 5).toList();

  List<Product> get _filteredProducts {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return _products;
    return _products.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    if (user?.role != 'admin') {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('Access denied. Admin only.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _header(user?.location ?? 'Salem'),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _loadData,
                      child: IndexedStack(
                        index: _tab,
                        children: [
                          _dashboardTab(),
                          _ordersTab(),
                          _productsTab(),
                          _settingsTab(),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: _navItems,
      ),
    );
  }

  Widget _header(String location) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(child: Text('Admin Dashboard', style: AppText.headlineMd())),
          CityChip(city: location),
          const SizedBox(width: 8),
          InkWell(
            onTap: _loadData,
            customBorder: const CircleBorder(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadow.cardSoft,
              ),
              child: const Icon(Icons.refresh, size: 20, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================ TAB 1: DASH

  Widget _dashboardTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // A. Stat cards 2x2
        Row(
          children: [
            Expanded(
              child: _statCard(
                bg: AppColors.successContainer,
                fg: AppColors.onSuccessContainer,
                icon: Icons.currency_rupee,
                value: inr(_stats?.totalRevenue ?? 0),
                label: 'Revenue today',
                chip: 'Live',
                chipColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                bg: AppColors.primaryContainer,
                fg: AppColors.onPrimaryContainer,
                icon: Icons.shopping_bag,
                value: '${_stats?.totalSales ?? 0}',
                label: 'Orders today',
                chip: '+12%',
                chipColor: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                bg: AppColors.accentOrangeContainer,
                fg: AppColors.onAccentOrangeContainer,
                icon: Icons.schedule,
                value: '${_stats?.pendingOrders ?? 0}',
                label: 'Pending',
                chip: 'Action',
                chipColor: AppColors.onAccentOrangeContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                bg: AppColors.errorContainer,
                fg: AppColors.onErrorContainer,
                icon: Icons.warning,
                value: '${_lowStockProducts.length}',
                label: 'Low stock',
                chip: 'Restock',
                chipColor: AppColors.onErrorContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _weeklyRevenueCard(),
        const SizedBox(height: 16),
        _ordersToFulfilCard(),
        const SizedBox(height: 16),
        _stockAlertsCard(),
        const SizedBox(height: 16),
        _addInventoryCard(),
      ],
    );
  }

  Widget _statCard({
    required Color bg,
    required Color fg,
    required IconData icon,
    required String value,
    required String label,
    required String chip,
    required Color chipColor,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, size: 18, color: fg),
              ),
              Text(chip, style: AppText.caption(color: chipColor, weight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.headlineMd().copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppText.caption()),
        ],
      ),
    );
  }

  Widget _weeklyRevenueCard() {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const heights = [52, 64, 46, 78, 84, 70, 96];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Weekly revenue', style: AppText.titleLg()),
              Text('\u20b9k \u00b7 Salem', style: AppText.caption()),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 144,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 120 * heights[i] / 100,
                            decoration: i == 6
                                ? const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [AppColors.primary, AppColors.secondary],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  )
                                : BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.75),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            labels[i],
                            style: i == 6
                                ? AppText.caption(color: AppColors.primary, weight: FontWeight.w700)
                                : AppText.caption(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ordersToFulfilCard() {
    final recent = _orders.take(4).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Orders to fulfil', style: AppText.titleLg()),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _tab = 1),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text('View all', style: AppText.label(color: AppColors.primary)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('No orders yet.', style: AppText.caption()),
            )
          else
            for (final o in recent) ...[
              const Divider(height: 1, color: AppColors.border),
              _fulfilRow(o),
            ],
        ],
      ),
    );
  }

  Widget _fulfilRow(Order o) {
    Widget? trailing;
    final s = o.status.toLowerCase();
    if (s == 'pending') {
      trailing = _pill(
        label: 'Mark paid \u2713',
        bg: AppColors.primaryContainer,
        fg: AppColors.onPrimaryContainer,
        height: 32,
        radius: AppRadius.full,
        onTap: () => _snack('Marked paid (demo)'),
      );
    } else if (s == 'paid') {
      trailing = _pill(
        label: 'Ship \u2192',
        bg: AppColors.secondaryContainer,
        fg: AppColors.onSecondaryContainer,
        height: 32,
        radius: AppRadius.full,
        onTap: () => _snack('Order shipped (demo)'),
      );
    } else if (s == 'shipped') {
      trailing = Text('With Ravi', style: AppText.caption());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('#ORD-${o.id}', style: AppText.mono(fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  '${o.customerName ?? 'Customer'} \u00b7 ${inr(o.totalAmount)}',
                  style: AppText.caption(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          StatusBadge(status: o.status),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget _pill({
    required String label,
    required Color bg,
    required Color fg,
    double height = 36,
    double radius = AppRadius.md,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
        ),
        alignment: Alignment.center,
        child: Text(label, style: AppText.label(fontSize: 13, color: fg)),
      ),
    );
  }

  Widget _stockAlertsCard() {
    final low = _lowStockProducts.take(4).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stock alerts', style: AppText.titleLg()),
          if (low.isEmpty) ...[
            const SizedBox(height: 8),
            Text('All stock levels are healthy.', style: AppText.caption()),
          ] else
            for (var i = 0; i < low.length; i++)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  border: i == 0
                      ? null
                      : const Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(low[i].name, style: AppText.bodyBold()),
                          const SizedBox(height: 2),
                          Text(
                            low[i].stock == 0
                                ? 'Sold out \u00b7 0 left'
                                : 'Low: ${low[i].stock} left',
                            style: AppText.caption(color: AppColors.onErrorContainer),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _pill(
                      label: 'Restock',
                      bg: AppColors.errorContainer,
                      fg: AppColors.onErrorContainer,
                      onTap: () => setState(() => _tab = 2),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _addInventoryCard() {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add fresh inventory', style: AppText.titleLg()),
                const SizedBox(height: 2),
                Text('Set SMALL, BIG & BULK tiers', style: AppText.caption()),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 148,
            child: PrimaryButton(
              label: 'Add product',
              icon: Icons.add,
              height: 44,
              onPressed: () => setState(() => _tab = 2),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================== TAB 2: ORDERS

  Widget _ordersTab() {
    if (_orders.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: AppColors.primary.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 12),
                Text('No orders yet', style: AppText.bodyBold()),
              ],
            ),
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final o in _orders) ...[
          _fullOrderCard(o),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _fullOrderCard(Order o) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text('#ORD-${o.id}', style: AppText.mono(fontSize: 12)),
              ),
              const Spacer(),
              StatusBadge(status: o.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(o.customerName ?? 'Customer', style: AppText.bodyBold()),
          const SizedBox(height: 4),
          if (o.items.isEmpty)
            Text('No line items', style: AppText.caption())
          else
            for (final i in o.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${i.quantity} \u00d7 ${i.productName}',
                        style: AppText.body(fontSize: 14),
                      ),
                    ),
                    Text(
                      inr(i.price * i.quantity),
                      style: AppText.caption().copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppText.body()),
              Text(inr(o.totalAmount), style: AppText.price()),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Placed ${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year} \u00b7 ${o.location.toUpperCase()}',
            style: AppText.caption(),
          ),
        ],
      ),
    );
  }

  // ========================================================= TAB 3: PRODUCTS

  Widget _productsTab() {
    final list = _filteredProducts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _addProductForm(),
        const SizedBox(height: 16),
        AppSearchField(
          hint: 'Search products\u2026',
          onChanged: (v) => setState(() => _search = v),
        ),
        const SizedBox(height: 16),
        if (list.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                _search.isEmpty ? 'No products yet.' : 'No matching products.',
                style: AppText.body(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          for (final p in list) ...[
            _productRow(p),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _addProductForm() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add product', style: AppText.titleLg()),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            style: AppText.body(),
            decoration: const InputDecoration(hintText: 'Product name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppText.body(),
            decoration: const InputDecoration(hintText: 'Price'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _stockController,
            keyboardType: TextInputType.number,
            style: AppText.body(),
            decoration: const InputDecoration(hintText: 'Stock'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _imageUrlController,
            style: AppText.body(),
            decoration: const InputDecoration(hintText: 'Image URL (optional)'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _sizeType,
                  style: AppText.body(fontSize: 14),
                  decoration: const InputDecoration(hintText: 'Size type'),
                  items: ['small', 'big', 'bulk']
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e.toUpperCase(), style: AppText.label(fontSize: 12)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _sizeType = v ?? 'small'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _location,
                  style: AppText.body(fontSize: 14),
                  decoration: const InputDecoration(hintText: 'Location'),
                  items: [
                    'salem', 'chennai', 'coimbatore', 'madurai', 'trichy', 'mysore', 'bangalore',
                  ]
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e.toUpperCase(), style: AppText.label(fontSize: 12)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _location = v ?? 'salem'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            style: AppText.body(fontSize: 14),
            decoration: const InputDecoration(hintText: 'Category'),
            items: _categories
                .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e, style: AppText.label(fontSize: 12)),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? 'other'),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'ADD PRODUCT',
            loading: _saving,
            height: 46,
            onPressed: _addProduct,
          ),
        ],
      ),
    );
  }

  Widget _productRow(Product p) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: AppText.bodyBold()),
                const SizedBox(height: 2),
                Text(
                  '${inr(p.price)} \u00b7 Stock ${p.stock} \u00b7 ${p.sizeType.toUpperCase()} \u00b7 ${p.location.toUpperCase()}',
                  style: AppText.caption(),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _confirmDelete(p),
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
          ),
        ],
      ),
    );
  }

  // ======================================================== TAB 4: SETTINGS

  Widget _settingsTab() {
    final user = context.watch<UserProvider>().user;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Store location', style: AppText.titleLg()),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    user == null || user.location.isEmpty
                        ? 'Salem'
                        : user.location[0].toUpperCase() + user.location.substring(1),
                    style: AppText.body(),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Notification preferences', style: AppText.titleLg()),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Order updates', style: AppText.body()),
                  Switch(
                    value: _notifOrders,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) => setState(() => _notifOrders = v),
                  ),
                ],
              ),
              const Divider(height: 1, color: AppColors.border),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Promotions & offers', style: AppText.body()),
                  Switch(
                    value: _notifPromos,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) => setState(() => _notifPromos = v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('About', style: AppText.titleLg()),
              const SizedBox(height: 8),
              Text('Chandra Flower Shop', style: AppText.body()),
              const SizedBox(height: 4),
              Text('v2.0.0', style: AppText.mono(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
