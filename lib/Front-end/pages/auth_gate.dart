import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/pages/login_page.dart';
import 'package:sushishop/Front-end/pages/menu_page.dart';

/// Shows the login page when signed out and the menu when signed in, and
/// loads or clears the user's data when that changes.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final StreamSubscription<AuthState> _authSub;
  late final StreamSubscription<String> _errorSub;
  String? _userId;

  @override
  void initState() {
    super.initState();
    final auth = Supabase.instance.client.auth;
    _onUser(auth.currentUser?.id);
    _authSub = auth.onAuthStateChange.listen((state) {
      _onUser(state.session?.user.id);
    });
    _errorSub = context.read<Shop>().errors.listen((message) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    });
  }

  void _onUser(String? userId) {
    if (userId == _userId) return;
    final shop = context.read<Shop>();
    setState(() => _userId = userId);
    if (userId == null) {
      shop.reset();
    } else {
      shop.load();
    }
  }

  @override
  void dispose() {
    _authSub.cancel();
    _errorSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _userId == null ? const LoginPage() : const MenuPage();
  }
}
