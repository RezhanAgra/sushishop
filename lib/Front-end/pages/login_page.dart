import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sushishop/Front-end/components/button.dart';
import 'package:sushishop/Front-end/config.dart';
import 'package:sushishop/Front-end/theme/colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isSignUp = false;
  bool _busy = false;

  GoTrueClient get _auth => Supabase.instance.client.auth;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (_isSignUp) {
        final res = await _auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          emailRedirectTo: AppConfig.authRedirectUrl,
        );
        // With email confirmation on, there is no session until confirmed.
        if (res.session == null) {
          _show('Check your email to confirm your account, then sign in.');
          setState(() => _isSignUp = false);
        }
      } else {
        await _auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      // AuthGate switches to the menu when the session appears.
    } on AuthException catch (e) {
      _show(e.message);
    } catch (_) {
      _show('Could not reach the server. Check your connection.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _show('Enter your email first, then tap "Forgot password".');
      return;
    }
    try {
      await _auth.resetPasswordForEmail(
        email,
        redirectTo: AppConfig.authRedirectUrl,
      );
      _show('Password reset link sent to $email');
    } on AuthException catch (e) {
      _show(e.message);
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset('lib/Front-end/images/salmon_eggs.png',
                        height: 120),
                    const SizedBox(height: 20),
                    Text(
                      _isSignUp ? 'Create account' : 'Welcome back',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSerifDisplay(
                          fontSize: 32, color: Colors.white),
                    ),
                    const SizedBox(height: 30),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: _decoration('Email', Icons.email_outlined),
                      validator: (v) => v != null && v.contains('@')
                          ? null
                          : 'Enter a valid email',
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: [
                        _isSignUp
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      decoration: _decoration('Password', Icons.lock_outline),
                      validator: (v) => v != null && v.length >= 8
                          ? null
                          : 'At least 8 characters',
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    if (!_isSignUp)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _busy ? null : _resetPassword,
                          child: const Text('Forgot password?',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    const SizedBox(height: 20),
                    _busy
                        ? const Center(
                            child:
                                CircularProgressIndicator(color: Colors.white))
                        : Mybutton(
                            text: _isSignUp ? 'Sign Up' : 'Sign In',
                            onTap: _submit,
                          ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _isSignUp = !_isSignUp),
                      child: Text(
                        _isSignUp
                            ? 'Already have an account? Sign in'
                            : 'New here? Create an account',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
