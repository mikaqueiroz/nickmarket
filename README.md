# NickMarket

A collaborative grocery list and price-history app for families and couples, built with **Flutter + Firebase**, Clean Architecture and Material 3.

Household members share shopping lists in real time, record what they paid at each supermarket, and see how prices change over time. Prices can be captured by photographing the shelf label, with on-device OCR.

🇧🇷 [Leia em português](README.pt-BR.md)

## Try it

Web version (no install): **https://nickmarket.web.app**

Create an account (email/password or Google), then create a household or join one with an invite code. The web build is the same codebase compiled with `flutter build web`; photo price capture (ML Kit OCR) only works in the Android/iOS app.

## Features

- **Auth and households:** email/password and Google sign-in, households shared through invite codes.
- **Shopping lists:** real-time shared checklists, organized by category.
- **Shopping sessions:** a guided trip through the list, with a **discount engine** that handles promotions while you shop.
- **Price capture by photo:** on-device OCR (Google ML Kit) reads the shelf label and fills in the price for confirmation.
- **Price history and dashboards:** per product and per market, so you can see where each item is cheapest.
- **Reports and notifications:** spending reports and client-triggered notifications.
- **Offline support:** Firestore offline cache, pagination and tests.

## Tech stack

| Layer | Choice |
|---|---|
| App | Flutter (Android first, iOS ready, web for quick testing) |
| State management | Riverpod |
| Backend | Firebase Auth, Cloud Firestore, Cloud Storage (Spark free plan, no Cloud Functions) |
| OCR | Google ML Kit text recognition, on-device |
| Charts | fl_chart |
| CI | GitHub Actions: `flutter analyze` + `flutter test` on every push and PR |

Business rules are enforced in the database too, not only in the client. For example, an item cannot be marked as bought without a price; this is validated in [`firebase/firestore.rules`](firebase/firestore.rules).

## Architecture

Each feature follows Clean Architecture with `data / domain / presentation` layers:

```
lib/
  core/            # theme, errors, dependency injection (Firebase providers)
  features/
    auth/
    household/
    category/
    shopping_list/
    market/
    product/
    purchase_history/    # includes the discount engine (domain/discount_engine.dart)
    shopping_session/
    photo_capture/       # OCR: ScanPage, TextRecognitionService, OcrLabelParser
    reports/
    notifications/
    settings/
  app.dart         # root widget (MaterialApp, theme, routing)
  main.dart        # bootstrap (Firebase init, offline cache, ProviderScope)
firebase/          # Firestore rules and indexes, Storage rules
docs/              # Firestore schema, architecture conventions, future modules
```

More detail: [architecture](docs/architecture.md) · [Firestore schema](docs/firestore-schema.md) · [future modules](docs/future-modules.md).

## Running locally

```bash
flutter pub get
flutter run              # connected Android device or emulator
flutter run -d chrome    # web build (no OCR)
flutter analyze
flutter test
```

To use your own Firebase project, run `flutterfire configure` to regenerate `lib/firebase_options.dart`, then deploy the rules and indexes:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

## Tests

`flutter test` covers the discount engine, every repository (using `fake_cloud_firestore` and `firebase_auth_mocks`), product, market and report analytics, the OCR label parser, and key widget flows (login, creating or joining a household, the shopping list checklist).

## Author

Built by [Mika Queiroz](https://github.com/mikaqueiroz).
