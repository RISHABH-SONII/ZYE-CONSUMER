<div align="center">

<img src="assets/images/logo/blackIcon.jpg" alt="ZYE Consumer" width="140" />

# ZYE Consumer

[![Flutter](https://img.shields.io/badge/Flutter-3.27.4%20(FVM)-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.5.3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![BLoC](https://img.shields.io/badge/State%20Management-BLoC-8A2BE2)](https://pub.dev/packages/flutter_bloc)
[![GoRouter](https://img.shields.io/badge/Navigation-GoRouter-009688)](https://pub.dev/packages/go_router)
[![Google Maps](https://img.shields.io/badge/Maps-Google%20Maps%20%26%20Places-4285F4?logo=googlemaps&logoColor=white)](https://pub.dev/packages/google_maps_flutter)
[![Firebase](https://img.shields.io/badge/Firebase-FCM-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![SQLite](https://img.shields.io/badge/Local%20Storage-SQLite-003B57?logo=sqlite&logoColor=white)](https://pub.dev/packages/sqflite)

A Flutter consumer mobile application for on-demand urban mobility and lifestyle services, built around cab and auto-rickshaw ride booking with real-time map tracking, fare estimation, OTP authentication, and push notifications.

</div>

---

## 💡 Overview

ZYE Consumer provides an end-to-end ride-hailing experience for passengers—from onboarding and phone/OTP verification to pickup/drop selection, vehicle & fare estimation, live driver tracking, payment method selection, and post-ride driver rating. The home dashboard also introduces upcoming **Food** and **Entertainment** verticals alongside the active **Travel** (Cab & Auto) booking experience.

---

## ✨ Key Features

- **Onboarding & Localization** — Splash flow, multi-slide onboarding, and searchable language selection (`SplashScreen`, `OnboardingScreen`, `LanguageSelectionScreen`).
- **Phone & OTP Authentication** — Mobile number login with country code picker, 6-digit OTP verification (`otp_autofill`), and new-user profile registration with emergency contact details.
- **Home & Travel Hub** — Main dashboard with bottom navigation (**Home**, **Bookings**, **Feed**, **Profile**), service cards for Travel (Cab & Auto), Food (Coming Soon), and Entertainment (Coming Soon).
- **Cab & Auto-Rickshaw Booking** —
  - Interactive Google Maps integration with current GPS location (`geolocator`) and reverse geocoding (`geocoding`).
  - Live location autocomplete via Google Places API (`google_places_flutter`, `flutter_typeahead`).
  - Route polyline rendering (`flutter_polyline_points`), vehicle type selection, and dynamic fare estimation.
  - Support for booking for yourself or another person, scheduled ride date/time selection, and ride cancellation.
- **Live Driver Assignment & Trip Tracking** — Real-time ride status polling/updates, driver-assigned bottom sheet, OTP sharing with driver, trip status screen, and driver rating dialog.
- **Payments & Bookings History** — Payment method selection screen (`PaymentMethodScreen`) and ride bookings overview (`BookingsPage`).
- **Profile & Saved Addresses** — Local SQLite-backed user profile and saved addresses management (`SavedAddressesScreen`, `AddAddressScreen`).
- **Push & Local Notifications** — Background and foreground notification handling via Firebase Cloud Messaging (`firebase_messaging`) and `flutter_local_notifications`.

---

## 🛠️ Tech Stack

| Layer / Purpose | Package / Tool |
| :--- | :--- |
| **Framework & SDK** | Flutter `3.27.4` (managed with [FVM](https://fvm.app/)), Dart `^3.5.3` |
| **State Management** | [`flutter_bloc`](https://pub.dev/packages/flutter_bloc), [`equatable`](https://pub.dev/packages/equatable) |
| **Navigation** | [`go_router`](https://pub.dev/packages/go_router) (`ShellRoute` for tabbed dashboard navigation) |
| **Maps & Location** | [`google_maps_flutter`](https://pub.dev/packages/google_maps_flutter), [`geolocator`](https://pub.dev/packages/geolocator), [`geocoding`](https://pub.dev/packages/geocoding), [`google_places_flutter`](https://pub.dev/packages/google_places_flutter), [`flutter_typeahead`](https://pub.dev/packages/flutter_typeahead), [`flutter_polyline_points`](https://pub.dev/packages/flutter_polyline_points) |
| **Networking & Utils** | [`http`](https://pub.dev/packages/http), [`fpdart`](https://pub.dev/packages/fpdart), [`intl`](https://pub.dev/packages/intl) |
| **Local Storage** | [`sqflite`](https://pub.dev/packages/sqflite), [`shared_preferences`](https://pub.dev/packages/shared_preferences), [`path`](https://pub.dev/packages/path) |
| **Firebase & Notifications** | [`firebase_core`](https://pub.dev/packages/firebase_core), [`firebase_messaging`](https://pub.dev/packages/firebase_messaging), [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) |
| **UI & Auth Helpers** | [`google_fonts`](https://pub.dev/packages/google_fonts), [`flutter_svg`](https://pub.dev/packages/flutter_svg), [`cupertino_icons`](https://pub.dev/packages/cupertino_icons), [`country_code_picker`](https://pub.dev/packages/country_code_picker), [`otp_autofill`](https://pub.dev/packages/otp_autofill), [`fluttertoast`](https://pub.dev/packages/fluttertoast) |

---

## 🏗️ Project Structure

```text
ZYE-CONSUMER/
├── .fvm/                          # FVM SDK symlink and local config
├── .fvmrc                         # Pinned Flutter version (3.27.4)
├── assets/
│   ├── images/                    # App illustrations, vehicle icons, brand images, logos
│   ├── lottie/                    # Lottie JSON animations
│   └── svg/                       # Vector logo assets
├── lib/
│   ├── core/
│   │   ├── config/                # API config, exceptions, navigation & network services
│   │   ├── constants/             # API endpoints, asset paths, GoRouter routes, strings
│   │   ├── core_data/             # Shared booking data models
│   │   ├── helpers/               # SQLite DatabaseHelper, SharedPreferences, sync & font helpers
│   │   ├── services/              # LocalNotificationService, StreamService
│   │   └── widgets/               # Reusable headers, buttons, loaders, toasts, rating dialog
│   ├── features/
│   │   ├── auth/                  # Phone login, OTP verification, account registration
│   │   ├── booking/               # Cab & Auto booking modules, driver arrival, trip status
│   │   ├── dashboard/             # Bottom navigation shell (Home, Bookings, Feed, Profile)
│   │   ├── home/                  # Home dashboard, service cards, custom painters
│   │   ├── notifications/         # In-app notifications list & BLoC
│   │   ├── onboarding/            # Splash, onboarding slides, language selection
│   │   ├── payment/               # Payment method selection & BLoC
│   │   ├── profile/               # User profile & saved addresses management
│   │   └── travel/                # Travel mode selector (Cab / Auto)
│   ├── firebase_options.dart      # Generated Firebase configuration
│   └── main.dart                  # App entry point, FCM init, MultiBlocProvider setup
├── test/                          # Widget tests
├── firebase.json                  # FlutterFire project configuration
├── pubspec.yaml                   # Dependencies and asset declarations
├── ASSETS_GUIDE.md                # Onboarding asset integration notes
└── GOOGLE_PLACES_SETUP.md         # Google Maps & Places API setup guide
```

---

## 🚀 Getting Started

### Prerequisites

- [FVM (Flutter Version Management)](https://fvm.app/) installed
- Flutter `3.27.4` (pinned in `.fvmrc`)
- Android Studio / Xcode for running on Android or iOS emulators/devices
- A Google Maps / Places API key (see [GOOGLE_PLACES_SETUP.md](GOOGLE_PLACES_SETUP.md))

### Installation & Run

1. **Clone the repository**
   ```bash
   git clone https://github.com/RISHABH-SONII/ZYE-CONSUMER.git
   cd ZYE-CONSUMER
   ```

2. **Install the pinned Flutter SDK via FVM**
   ```bash
   fvm install
   fvm use 3.27.4
   ```

3. **Install dependencies**
   ```bash
   fvm flutter pub get
   ```

4. **Configure Google Maps & Places API**
   - Follow [GOOGLE_PLACES_SETUP.md](GOOGLE_PLACES_SETUP.md) to set your Google API key in `android/app/src/main/AndroidManifest.xml` and `lib/core/config/api_config.dart`.

5. **Run the app**
   ```bash
   fvm flutter run
   ```

---

## 📦 Download the App

- **Download APK (Preview & Review)**: [ZYE Consumer Release APK (Google Drive)](https://drive.google.com/file/d/10zLjjJ8L5_Ce1cySeBjI6o4zTGwS4Uy3/view?usp=sharing)
- **Google Play Store**: [ZYE on Google Play](https://play.google.com/store/apps/details?id=com.consumer.zye&pcampaignid=web_share)
- **Apple App Store**: [ZYE on the App Store](https://apps.apple.com/in/app/zye/id6759360129)

---

## 🏛️ Architecture Overview

The codebase follows a **feature-first layered architecture** powered by **BLoC (`flutter_bloc`)** and **GoRouter**:

1. **Core (`lib/core/`)** — Houses cross-cutting concerns including `NetworkApiService` / `BaseApiService` for REST communication, `DatabaseHelper` (`sqflite`) for local persistence (`users`, `saved_addresses`, `auth` tables), `SharedPreferences` helpers, `LocalNotificationService`, and shared UI components.
2. **Features (`lib/features/`)** — Each domain (`onboarding`, `auth`, `home`, `travel`, `booking`, `payment`, `notifications`, `profile`) encapsulates its own `presentation/` (screens, widgets, BLoC events/states) and, where applicable, `data/` and `domain/` layers for models and repositories.
3. **Navigation** — `lib/core/constants/app_routes.dart` defines a declarative `GoRouter` tree with `/splash`, `/onboarding/*`, and a `ShellRoute` wrapping `Dashboard` for the main tabs (`/home`, `/bookings`, `/feed`, `/profile`) and nested booking/payment flows.

---

<div align="center">
  <sub>Built with Flutter &amp; BLoC • Version <code>1.0.4+5</code></sub>
</div>
