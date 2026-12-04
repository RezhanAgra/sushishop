import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sushishop/Front-end/config.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/pages/auth_gate.dart';
import 'package:sushishop/Front-end/pages/cart_page.dart';
import 'package:sushishop/Front-end/pages/favorites_page.dart';
import 'package:sushishop/Front-end/pages/intro_pages.dart';
import 'package:sushishop/Front-end/pages/orders_page.dart';
import 'package:sushishop/Front-end/pages/account_page.dart';
import 'package:sushishop/Front-end/services/shop_repository.dart';

/// Lets non-widget code (e.g. background sync errors) show snackbars.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!AppConfig.isConfigured) {
    runApp(const _ConfigMissingApp());
    return;
  }

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) =>
          Shop(SupabaseShopRepository(Supabase.instance.client)),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tokyo Sushi',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: const IntroPages(),
      routes: {
        '/intro_pages': (context) => const IntroPages(),
        '/home': (context) => const AuthGate(),
        '/cart_page': (context) => const CartPage(),
        '/favorites_page': (context) => const FavoritesPage(),
        '/orders_page': (context) => const OrdersPage(),
        '/account_page': (context) => const AccountPage(),
      },
    );
  }
}

/// Shown instead of crashing when the app was built without backend keys.
class _ConfigMissingApp extends StatelessWidget {
  const _ConfigMissingApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Backend is not configured.\n\n'
              'Run with:\nflutter run --dart-define-from-file=env.json\n\n'
              'See README.md.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
