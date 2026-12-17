# Thai Cow Passport (CowD)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-%5E3.5.0-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-00A8E8)](https://riverpod.dev/)
[![GoRouter](https://img.shields.io/badge/Routing-GoRouter-42A5F5)](https://pub.dev/packages/go_router)
[![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com/)
[![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)

**Thai Cow Passport (CowD)** is a cross-platform digital livestock traceability, health management, and marketplace application built with **Flutter**, **Riverpod**, and **Supabase (PostgreSQL)** as a Senior Capstone Project at **Mahidol University**. It connects with the companion Python AI cattle identification API ([spcow-identification](https://github.com/pktnnnnnn/spcow-identification)) to replace fragmented paper cattle records with verifiable digital passports.

## Demo & Screenshots

<table>
  <tr>
    <td align="center">
      <img src="docs/demos/cow-face-recognition.gif" width="140" alt="AI Cattle Face Recognition Demo" /><br />
      <sub><b>AI Face Scan Demo</b></sub>
    </td>
    <td align="center">
      <img src="docs/demos/add-cow-activity-log.gif" width="140" alt="3-Step Activity Logging Wizard Demo" /><br />
      <sub><b>Activity Wizard Demo</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/my-cattle-list.jpg" width="140" alt="My Cattle Inventory Screen" /><br />
      <sub><b>My Cattle Inventory</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/cow-passport-detail.jpg" width="140" alt="Cow Digital Passport Screen" /><br />
      <sub><b>Digital Cow Passport</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/cattle-marketplace.jpg" width="140" alt="Cattle Marketplace Screen" /><br />
      <sub><b>Cattle Marketplace</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/purchase-offers.jpg" width="140" alt="Purchase Offers Screen" /><br />
      <sub><b>Purchase Offers</b></sub>
    </td>
  </tr>
</table>

## Key Features

- **Digital Cattle Passports & Offline-Cached Inventory**: Full CRUD cattle registration and editing with on-device image compression (`flutter_image_compress`), `SharedPreferences` local list caching, multi-criteria filtering, and tabbed passport profiles (General Info, Health Preview, Offspring Pedigree, Activity Timeline).
- **AI Cattle Face Recognition**: On-device camera capture (`camera`) integrated with the companion `spcow-identification` API via `CowVerificationService` using majority-vote facial matching against stored passport photos.
- **QR Passport Generation & Public Scanning**: Exportable QR code cattle passports (`qr_flutter`, `screenshot`, `image_gallery_saver_plus`) and live QR scanning (`mobile_scanner`) routing directly to read-only public profiles (`/cow-detail/:id`).
- **Activity & Vaccination Wizard + Reminders**: Guided 3-step `AddActivityWizard`, calendar scheduling (`table_calendar`), vaccine tracking, timezone-aware scheduled local notifications (`flutter_local_notifications`, `timezone`), and an in-app Farm Alert Notification Center.
- **Livestock Marketplace & Ownership Transfers**: Searchable cattle marketplace (`BuyScreen`), buyer/seller purchase offers (`OfferScreen`) with live unread badge tracking (`offer_badge_provider`), and ownership transfer workflows.
- **GPS Farm Mapping & Offline Thai Address Picker**: Adaptive map picker (`google_maps_flutter` with `flutter_map` + `latlong2` fallback via `google_api_availability`), GPS geocoding (`geolocator`, `geocoding`), and offline Thai province/district/subdistrict cascading selectors (`assets/data/thai_*.json`).
- **Role-Based Auth & DLD Farmer Verification**: Supabase Auth (login, role-based signup, deep-linked password recovery `cowd://reset-password`) and privacy-preserving SHA-256 hashed Citizen ID verification against Thailand's Department of Livestock Development (DLD) API.

## Tech Stack & Architecture

| Layer | Technology |
| --- | --- |
| **Framework** | Flutter (Dart SDK `^3.5.0`) |
| **State Management** | **Riverpod** (`flutter_riverpod` — `Provider`, `FutureProvider`, `StreamProvider`, `ChangeNotifierProvider`) |
| **Navigation** | **GoRouter** (`go_router` — 4-tab `StatefulShellRoute.indexedStack`, auth & recovery redirect guards, public QR route `/cow-detail/:id`) |
| **Backend & Database** | **Supabase** (`supabase_flutter` — PostgreSQL, Auth, Storage), **Firebase Core** (Hosting config) |
| **External APIs** | Companion AI Cow Identification API (`spcow-identification`), Thai DLD Farmer Verification API |
| **UI, Maps & Hardware** | `flutter_screenutil`, `google_fonts`, `shimmer`, `table_calendar`, `dropdown_search`, `camera`, `mobile_scanner`, `qr_flutter`, `flutter_image_compress`, `google_maps_flutter`, `flutter_map`, `geolocator`, `flutter_local_notifications`, `permission_handler`, `shared_preferences` |

### Layered Clean / MVVM Architecture

```text
lib/
├── core/
│   ├── constants/              # Domain constants (breeds, animal metadata)
│   └── utils/                  # Status helpers & image compression utilities
├── features/
│   └── address/                # Offline Thai province/district/tambon models, datasource & picker
├── routes/
│   └── app_router.dart         # GoRouter config, auth/recovery guards & 4-tab ShellRoute
├── services/
│   ├── auth/                   # AuthService & Riverpod auth/session providers
│   ├── cow_management/         # Cow list, detail, AI face verification, activities, vaccines & models
│   ├── farm/                   # Farm CRUD service & FarmModel
│   ├── notification/           # Farm alerts & scheduled local notification service
│   ├── offer/                  # Marketplace purchase offer badge state provider
│   └── profile/                # UserModel & SHA-256 DLD farmer verification service
├── ui/
│   ├── screens/                # Auth, cattle list/detail/form, activity wizard, marketplace, offers, map, QR scanner
│   ├── theme/                  # Centralized AppTheme styling
│   └── widgets/                # Reusable UI primitives, adaptive maps, camera & shimmer widgets
├── firebase_options.dart       # Generated locally by FlutterFire CLI (gitignored)
├── supabase_config.dart        # Compile-time config via --dart-define-from-file
└── main.dart                   # Supabase, notification & Thai address initialization + ProviderScope
```

> Root config template: `env.example.json` (copy to gitignored `env.json` for local runs).

## How to Run

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.5.0`)
- A [Supabase](https://supabase.com/) project (PostgreSQL tables, Auth, and Storage bucket)
- A Google Maps API Key (for Android/iOS farm location picking)
- Optional: [spcow-identification](https://github.com/pktnnnnnn/spcow-identification) running for AI face verification

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/pktnnnnnn/cow_passport.git
   cd cow_passport
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Environment Variables (`env.json`)**
   Copy the example config file and fill in your Supabase project credentials and AI API endpoint:
   ```bash
   cp env.example.json env.json
   ```
   Update `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_BUCKET_NAME`, and `COW_VERIFY_API_URL` in `env.json` (ignored by Git).

4. **Configure Google Maps API Key**
   - **Android**: Add your key to `android/local.properties` (already gitignored):
     ```properties
     MAPS_API_KEY=your_google_maps_api_key
     ```
     Gradle automatically injects `MAPS_API_KEY` into `AndroidManifest.xml` via `manifestPlaceholders`.
   - **iOS**: Replace the placeholder key in `ios/Runner/AppDelegate.swift` with your iOS Google Maps API key (keep secrets out of commits).

5. **Configure Firebase (optional, if using Firebase Hosting/services)**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

6. **Run the application**
   ```bash
   flutter run --dart-define-from-file=env.json
   ```

## Security & Configuration Notes

- **Compile-Time Env Injection**: `SupabaseConfig` reads values via `String.fromEnvironment` using `--dart-define-from-file=env.json`. Local `env.json` and `env.*.json` files are excluded in `.gitignore`, while `env.example.json` provides a safe team template.
- **Ignored Configs**: `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `android/local.properties`, `.env*`, and signing keystores are excluded in `.gitignore`.
- **Android Maps Key**: Loaded from `android/local.properties` via Gradle `manifestPlaceholders` rather than hardcoded in `AndroidManifest.xml`.
- **DLD Verification Privacy**: Citizen IDs are hashed with SHA-256 before checking or storing duplicate-prevention records in Supabase (`verified_citizen_ids`), and raw Citizen IDs are omitted from application logs.
