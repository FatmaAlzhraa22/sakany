# SAKANY (سكني)

SAKANY is an Arabic-first (RTL) Flutter app for housing: browse apartments, book home services such as plumbing, electrical work and carpentry, chat with the service provider, and rate the service once it is done.

The app is built with Flutter and Material 3. The interface is fully Arabic with the Cairo typeface, and navigation runs on go_router.

## What's inside

| Screen | What it does |
| --- | --- |
| Splash, login, sign up, forgot password | Sign in and account creation |
| Home | Service categories (plumbing, electrical, carpentry) and featured apartments |
| Apartments | Apartment list with search and filters |
| Apartment details | Photos, price, specs and a booking button |
| Book service | Pick the service and the time, then confirm the request |
| Plumbing, electrical and carpentry screens | Service details and the list of providers |
| Provider profile | Provider details, ratings and past work |
| Messages and chat | Talking to the service provider |
| My requests | Track the status of requests |
| Service rating | Rate the service after it is done |

## Stack

- Flutter with Material 3 (`useMaterial3: true`)
- go_router 17.0.0 for navigation
- google_fonts 8.2.1 (Cairo)
- flutter_localizations (Arabic and English, Arabic by default)
- flutter_launcher_icons and flutter_native_splash for the app icon and splash screen

## Getting started

You need a Flutter SDK with Dart 3.14 or newer.

```bash
flutter pub get
flutter run
```

Run the widget tests with:

```bash
flutter test
```

## Project structure

```
lib/
  main.dart              entry point, theme and locale setup
  core/
    router.dart          go_router routes
    theme/               colors, spacing, theme
    widgets/             shared widgets (buttons, cards, bottom nav and so on)
  features/              app screens grouped by feature
  shared/                pieces shared between screens
assets/
  images/                apartment and provider images
```

## Notes

- There is no backend yet. Apartment and provider data is sample data that lives inside the screens.
- `android/local.properties` and IDE files are not committed. They are generated on the first local run.
