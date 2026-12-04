import 'package:flutter_test/flutter_test.dart';
import 'package:sushishop/Front-end/models/order.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/services/shop_repository.dart';
import 'package:sushishop/Front-end/utils/format.dart';

import 'fake_repository.dart';

const details = CheckoutDetails(
  name: 'Budi',
  phone: '081234567890',
  address: 'Jl. Sudirman No. 1, Jakarta',
  notes: '',
  paymentMethod: PaymentMethod.cod,
);

void main() {
  late FakeShopRepository repo;
  late Shop shop;

  setUp(() async {
    repo = FakeShopRepository();
    shop = Shop(repo);
    await shop.load();
  });

  group('loading', () {
    test('loads menu, shipping fee, saved cart and favorites', () async {
      repo.cart['tuna'] = 2;
      repo.cart['removed-dish'] = 1; // no longer on the menu
      repo.favoriteIds.addAll({'salmon-sushi', 'removed-dish'});
      await shop.load();

      expect(shop.menu.length, 2);
      expect(shop.totalItems, 2);
      expect(shop.favorites.map((f) => f.id), ['salmon-sushi']);
      expect(shop.shippingFee, 10000);
      expect(shop.loadError, isNull);
    });

    test('reports a readable error when offline', () async {
      repo.offline = true;
      final fresh = Shop(repo);
      await fresh.load();
      expect(fresh.loadError, 'Offline');
      expect(fresh.menu, isEmpty);
    });

    test('reset forgets user data but keeps the menu', () async {
      shop.addToCart(shop.menu.first, 1);
      shop.toggleFavorite(shop.menu.first);
      shop.reset();
      expect(shop.cart, isEmpty);
      expect(shop.favorites, isEmpty);
      expect(shop.menu, isNotEmpty);
    });
  });

  group('cart', () {
    test('changes are saved to the server in order', () async {
      final salmon = shop.menu.first;
      shop.addToCart(salmon, 2);
      shop.increaseQuantity(salmon);
      shop.decreaseQuantity(salmon);
      await shop.pendingWrites;
      expect(repo.cart, {'salmon-sushi': 2});
      expect(repo.writes, 3);
    });

    test('totals include shipping only when the cart has items', () {
      expect(shop.totalPrice, 0);
      shop.addToCart(shop.menu[0], 1);
      shop.addToCart(shop.menu[1], 2);
      expect(shop.subtotalPrice, 45000 + 50000 * 2);
      expect(shop.totalPrice, 145000 + 10000);
    });

    test('ignores zero quantity and caps at 99', () {
      shop.addToCart(shop.menu.first, 0);
      expect(shop.cart, isEmpty);
      shop.addToCart(shop.menu.first, 150);
      expect(shop.totalItems, 99);
    });

    test('a failed save is reported on the errors stream', () async {
      final errors = <String>[];
      shop.errors.listen(errors.add);
      repo.offline = true;
      shop.addToCart(shop.menu.first, 1);
      await shop.pendingWrites;
      await Future<void>.delayed(Duration.zero);
      expect(errors, ['Offline']);
    });
  });

  group('voucher & checkout', () {
    test('voucher discount is previewed and sent with the order', () async {
      shop.addToCart(shop.menu.first, 2); // 90.000
      expect(await shop.redeemPromo(), isNull);
      expect(shop.discount, 28800);
      expect(shop.totalPrice, 90000 - 28800 + 10000);

      final order = await shop.placeOrder(details);
      expect(order.total, 71200);
      expect(order.status, OrderStatus.processing);
      expect(shop.cart, isEmpty);
      expect(shop.promoApplied, isFalse);
      expect(repo.cart, isEmpty);
    });

    test('voucher can only be used once per user', () async {
      shop.addToCart(shop.menu.first, 1);
      await shop.redeemPromo();
      await shop.placeOrder(details);

      expect(await shop.redeemPromo(), 'You have already used this voucher');
      expect(shop.promoApplied, isFalse);
    });

    test('online payment orders wait for payment', () async {
      shop.addToCart(shop.menu.first, 1);
      final order = await shop.placeOrder(const CheckoutDetails(
        name: 'Budi',
        phone: '081234567890',
        address: 'Jl. Sudirman No. 1, Jakarta',
        notes: '',
        paymentMethod: PaymentMethod.midtrans,
      ));
      expect(order.needsPayment, isTrue);
      expect(await shop.createPayment(order), contains(order.id));
    });

    test('empty cart cannot be ordered', () {
      expect(() => shop.placeOrder(details), throwsA(isA<ShopException>()));
    });
  });

  test('favorites toggle and sync', () async {
    final food = shop.menu[1];
    shop.toggleFavorite(food);
    expect(shop.isFavorite(food), isTrue);
    await shop.pendingWrites;
    expect(repo.favoriteIds, {'tuna'});
    shop.toggleFavorite(food);
    await shop.pendingWrites;
    expect(repo.favoriteIds, isEmpty);
  });

  test('search is case-insensitive', () {
    expect(shop.search('TUNA').map((f) => f.name), ['Tuna']);
    expect(shop.search('xyz'), isEmpty);
  });

  test('Order.fromMap parses a Supabase row', () {
    final order = Order.fromMap({
      'id': 'abcdef12-0000',
      'created_at': '2026-12-04T10:00:00Z',
      'status': 'pending_payment',
      'payment_method': 'midtrans',
      'subtotal': 100000,
      'discount': 0,
      'shipping_fee': 10000,
      'total': 110000,
      'address': 'Jl. Test',
      'order_items': [
        {'name': 'Tuna', 'price': 50000, 'quantity': 2},
      ],
    });
    expect(order.shortCode, '#ABCDEF');
    expect(order.needsPayment, isTrue);
    expect(order.lines.single.quantity, 2);
  });

  test('formatRupiah', () {
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(45000), 'Rp 45.000');
    expect(formatRupiah(1234567), 'Rp 1.234.567');
    expect(formatRupiah(-14400), '-Rp 14.400');
  });
}
