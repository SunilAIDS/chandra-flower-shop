import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'account_screen.dart';
import 'home_section.dart';
import 'orders_screen.dart';
import 'shop_screen.dart';

/// App shell — floating 4-tab navigation: Home · Shop · Orders · Account.
/// Admin dashboard is reached from the Account screen (full-screen route).
class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  static const _items = [
    FloatingNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
    FloatingNavItem(icon: Icons.storefront_outlined, activeIcon: Icons.storefront, label: 'Shop'),
    FloatingNavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long, label: 'Orders'),
    FloatingNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final tabs = <Widget>[
      const HomeSection(key: ValueKey('home')),
      const ShopScreen(key: ValueKey('shop')),
      const OrdersScreen(key: ValueKey('orders')),
      const AccountScreen(key: ValueKey('account')),
    ];

    final index = _currentIndex.clamp(0, tabs.length - 1);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: index, children: tabs),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: index,
        onTap: (i) => setState(() => _currentIndex = i),
        items: _items,
      ),
    );
  }
}
