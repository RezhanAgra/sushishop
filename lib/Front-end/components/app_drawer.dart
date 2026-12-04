import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/theme/colors.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  Widget _item(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: () {
        Navigator.pop(context); // close the drawer first
        onTap();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: primaryColor,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(25),
              child: Text(
                'TOKYO SUSHI',
                style: GoogleFonts.dmSerifDisplay(fontSize: 28, color: Colors.white),
              ),
            ),
            _item(context, Icons.restaurant_menu, 'Menu', () {}),
            _item(context, Icons.shopping_cart, 'Cart',
                () => Navigator.pushNamed(context, '/cart_page')),
            _item(context, Icons.favorite, 'Favorites',
                () => Navigator.pushNamed(context, '/favorites_page')),
            _item(context, Icons.receipt_long, 'My Orders',
                () => Navigator.pushNamed(context, '/orders_page')),
            _item(context, Icons.info_outline, 'About', () {
              showAboutDialog(
                context: context,
                applicationName: 'Tokyo Sushi',
                applicationVersion: '1.0.0',
                children: const [
                  Text('Order authentic Japanese sushi from anywhere, anytime.'),
                ],
              );
            }),
            const Spacer(),
            _item(context, Icons.person, 'Account',
                () => Navigator.pushNamed(context, '/account_page')),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
