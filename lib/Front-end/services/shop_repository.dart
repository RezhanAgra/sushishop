import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sushishop/Front-end/models/food.dart';
import 'package:sushishop/Front-end/models/order.dart';

/// A failure with a message that can be shown to the customer as-is.
class ShopException implements Exception {
  final String message;
  const ShopException(this.message);

  @override
  String toString() => message;
}

/// Everything the app needs from the backend. The app talks only to this
/// interface, so tests can swap in a fake.
abstract class ShopRepository {
  Future<List<Food>> fetchMenu();
  Future<int> fetchShippingFee();

  /// Food id -> quantity.
  Future<Map<String, int>> fetchCart();

  /// Sets an item's quantity; 0 removes it.
  Future<void> setCartQuantity(String foodId, int quantity);

  Future<Set<String>> fetchFavorites();
  Future<void> setFavorite(String foodId, bool isFavorite);

  /// Returns the discount percent, or throws [ShopException].
  Future<int> checkVoucher(String code);

  Future<Order> placeOrder({
    required Map<String, int> items,
    required CheckoutDetails details,
    String? voucherCode,
  });

  /// Returns the Midtrans payment page URL for an order.
  Future<String> createPayment(String orderId);

  Future<List<Order>> fetchOrders();

  Future<void> deleteAccount();
}

class SupabaseShopRepository implements ShopRepository {
  final SupabaseClient _client;

  SupabaseShopRepository(this._client);

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw const ShopException('Please sign in first');
    return user.id;
  }

  /// Runs [action] and turns backend errors into readable [ShopException]s.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ShopException {
      rethrow;
    } on PostgrestException catch (e) {
      // Messages raised by our SQL functions are written for customers.
      throw ShopException(e.message);
    } on FunctionException catch (e) {
      final details = e.details;
      throw ShopException(
        details is Map && details['error'] is String
            ? details['error'] as String
            : 'Something went wrong, please try again',
      );
    } on AuthException catch (e) {
      throw ShopException(e.message);
    } catch (_) {
      throw const ShopException(
        'Could not reach the server. Check your connection and try again.',
      );
    }
  }

  @override
  Future<List<Food>> fetchMenu() => _guard(() async {
        final rows = await _client
            .from('menu_items')
            .select()
            .eq('is_available', true)
            .order('sort_order');
        return rows.map(Food.fromMap).toList();
      });

  @override
  Future<int> fetchShippingFee() => _guard(() async {
        final row = await _client
            .from('app_settings')
            .select('shipping_fee')
            .eq('id', 1)
            .maybeSingle();
        return (row?['shipping_fee'] as num?)?.toInt() ?? 0;
      });

  @override
  Future<Map<String, int>> fetchCart() => _guard(() async {
        final rows = await _client
            .from('cart_items')
            .select('menu_item_id, quantity')
            .eq('user_id', _userId);
        return {
          for (final r in rows)
            r['menu_item_id'] as String: (r['quantity'] as num).toInt(),
        };
      });

  @override
  Future<void> setCartQuantity(String foodId, int quantity) => _guard(() async {
        if (quantity <= 0) {
          await _client
              .from('cart_items')
              .delete()
              .eq('user_id', _userId)
              .eq('menu_item_id', foodId);
        } else {
          await _client.from('cart_items').upsert({
            'user_id': _userId,
            'menu_item_id': foodId,
            'quantity': quantity,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          });
        }
      });

  @override
  Future<Set<String>> fetchFavorites() => _guard(() async {
        final rows = await _client
            .from('favorites')
            .select('menu_item_id')
            .eq('user_id', _userId);
        return {for (final r in rows) r['menu_item_id'] as String};
      });

  @override
  Future<void> setFavorite(String foodId, bool isFavorite) => _guard(() async {
        if (isFavorite) {
          await _client
              .from('favorites')
              .upsert({'user_id': _userId, 'menu_item_id': foodId});
        } else {
          await _client
              .from('favorites')
              .delete()
              .eq('user_id', _userId)
              .eq('menu_item_id', foodId);
        }
      });

  @override
  Future<int> checkVoucher(String code) => _guard(() async {
        final percent =
            await _client.rpc('check_voucher', params: {'p_code': code});
        return (percent as num).toInt();
      });

  @override
  Future<Order> placeOrder({
    required Map<String, int> items,
    required CheckoutDetails details,
    String? voucherCode,
  }) =>
      _guard(() async {
        final row = await _client.rpc('place_order', params: {
          'p_items': [
            for (final e in items.entries) {'id': e.key, 'quantity': e.value},
          ],
          'p_customer_name': details.name,
          'p_phone': details.phone,
          'p_address': details.address,
          'p_notes': details.notes,
          'p_payment_method': details.paymentMethod.value,
          'p_voucher_code': voucherCode,
        });
        return Order.fromMap(Map<String, dynamic>.from(row as Map));
      });

  @override
  Future<String> createPayment(String orderId) => _guard(() async {
        final res = await _client.functions.invoke(
          'midtrans-create-transaction',
          body: {'order_id': orderId},
        );
        final url = (res.data as Map?)?['redirect_url'];
        if (url is! String) {
          throw const ShopException('Could not start payment');
        }
        return url;
      });

  @override
  Future<List<Order>> fetchOrders() => _guard(() async {
        final rows = await _client
            .from('orders')
            .select('*, order_items(name, price, quantity)')
            .order('created_at', ascending: false)
            .limit(50);
        return rows.map(Order.fromMap).toList();
      });

  @override
  Future<void> deleteAccount() => _guard(() async {
        await _client.rpc('delete_my_account');
        await _client.auth.signOut();
      });
}
