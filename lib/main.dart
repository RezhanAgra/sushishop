import 'package:material_ui/material_ui.dart';
import 'package:sushishop/Front-end/pages/intro_pages.dart';
import 'package:sushishop/Front-end/pages/menu_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:IntroPages(),
      routes: {
        '/intro_pages': (context) => const IntroPages(),
        '/menu_page': (context) => const MenuPage(),
      }
    );
  }
}