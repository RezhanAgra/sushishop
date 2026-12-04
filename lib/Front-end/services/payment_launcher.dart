import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/models/order.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/services/shop_repository.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the Midtrans payment page for [order] in the browser. The order
/// status is updated by the server (webhook) once payment completes.
Future<void> openPayment(
  Shop shop,
  Order order,
  ScaffoldMessengerState messenger,
) async {
  try {
    final url = await shop.createPayment(order);
    final opened =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!opened) throw const ShopException('Could not open the payment page');
    messenger.showSnackBar(const SnackBar(
      content: Text('Complete the payment, then come back. '
          'Your order updates automatically.'),
    ));
  } on ShopException catch (e) {
    messenger.showSnackBar(SnackBar(
      content: Text('${e.message}. You can pay later from My Orders.'),
    ));
  }
}
