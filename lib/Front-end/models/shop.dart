import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sushishop/Front-end/models/food.dart';

class CartItem {
  final Food food;
  int quantity;

  CartItem({required this.food, required this.quantity});

  double get subtotal => food.price * quantity;
}

class Shop extends ChangeNotifier {
  static const _cartKey = 'cart';
  static const _favoritesKey = 'favorites';
  static const _promoKey = 'promo_applied';

  /// Discount given by the "Redeem" promo banner.
  static const double promoPercent = 32;

  final SharedPreferences? _prefs;

  /// [prefs] is optional so the shop can run without storage (e.g. in tests).
  Shop([this._prefs]) {
    _load();
  }

  final List<Food> _menu = const [
    Food(
      name: 'Salmon Sushi',
      rating: 4.9,
      price: 45000,
      imagePath: 'lib/Front-end/images/salmon_sushi.png',
      description:
          'Delicate slices of fresh Atlantic salmon drape elegantly over a pillow '
          'of perfectly seasoned sushi rice. Its vibrant hue and buttery texture '
          'promise an exquisite melt-in-your-mouth experience, paired with a '
          'whisper of wasabi and a side of traditional pickled ginger.',
    ),
    Food(
      name: 'Tuna',
      rating: 4.8,
      price: 50000,
      imagePath: 'lib/Front-end/images/tuna.png',
      description:
          'Rich, ruby-red tuna sliced fresh and laid over hand-pressed sushi rice. '
          'Clean, meaty and lightly sweet, it is a timeless classic that lets the '
          'quality of the fish speak for itself.',
    ),
    Food(
      name: 'Salmon Eggs',
      rating: 4.7,
      price: 55000,
      imagePath: 'lib/Front-end/images/salmon_eggs.png',
      description:
          'Glistening ikura pearls crowned on crisp nori and seasoned rice. Each '
          'bite bursts with a briny, savory flavor of the sea.',
    ),
    Food(
      name: 'Sushi Platter',
      rating: 4.9,
      price: 120000,
      imagePath: 'lib/Front-end/images/many_sushi.png',
      description:
          'A generous assortment of our chef\'s favorite nigiri and rolls, '
          'perfect for sharing or for when you simply cannot choose just one.',
    ),
  ];

  final List<CartItem> _cart = [];
  final Set<String> _favoriteNames = {};
  bool _promoApplied = false;

  List<Food> get menu => List.unmodifiable(_menu);
  List<CartItem> get cart => List.unmodifiable(_cart);

  // ---------- Cart ----------

  int get totalItems => _cart.fold(0, (sum, item) => sum + item.quantity);
  double get subtotalPrice => _cart.fold(0, (sum, item) => sum + item.subtotal);
  double get discount =>
      _promoApplied ? (subtotalPrice * promoPercent / 100).roundToDouble() : 0;
  double get totalPrice => subtotalPrice - discount;

  void addToCart(Food food, int quantity) {
    if (quantity <= 0) return;
    final existing = _cart.where((item) => item.food == food);
    if (existing.isNotEmpty) {
      existing.first.quantity += quantity;
    } else {
      _cart.add(CartItem(food: food, quantity: quantity));
    }
    _changed();
  }

  void decreaseQuantity(Food food) {
    final index = _cart.indexWhere((item) => item.food == food);
    if (index == -1) return;
    if (_cart[index].quantity > 1) {
      _cart[index].quantity--;
    } else {
      _cart.removeAt(index);
    }
    _changed();
  }

  void increaseQuantity(Food food) => addToCart(food, 1);

  void removeFromCart(Food food) {
    _cart.removeWhere((item) => item.food == food);
    _changed();
  }

  /// Empties the cart after checkout; the promo is single-use.
  void clearCart() {
    _cart.clear();
    _promoApplied = false;
    _changed();
  }

  // ---------- Promo ----------

  bool get promoApplied => _promoApplied;

  /// Returns false if the promo was already active.
  bool redeemPromo() {
    if (_promoApplied) return false;
    _promoApplied = true;
    _changed();
    return true;
  }

  // ---------- Search ----------

  List<Food> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return menu;
    return _menu.where((f) => f.name.toLowerCase().contains(q)).toList();
  }

  // ---------- Favorites ----------

  bool isFavorite(Food food) => _favoriteNames.contains(food.name);

  List<Food> get favorites =>
      _menu.where((f) => _favoriteNames.contains(f.name)).toList();

  void toggleFavorite(Food food) {
    if (!_favoriteNames.remove(food.name)) _favoriteNames.add(food.name);
    _changed();
  }

  // ---------- Storage ----------

  void _changed() {
    notifyListeners();
    _save();
  }

  void _save() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setString(
      _cartKey,
      jsonEncode({for (final item in _cart) item.food.name: item.quantity}),
    );
    prefs.setStringList(_favoritesKey, _favoriteNames.toList());
    prefs.setBool(_promoKey, _promoApplied);
  }

  void _load() {
    final prefs = _prefs;
    if (prefs == null) return;
    final byName = {for (final f in _menu) f.name: f};

    final rawCart = prefs.getString(_cartKey);
    if (rawCart != null) {
      try {
        final decoded = jsonDecode(rawCart) as Map<String, dynamic>;
        decoded.forEach((name, qty) {
          final food = byName[name];
          // Skip foods no longer on the menu and corrupt quantities.
          if (food != null && qty is int && qty > 0) {
            _cart.add(CartItem(food: food, quantity: qty));
          }
        });
      } catch (_) {
        // Corrupt data: start with an empty cart.
      }
    }

    _favoriteNames.addAll(
      (prefs.getStringList(_favoritesKey) ?? []).where(byName.containsKey),
    );
    _promoApplied = prefs.getBool(_promoKey) ?? false;
  }
}
