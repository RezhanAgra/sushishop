import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/models/order.dart';
import 'package:sushishop/Front-end/services/shop_repository.dart';

const testMenu = [
  Food(
    id: 'salmon-sushi',
    name: 'Salmon Sushi',
    rating: 4.9,
    price: 45000,
    imagePath: 'lib/Front-end/images/salmon_sushi.png',
    description: 'Salmon',
  ),
  Food(
    id: 'tuna',
    name: 'Tuna',
    rating: 4.8,
    price: 50000,
    imagePath: 'lib/Front-end/images/tuna.png',
    description: 'Tuna',
  ),
];

/// In-memory stand-in for Supabase that mimics the server rules
/// (voucher once per user, cart cleared after an order).
class FakeShopRepository implements ShopRepository {
  List<Food> menu = List.of(testMenu);
  int shippingFee = 10000;
  final Map<String, int> cart = {};
  final Set<String> favoriteIds = {};
  final Set<String> usedVouchers = {};
  final List<Order> orders = [];
  bool offline = false;
  int writes = 0;

  void _checkOnline() {
    if (offline) throw const ShopException('Offline');
  }

  @override
  Future<List<Food>> fetchMenu() async {
    _checkOnline();
    return menu;
  }

  @override
  Future<int> fetchShippingFee() async => shippingFee;

  @override
  Future<Map<String, int>> fetchCart() async => Map.of(cart);

  @override
  Future<void> setCartQuantity(String foodId, int quantity) async {
    _checkOnline();
    writes++;
    if (quantity <= 0) {
      cart.remove(foodId);
    } else {
      cart[foodId] = quantity;
    }
  }

  @override
  Future<Set<String>> fetchFavorites() async => Set.of(favoriteIds);

  @override
  Future<void> setFavorite(String foodId, bool isFavorite) async {
    _checkOnline();
    isFavorite ? favoriteIds.add(foodId) : favoriteIds.remove(foodId);
  }

  @override
  Future<int> checkVoucher(String code) async {
    if (code != 'TOKYO32') throw const ShopException('Voucher is invalid');
    if (usedVouchers.contains(code)) {
      throw const ShopException('You have already used this voucher');
    }
    return 32;
  }

  @override
  Future<Order> placeOrder({
    required Map<String, int> items,
    required CheckoutDetails details,
    String? voucherCode,
  }) async {
    _checkOnline();
    final byId = {for (final f in menu) f.id: f};
    final subtotal = items.entries
        .fold<int>(0, (s, e) => s + byId[e.key]!.price * e.value);
    var discount = 0;
    if (voucherCode != null) {
      discount = (subtotal * await checkVoucher(voucherCode) / 100).round();
      usedVouchers.add(voucherCode);
    }
    final order = Order(
      id: 'order${orders.length}00000',
      createdAt: DateTime(2026, 12, 4),
      status: details.paymentMethod == PaymentMethod.cod
          ? OrderStatus.processing
          : OrderStatus.pendingPayment,
      paymentMethod: details.paymentMethod,
      subtotal: subtotal,
      discount: discount,
      shippingFee: shippingFee,
      total: subtotal - discount + shippingFee,
      address: details.address,
    );
    orders.add(order);
    cart.clear();
    return order;
  }

  @override
  Future<String> createPayment(String orderId) async =>
      'https://example.com/pay/$orderId';

  @override
  Future<List<Order>> fetchOrders() async => orders.reversed.toList();

  @override
  Future<void> deleteAccount() async {
    cart.clear();
    favoriteIds.clear();
  }
}
