import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get total => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String? _couponCode;

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get total => _items.fold<double>(0, (sum, item) => sum + item.total);

  // ---------- Coupon (FRESH20 = 20% off) ----------
  String? get couponCode => _couponCode;
  bool get hasCoupon => _couponCode != null;
  double get discount => hasCoupon ? total * 0.2 : 0.0;
  double get payable => total - discount;

  /// Returns true when the code is a valid coupon.
  bool applyCoupon(String code) {
    if (code.toUpperCase() == 'FRESH20') {
      _couponCode = 'FRESH20';
      notifyListeners();
      return true;
    }
    return false;
  }

  void clearCoupon() {
    if (_couponCode != null) {
      _couponCode = null;
      notifyListeners();
    }
  }

  void add(Product product, int quantity) {
    for (final item in _items) {
      if (item.product.id == product.id) {
        item.quantity += quantity;
        notifyListeners();
        return;
      }
    }
    _items.add(CartItem(product: product, quantity: quantity));
    notifyListeners();
  }

  /// Decrement quantity by one (removes the item when it reaches 0).
  void decrement(Product product) {
    for (final item in List<CartItem>.from(_items)) {
      if (item.product.id == product.id) {
        item.quantity -= 1;
        if (item.quantity <= 0) {
          _items.remove(item);
        }
        notifyListeners();
        return;
      }
    }
  }

  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      remove(product);
      return;
    }
    for (final item in _items) {
      if (item.product.id == product.id) {
        item.quantity = quantity;
        notifyListeners();
        return;
      }
    }
    _items.add(CartItem(product: product, quantity: quantity));
    notifyListeners();
  }

  void remove(Product product) {
    _items.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _couponCode = null;
    notifyListeners();
  }
}
