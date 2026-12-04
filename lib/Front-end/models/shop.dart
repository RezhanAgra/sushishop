import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/models/order.dart';
import 'package:sushishop/Front-end/services/shop_repository.dart';

class CartItem {
  final Food food;
  int quantity;

  CartItem({required this.food, required this.quantity});

  int get subtotal => food.price * quantity;
}

class Shop extends ChangeNotifier {
  /// The voucher behind the "Redeem" button on the home banner.
  static const bannerVoucherCode = 'TOKYO32';
  static const bannerPercent = 32;

  final ShopRepository _repo;

  Shop(this._repo);

  List<Food> _menu = [];
  final List<CartItem> _cart = [];
  final Set<String> _favoriteIds = {};
  int _shippingFee = 0;
  String? _voucherCode;
  int _voucherPercent = 0;

  bool _isLoading = false;
  String? _loadError;

  final _errors = StreamController<String>.broadcast();

  /// Background failures (e.g. a cart change that did not reach the server),
  /// meant to be shown as a snackbar.
  Stream<String> get errors => _errors.stream;

  /// Server writes run one at a time, in order, so fast taps can't race.
  Future<void> _writeQueue = Future.value();

  List<Food> get menu => List.unmodifiable(_menu);
  List<CartItem> get cart => List.unmodifiable(_cart);
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;

  // ---------- Loading ----------

  /// Loads the menu and the signed-in user's cart and favorites.
  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repo.fetchMenu(),
        _repo.fetchShippingFee(),
        _repo.fetchCart(),
        _repo.fetchFavorites(),
      ]);
      _menu = results[0] as List<Food>;
      _shippingFee = results[1] as int;
      final savedCart = results[2] as Map<String, int>;
      final byId = {for (final f in _menu) f.id: f};
      _cart
        ..clear()
        ..addAll([
          for (final e in savedCart.entries)
            if (byId[e.key] != null)
              CartItem(food: byId[e.key]!, quantity: e.value),
        ]);
      _favoriteIds
        ..clear()
        ..addAll((results[3] as Set<String>).where(byId.containsKey));
    } on ShopException catch (e) {
      _loadError = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Forgets the signed-in user's data (after sign-out).
  void reset() {
    _cart.clear();
    _favoriteIds.clear();
    _voucherCode = null;
    _voucherPercent = 0;
    notifyListeners();
  }

  void _write(Future<void> Function() action) {
    _writeQueue = _writeQueue.then((_) async {
      try {
        await action();
      } on ShopException catch (e) {
        _errors.add(e.message);
      }
    });
  }

  // ---------- Cart ----------

  int get totalItems => _cart.fold(0, (sum, item) => sum + item.quantity);
  int get subtotalPrice => _cart.fold(0, (sum, item) => sum + item.subtotal);
  int get shippingFee => _cart.isEmpty ? 0 : _shippingFee;

  /// Preview only; the server computes the real discount at checkout.
  int get discount => (subtotalPrice * _voucherPercent / 100).round();
  int get totalPrice => subtotalPrice - discount + shippingFee;

  int quantityOf(Food food) =>
      _cart.where((i) => i.food == food).fold(0, (s, i) => s + i.quantity);

  void _setQuantity(Food food, int quantity) {
    final index = _cart.indexWhere((item) => item.food == food);
    if (quantity <= 0) {
      if (index != -1) _cart.removeAt(index);
    } else if (index == -1) {
      _cart.add(CartItem(food: food, quantity: quantity));
    } else {
      _cart[index].quantity = quantity;
    }
    notifyListeners();
    _write(() => _repo.setCartQuantity(food.id, quantity));
  }

  void addToCart(Food food, int quantity) {
    if (quantity <= 0) return;
    _setQuantity(food, (quantityOf(food) + quantity).clamp(1, 99));
  }

  void increaseQuantity(Food food) => addToCart(food, 1);
  void decreaseQuantity(Food food) => _setQuantity(food, quantityOf(food) - 1);
  void removeFromCart(Food food) => _setQuantity(food, 0);

  // ---------- Voucher ----------

  String? get voucherCode => _voucherCode;
  bool get promoApplied => _voucherCode != null;
  int get voucherPercent => _voucherPercent;

  /// Checks the banner voucher with the server. Returns an error message,
  /// or null on success.
  Future<String?> redeemPromo() async {
    if (promoApplied) return 'Promo already applied';
    try {
      _voucherPercent = await _repo.checkVoucher(bannerVoucherCode);
      _voucherCode = bannerVoucherCode;
      notifyListeners();
      return null;
    } on ShopException catch (e) {
      return e.message;
    }
  }

  // ---------- Checkout & orders ----------

  /// Places the order on the server. The cart and voucher are cleared on
  /// success. Throws [ShopException] with a readable message on failure.
  Future<Order> placeOrder(CheckoutDetails details) async {
    if (_cart.isEmpty) throw const ShopException('Your cart is empty');
    await _writeQueue; // make sure the server has the latest cart first
    final order = await _repo.placeOrder(
      items: {for (final i in _cart) i.food.id: i.quantity},
      details: details,
      voucherCode: _voucherCode,
    );
    _cart.clear();
    _voucherCode = null;
    _voucherPercent = 0;
    notifyListeners();
    return order;
  }

  Future<String> createPayment(Order order) => _repo.createPayment(order.id);

  Future<List<Order>> fetchOrders() => _repo.fetchOrders();

  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    reset();
  }

  // ---------- Search ----------

  List<Food> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return menu;
    return _menu.where((f) => f.name.toLowerCase().contains(q)).toList();
  }

  // ---------- Favorites ----------

  bool isFavorite(Food food) => _favoriteIds.contains(food.id);

  List<Food> get favorites =>
      _menu.where((f) => _favoriteIds.contains(f.id)).toList();

  void toggleFavorite(Food food) {
    final nowFavorite = !_favoriteIds.remove(food.id);
    if (nowFavorite) _favoriteIds.add(food.id);
    notifyListeners();
    _write(() => _repo.setFavorite(food.id, nowFavorite));
  }

  /// Waits until all pending server writes are done (used by tests).
  @visibleForTesting
  Future<void> get pendingWrites => _writeQueue;

  @override
  void dispose() {
    _errors.close();
    super.dispose();
  }
}
