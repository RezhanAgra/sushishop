import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sushishop/Front-end/components/button.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/theme/colors.dart';
import 'package:sushishop/Front-end/utils/format.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[200])),
        Text(value, style: TextStyle(color: Colors.grey[200])),
      ],
    );
  }

  void _checkout(BuildContext context, Shop shop) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order placed!'),
        content: Text(
          'Total: ${formatRupiah(shop.totalPrice)}\n\n'
          'Payment & delivery are not available yet.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              shop.clearCart();
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<Shop>();
    final cart = shop.cart;

    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('My Cart', style: GoogleFonts.dmSerifDisplay(fontSize: 24)),
      ),
      body: cart.isEmpty
          ? Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(color: Colors.grey[200], fontSize: 16),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: secondaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Image.asset(item.food.imagePath, height: 50),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.food.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(item.subtotal),
                                    style: TextStyle(color: Colors.grey[200]),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove, color: Colors.white),
                              onPressed: () => shop.decreaseQuantity(item.food),
                            ),
                            Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.white),
                              onPressed: () => shop.increaseQuantity(item.food),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.white),
                              onPressed: () => shop.removeFromCart(item.food),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(25, 10, 25, 20),
                    child: Column(
                      children: [
                        if (shop.promoApplied) ...[
                          _summaryRow('Subtotal', formatRupiah(shop.subtotalPrice)),
                          const SizedBox(height: 6),
                          _summaryRow(
                            'Promo ${Shop.promoPercent.round()}%',
                            formatRupiah(-shop.discount),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              formatRupiah(shop.totalPrice),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Mybutton(
                          text: 'Checkout',
                          onTap: () => _checkout(context, shop),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
