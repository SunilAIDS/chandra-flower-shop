import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'home_screen.dart';
import 'shop_screen.dart';

/// My Orders — Active/Past segmented tabs with a featured order timeline,
/// past-order rows and an empty state. Tab content of the HomeScreen shell
/// (bottom navigation is owned by the shell — do not add another one here).
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

enum _StepState { done, current, future }

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  static const _activeStatuses = {'pending', 'paid', 'shipped'};
  static const _pastStatuses = {'delivered', 'cancelled'};

  bool _loading = true;
  List<Order> _orders = [];
  int _tab = 0; // 0 = Active, 1 = Past

  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _loadOrders();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final token = await ApiService.getToken();
    if (token == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final orders = await ApiService.getMyOrders(token);
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Order> get _activeOrders =>
      _orders.where((o) => _activeStatuses.contains(o.status.toLowerCase())).toList();

  List<Order> get _pastOrders =>
      _orders.where((o) => _pastStatuses.contains(o.status.toLowerCase())).toList();

  // ---------------------------------------------------------------- helpers

  String _fmtTimestamp(DateTime t) {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    var h = t.hour % 12;
    if (h == 0) h = 12;
    final ampm = t.hour < 12 ? 'AM' : 'PM';
    return '${days[t.weekday % 7]} $h:${t.minute.toString().padLeft(2, '0')} $ampm';
  }

  String _fmtDate(DateTime t) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${t.day} ${months[t.month - 1]} ${t.year}';
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openShop() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen()));
  }

  Widget _thumb(Order order, double size) {
    final url = order.items.isNotEmpty ? order.items.first.imageUrl : null;
    final emoji = Center(
      child: Text('💐', style: TextStyle(fontSize: size * 0.42)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: size,
        height: size,
        color: AppColors.primaryContainer,
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => emoji,
              )
            : emoji,
      ),
    );
  }

  Widget _idChip(Order order) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text('#ORD-${order.id}', style: AppText.mono(fontSize: 12)),
    );
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final location = (user?.location.isNotEmpty ?? false)
        ? _cap(user!.location)
        : 'Salem';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadOrders,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('My Orders', style: AppText.headlineLg()),
                        Text(location, style: AppText.caption()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _segmentedTabs(),
                    const SizedBox(height: 16),
                    if (_orders.isEmpty)
                      _emptyState()
                    else if (_tab == 0)
                      _activePanel()
                    else
                      _pastPanel(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _segmentedTabs() {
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
          _segTab(0, 'Active'),
          _segTab(1, 'Past'),
        ],
      ),
    );
  }

  Widget _segTab(int index, String label) {
    final selected = _tab == index;
    return Expanded(
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        height: 40,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _tab = index),
          child: Center(
            child: Text(
              label,
              style: AppText.label(
                fontSize: 13,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------- active panel

  Widget _activePanel() {
    final active = _activeOrders;
    final past = _pastOrders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (active.isNotEmpty) ...[
          _featuredCard(active.first),
          const SizedBox(height: 16),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'No active orders right now.',
              style: AppText.body(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (past.isNotEmpty) ...[
          for (final o in past) ...[
            _pastCard(o),
            const SizedBox(height: 16),
          ],
        ],
      ],
    );
  }

  Widget _pastPanel() {
    final past = _pastOrders;
    if (past.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          'Nothing here yet.',
          style: AppText.body(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in past) ...[
          _pastCard(o),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _featuredCard(Order order) {
    final user = context.watch<UserProvider>().user;
    final firstName = (user?.name.isNotEmpty ?? false)
        ? user!.name.trim().split(RegExp(r'\s+')).first
        : 'Your';
    final n = order.items.length;
    final firstItem = n > 0 ? order.items.first.productName : 'Flowers';
    final title = n > 1
        ? '$firstName\u2019s order \u2014 $firstItem & ${n - 1} more'
        : firstItem;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header — id chip + status badge
          Row(
            children: [
              _idChip(order),
              const Spacer(),
              StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 12),
          // 2. Product row
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                _thumb(order, 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyBold()),
                      const SizedBox(height: 4),
                      Text(
                        '$n items \u00b7 ${inr(order.totalAmount)}',
                        style: AppText.caption().copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 3. Four-step vertical timeline
          ..._timelineSteps(order),
          // 4. Rider row (shipped only)
          if (order.status.toLowerCase() == 'shipped') ...[
            const SizedBox(height: 12),
            _riderRow(),
          ],
          const SizedBox(height: 12),
          // 5. Action row
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'View invoice',
                  height: 44,
                  onPressed: () => _snack('Invoice downloaded'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SecondaryButton(
                  label: 'Reorder',
                  height: 44,
                  onPressed: _openShop,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- timeline

  List<Widget> _timelineSteps(Order order) {
    final s = order.status.toLowerCase();

    final prepared = s == 'paid' || s == 'shipped' || s == 'delivered'
        ? _StepState.done
        : (s == 'pending' ? _StepState.current : _StepState.future);
    final outForDelivery = s == 'delivered'
        ? _StepState.done
        : (s == 'shipped' ? _StepState.current : _StepState.future);
    final delivered = s == 'delivered' ? _StepState.done : _StepState.future;

    return [
      _timelineStep(
        label: 'Order placed',
        state: _StepState.done,
        timestamp: _fmtTimestamp(order.createdAt),
        isLast: false,
      ),
      _timelineStep(
        label: 'Being prepared',
        state: prepared,
        sub: 'Garlands hand-tied fresh',
        isLast: false,
      ),
      _timelineStep(
        label: 'Out for delivery',
        state: outForDelivery,
        sub: outForDelivery == _StepState.current ? 'Ravi is 2 km away' : null,
        isLast: false,
      ),
      _timelineStep(
        label: 'Delivered',
        state: delivered,
        sub: delivered == _StepState.future && s != 'cancelled'
            ? 'Expected today, 6 PM'
            : null,
        isLast: true,
      ),
    ];
  }

  Widget _timelineStep({
    required String label,
    required _StepState state,
    String? sub,
    String? timestamp,
    required bool isLast,
  }) {
    final future = state == _StepState.future;
    final labelStyle = state == _StepState.future
        ? AppText.body(color: AppColors.textSecondary)
        : (state == _StepState.current
            ? AppText.bodyBold(color: AppColors.primary)
            : AppText.bodyBold());

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                _stepCircle(state),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(width: 2, color: AppColors.border),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Opacity(
                opacity: future ? 0.6 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(label, style: labelStyle)),
                        if (timestamp != null)
                          Text(
                            timestamp,
                            style: AppText.mono(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    if (sub != null) ...[
                      const SizedBox(height: 2),
                      Text(sub, style: AppText.caption()),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepCircle(_StepState state) {
    switch (state) {
      case _StepState.done:
        return Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.successContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 14, color: AppColors.onSuccessContainer),
        );
      case _StepState.current:
        return Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.45, end: 1).animate(_pulse),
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
        );
      case _StepState.future:
        return Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.surfaceSubtle,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
    }
  }

  // ------------------------------------------------------------- rider row

  Widget _riderRow() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryContainer,
            child: Icon(Icons.person, size: 20, color: AppColors.onPrimaryContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ravi K.', style: AppText.bodyBold()),
                const SizedBox(height: 2),
                Text('Delivery partner \u00b7 Salem', style: AppText.caption()),
              ],
            ),
          ),
          _roundBtn(
            bg: AppColors.surface,
            fg: AppColors.primary,
            icon: Icons.call,
            onTap: () => _snack('Calling Ravi K\u2026'),
          ),
          const SizedBox(width: 8),
          _roundBtn(
            bg: AppColors.whatsapp,
            fg: Colors.white,
            icon: Icons.chat,
            onTap: () => _snack('Opening WhatsApp chat with Ravi K\u2026'),
          ),
        ],
      ),
    );
  }

  Widget _roundBtn({
    required Color bg,
    required Color fg,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: fg),
      ),
    );
  }

  // ------------------------------------------------------------- past cards

  Widget _pastCard(Order order) {
    final n = order.items.length;
    final firstItem = n > 0 ? order.items.first.productName : 'Flowers';
    final statusWord = _cap(order.status.toLowerCase());

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _idChip(order),
              const Spacer(),
              StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(firstItem, style: AppText.bodyBold()),
                    const SizedBox(height: 4),
                    Text(
                      '$statusWord ${_fmtDate(order.createdAt)} \u00b7 ${inr(order.totalAmount)}',
                      style: AppText.caption(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _openShop,
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Order again',
                    style: AppText.label(fontSize: 13, color: AppColors.onPrimaryContainer),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ empty state

  Widget _emptyState() {
    return AppCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.local_florist,
            size: 48,
            color: AppColors.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 12),
          Text('No older orders yet', style: AppText.bodyBold()),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: PrimaryButton(
              label: 'Browse fresh flowers',
              height: 40,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen(initialIndex: 1)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
