import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sushishop/Front-end/components/button.dart';
import 'package:sushishop/Front-end/models/order.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/services/payment_launcher.dart';
import 'package:sushishop/Front-end/services/shop_repository.dart';
import 'package:sushishop/Front-end/theme/colors.dart';
import 'package:sushishop/Front-end/utils/format.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  PaymentMethod _payment = PaymentMethod.cod;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final shop = context.read<Shop>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final order = await shop.placeOrder(CheckoutDetails(
        name: _name.text,
        phone: _phone.text,
        address: _address.text,
        notes: _notes.text,
        paymentMethod: _payment,
      ));

      if (order.needsPayment) {
        await openPayment(shop, order, messenger);
      } else {
        messenger.showSnackBar(SnackBar(
          content: Text('Order ${order.shortCode} placed! Pay '
              '${formatRupiah(order.total)} on delivery.'),
        ));
      }
      // Replace cart + checkout with the order history.
      navigator.popUntil((route) => route.isFirst);
      navigator.pushNamed('/orders_page');
    } on ShopException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      );

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      color: Colors.grey[900],
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 18 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<Shop>();

    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.grey[900],
        title: Text('Checkout', style: GoogleFonts.dmSerifDisplay(fontSize: 24)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(25),
          children: [
            Text('Delivery details',
                style: GoogleFonts.dmSerifDisplay(fontSize: 20)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: _decoration('Full name'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: _decoration('Phone / WhatsApp'),
              validator: (v) =>
                  RegExp(r'^\+?[0-9 -]{8,16}$').hasMatch((v ?? '').trim())
                      ? null
                      : 'Enter a valid phone number',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 3,
              autofillHints: const [AutofillHints.fullStreetAddress],
              decoration: _decoration('Full address'),
              validator: (v) => (v ?? '').trim().length < 10
                  ? 'Please enter a complete address'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: _decoration('Notes for the driver (optional)'),
            ),
            const SizedBox(height: 25),
            Text('Payment', style: GoogleFonts.dmSerifDisplay(fontSize: 20)),
            RadioGroup<PaymentMethod>(
              groupValue: _payment,
              onChanged: (v) => setState(() => _payment = v!),
              child: Column(
                children: [
                  for (final method in PaymentMethod.values)
                    RadioListTile<PaymentMethod>(
                      value: method,
                      title: Text(method.label),
                      activeColor: primaryColor,
                      contentPadding: EdgeInsets.zero,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  for (final item in shop.cart)
                    _row('${item.quantity}x ${item.food.name}',
                        formatRupiah(item.subtotal)),
                  const Divider(),
                  _row('Subtotal', formatRupiah(shop.subtotalPrice)),
                  if (shop.promoApplied)
                    _row('Promo ${shop.voucherCode}',
                        formatRupiah(-shop.discount)),
                  _row('Delivery', formatRupiah(shop.shippingFee)),
                  const Divider(),
                  _row('Total', formatRupiah(shop.totalPrice), bold: true),
                ],
              ),
            ),
            const SizedBox(height: 25),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : Mybutton(
                    text: _payment == PaymentMethod.cod
                        ? 'Place Order'
                        : 'Continue to Payment',
                    onTap: shop.cart.isEmpty ? null : _placeOrder,
                  ),
          ],
        ),
      ),
    );
  }
}
