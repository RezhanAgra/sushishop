import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sushishop/Front-end/models/order.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/services/payment_launcher.dart';
import 'package:sushishop/Front-end/services/shop_repository.dart';
import 'package:sushishop/Front-end/theme/colors.dart';
import 'package:sushishop/Front-end/utils/format.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> with WidgetsBindingObserver {
  late Future<List<Order>> _orders;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _orders = context.read<Shop>().fetchOrders();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Refresh when the user comes back from the payment page in the browser.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final future = context.read<Shop>().fetchOrders();
    setState(() => _orders = future);
    await future.catchError((_) => <Order>[]);
  }

  Color _statusColor(OrderStatus status) => switch (status) {
        OrderStatus.pendingPayment => Colors.orange,
        OrderStatus.processing || OrderStatus.delivering => Colors.blue,
        OrderStatus.completed => Colors.green,
        OrderStatus.cancelled => Colors.grey,
      };

  String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  Widget _orderCard(Order order) {
    final shop = context.read<Shop>();
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.shortCode,
                  style: GoogleFonts.dmSerifDisplay(fontSize: 18)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(order.status).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    color: _statusColor(order.status),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(_date(order.createdAt),
              style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 10),
          for (final line in order.lines)
            Text('${line.quantity}x ${line.name}'),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.paymentMethod == PaymentMethod.cod
                  ? 'Cash on Delivery'
                  : 'Online payment'),
              Text(formatRupiah(order.total),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          if (order.needsPayment) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: primaryColor),
                onPressed: () => openPayment(
                    shop, order, ScaffoldMessenger.of(context)),
                child: const Text('Pay now'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.grey[900],
        title:
            Text('My Orders', style: GoogleFonts.dmSerifDisplay(fontSize: 24)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Order>>(
          future: _orders,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final String? message = snapshot.hasError
                ? (snapshot.error is ShopException
                    ? (snapshot.error as ShopException).message
                    : 'Could not load orders')
                : (snapshot.data!.isEmpty ? 'No orders yet' : null);
            if (message != null) {
              // ListView so pull-to-refresh still works.
              return ListView(children: [
                const SizedBox(height: 200),
                Center(
                  child: Text(message,
                      style: TextStyle(color: Colors.grey[700], fontSize: 16)),
                ),
              ]);
            }
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              children: snapshot.data!.map(_orderCard).toList(),
            );
          },
        ),
      ),
    );
  }
}
