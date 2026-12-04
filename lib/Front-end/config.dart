/// Backend settings, passed at build time so no keys live in the source:
///
///   flutter run --dart-define-from-file=env.json
///
/// See env.example.json. The publishable key is safe to ship in the app; access is
/// controlled by row-level security in the database. Never put the Supabase
/// secret (service-role) key or the Midtrans server key here.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Where Supabase sends users back after email confirmation / password
  /// reset. Must also be listed under Auth > URL Configuration.
  static const authRedirectUrl = 'id.tokyosushi.app://login-callback';

  /// Public URL of the privacy policy (required by the stores).
  static const privacyPolicyUrl = String.fromEnvironment('PRIVACY_POLICY_URL');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
