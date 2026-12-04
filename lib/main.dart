import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/pages/cart_page.dart';
import 'package:sushishop/Front-end/pages/favorites_page.dart';
import 'package:sushishop/Front-end/pages/intro_pages.dart';
import 'package:sushishop/Front-end/pages/menu_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ChangeNotifierProvider(
      create: (context) => Shop(prefs),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const IntroPages(),
      routes: {
        '/intro_pages': (context) => const IntroPages(),
        '/menu_page': (context) => const MenuPage(),
        '/cart_page': (context) => const CartPage(),
        '/favorites_page': (context) => const FavoritesPage(),
      },
    );
  }
}
