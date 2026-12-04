import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/utils/format.dart';

void main() {
  group('Shop cart', () {
    late Shop shop;

    setUp(() => shop = Shop());

    test('starts empty', () {
      expect(shop.cart, isEmpty);
      expect(shop.totalItems, 0);
      expect(shop.totalPrice, 0);
    });

    test('adding the same food merges quantities', () {
      final salmon = shop.menu.first;
      shop.addToCart(salmon, 2);
      shop.addToCart(salmon, 1);
      expect(shop.cart.length, 1);
      expect(shop.totalItems, 3);
      expect(shop.totalPrice, salmon.price * 3);
    });

    test('ignores zero or negative quantity', () {
      shop.addToCart(shop.menu.first, 0);
      shop.addToCart(shop.menu.first, -1);
      expect(shop.cart, isEmpty);
    });

    test('decrease removes the item at quantity 1', () {
      final tuna = shop.menu[1];
      shop.addToCart(tuna, 1);
      shop.decreaseQuantity(tuna);
      expect(shop.cart, isEmpty);
    });

    test('total sums different foods', () {
      final a = shop.menu[0];
      final b = shop.menu[1];
      shop.addToCart(a, 1);
      shop.addToCart(b, 2);
      expect(shop.totalPrice, a.price + b.price * 2);
      shop.removeFromCart(b);
      expect(shop.totalPrice, a.price);
      shop.clearCart();
      expect(shop.cart, isEmpty);
    });

    test('search is case-insensitive', () {
      expect(shop.search('TUNA').map((f) => f.name), contains('Tuna'));
      expect(shop.search('xyz'), isEmpty);
      expect(shop.search('').length, shop.menu.length);
    });

    test('promo applies discount once and resets after checkout', () {
      final food = shop.menu.first;
      shop.addToCart(food, 2);
      expect(shop.redeemPromo(), isTrue);
      expect(shop.redeemPromo(), isFalse);
      final expectedDiscount =
          (food.price * 2 * Shop.promoPercent / 100).roundToDouble();
      expect(shop.discount, expectedDiscount);
      expect(shop.totalPrice, food.price * 2 - expectedDiscount);
      shop.clearCart();
      expect(shop.promoApplied, isFalse);
    });

    test('favorites toggle on and off', () {
      final food = shop.menu[1];
      shop.toggleFavorite(food);
      expect(shop.isFavorite(food), isTrue);
      expect(shop.favorites, [food]);
      shop.toggleFavorite(food);
      expect(shop.favorites, isEmpty);
    });
  });

  group('Shop storage', () {
    test('cart, favorites and promo survive a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final first = Shop(prefs);
      first.addToCart(first.menu[0], 3);
      first.toggleFavorite(first.menu[1]);
      first.redeemPromo();

      final second = Shop(prefs);
      expect(second.totalItems, 3);
      expect(second.cart.single.food.name, first.menu[0].name);
      expect(second.isFavorite(second.menu[1]), isTrue);
      expect(second.promoApplied, isTrue);
    });

    test('corrupt or outdated saved data is ignored', () async {
      SharedPreferences.setMockInitialValues({
        'cart': '{"Removed Dish": 2, "Tuna": "x", "Salmon Sushi": 1}',
        'favorites': ['Removed Dish'],
      });
      final shop = Shop(await SharedPreferences.getInstance());
      expect(shop.totalItems, 1);
      expect(shop.favorites, isEmpty);

      SharedPreferences.setMockInitialValues({'cart': 'not json'});
      expect(Shop(await SharedPreferences.getInstance()).cart, isEmpty);
    });
  });

  test('formatRupiah', () {
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(500), 'Rp 500');
    expect(formatRupiah(45000), 'Rp 45.000');
    expect(formatRupiah(1234567), 'Rp 1.234.567');
    expect(formatRupiah(-14400), '-Rp 14.400');
  });
}
