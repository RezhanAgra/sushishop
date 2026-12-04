# Tokyo Sushi

A Flutter app for ordering Japanese food: browse the menu, keep a cart and favorites synced across devices, apply a voucher, and check out with Cash on Delivery or online payment (Midtrans: QRIS, e-wallets, bank transfer).

- **App:** Flutter (Android, iOS), package `id.tokyosushi.app`
- **Backend:** [Supabase](https://supabase.com): Postgres, Auth, Edge Functions
- **Payments:** [Midtrans Snap](https://midtrans.com)

All prices, discounts and totals are computed in the database (`place_order`), so a modified app cannot change what a customer pays.

## Project layout

```
lib/
  main.dart                     app entry, routes
  Front-end/
    config.dart                 backend settings (from --dart-define)
    models/                     Food, Order, Shop (app state)
    services/shop_repository.dart  all Supabase calls
    pages/                      intro, login, menu, details, cart, checkout, orders, account
    components/                 reusable widgets & animations
supabase/
  migrations/                   database schema, security rules, functions
  seed.sql                      starting menu, shipping fee, TOKYO32 voucher
  functions/                    Midtrans edge functions
docs/privacy-policy.md          privacy policy (host it publicly)
```

## 1. Set up Supabase (once)

1. Create a project at https://supabase.com/dashboard.
2. Install the CLI (`brew install supabase/tap/supabase`), then from this folder:
   ```sh
   supabase login
   supabase link --project-ref <your-project-ref>
   supabase db push                      # creates tables, security rules and functions
   ```
3. Load the starting data: open **SQL Editor** in the dashboard and run `supabase/seed.sql`.
4. **Authentication → URL Configuration**: add `id.tokyosushi.app://login-callback` to *Redirect URLs*.
5. **Authentication → Providers → Email**: keep *Confirm email* on for production.

### Change the menu, prices or shipping fee

Edit the `menu_items` and `app_settings` tables in **Table Editor**; the app picks up changes on next launch. For a new dish, put an `https://` image URL (e.g. from Supabase Storage) in `image_path`.

### Vouchers

Add rows to `vouchers` (`code` in UPPERCASE, `percent`, optional `valid_until`). Each user can use each voucher once. The home banner uses `TOKYO32` (see `Shop.bannerVoucherCode`).

### Order status

Orders arrive in the `orders` table. Update `status` as you work on them: `processing` → `delivering` → `completed` (or `cancelled`). Customers see it in **My Orders**.

## 2. Set up Midtrans

1. Create an account at https://dashboard.midtrans.com (start in **Sandbox**).
2. Copy the **Server Key** (Settings → Access Keys) and store it as a Supabase secret, never in the app:
   ```sh
   supabase secrets set MIDTRANS_SERVER_KEY=SB-Mid-server-xxxx MIDTRANS_IS_PRODUCTION=false
   supabase functions deploy midtrans-create-transaction
   supabase functions deploy midtrans-webhook --no-verify-jwt
   ```
3. In Midtrans **Settings → Payment → Notification URL**, set:
   `https://<your-project-ref>.supabase.co/functions/v1/midtrans-webhook`
4. When going live, switch to the production server key and `MIDTRANS_IS_PRODUCTION=true`.

## 3. Run the app

```sh
cp env.example.json env.json   # fill in your project URL and publishable key
flutter pub get
flutter run --dart-define-from-file=env.json
```

The URL and publishable key are under **Project Settings → API Keys**. `env.json` is git-ignored. Without it, the app shows a "Backend is not configured" screen.

Tests (no backend needed):

```sh
flutter test
```

## 4. Release build (Google Play)

1. Create an upload key once and **back it up**; losing it means you cannot update the app:
   ```sh
   keytool -genkey -v -keystore ~/tokyo-sushi-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (git-ignored):
   ```properties
   storeFile=/Users/<you>/tokyo-sushi-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```
3. Bump `version:` in `pubspec.yaml` (e.g. `1.0.1+2`) for each upload, then:
   ```sh
   flutter build appbundle --dart-define-from-file=env.json
   ```
   Upload `build/app/outputs/bundle/release/app-release.aab` in Play Console.

Without `key.properties` the release build is signed with the debug key; Play Console rejects that.

### Store checklist

- [ ] Fill in the placeholders in `docs/privacy-policy.md`, host it at a public URL, and set `PRIVACY_POLICY_URL` in `env.json`
- [ ] Play Console: privacy policy URL, Data safety form (email, name, phone, address, order history; payment handled by Midtrans), content rating
- [ ] Play Console: account deletion URL or in-app path (*Account → Delete account*)
- [ ] Screenshots, feature graphic, store description
- [ ] Run a closed test track before going public

## Regenerating icons and splash

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
Settings are at the bottom of `pubspec.yaml`.
