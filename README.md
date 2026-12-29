# Karrgo Admin

An adaptive Flutter admin console for KARRGO operations. The layouts follow the [Karrgo Admin Figma file](https://www.figma.com/design/u7uerT2acjma3C0QUxrDMU/Karrgo-Admin).

## Run the demo

Use Flutter 3.50.1 with Dart 3.14 or a compatible SDK. Check out the shared `karrgo_core` package alongside this repository so that `../karrgo_core/pubspec.yaml` is available.

```sh
flutter pub get
flutter run -d chrome
```

Use `flutter devices` to find a connected phone, simulator or desktop target. Start that device with `flutter run -d <device-id>`. Windows and Linux desktop builds require the corresponding host OS.

With no API URL, the console opens directly on Overview. Sign out to exercise the login form. The local example email is `admin@example.com` and the password is `demo`. Reloading the demo starts a fresh session.

- On a phone, tap the Karrgo logo to open all sections, including Customers and Sign out. Wider screens use a navigation rail or the full sidebar.
- The sample snapshot is dated 16 December 2026. The map is illustrative. Directory lists show the sample subset from the design. Additional sample payments fill the paginated list and reconcile to the report totals.
- Drivers, refunds and disputes change in memory. Mini and SUV fares and rider and driver theme selections use local shared preferences. The console does not publish changes to the rider or driver apps.
- Vehicle, help/support, translation, service-area, and ride-request settings screens are demo-only and reset with the signed-in workspace. They do not update backend or mobile application configuration. Service areas accept manual coordinates and have no live geofence map. Required contracts are listed in [`docs/master_configuration_and_finance_contracts.md`](docs/master_configuration_and_finance_contracts.md).
- Fare/waiting-charge, coupon, cancellation, commission, and settlement configuration tabs also use session-local demo state. No coupon discounts, commissions, ledger balances, or settlement transfers are backend-validated or posted. Their draft contracts and integration requirements are in [`docs/master_configuration_and_finance_contracts.md`](docs/master_configuration_and_finance_contracts.md).
- For a sample refund, open Payments, choose KR-P1084, then select Start refund. Both staff roles and gateway processing are simulated. No money moves. Receipts and filtered CSV exports are generated locally.
- The dispute example keeps only the selected file name and size for this session. It sends no evidence or response to a gateway.

## Language

Each launch starts in English. Open **Settings** to choose **English** or **தமிழ்**. Switching languages keeps the current page, filters and form entries. Names, IDs, API values and user-entered text stay as supplied.

The admin app follows the rider app's `AppCubit.setLanguage` pattern and shares the `Lan` enum from `karrgo_core`. Its translations live entirely under `lib/core/lan`. To add a message, define a key in `lan_keys.dart`, add both translations in `lan_en.dart` and `lan_ta.dart` with matching placeholders, and expose it in `app_strings.dart`. Widgets read `context.strings`. For filters and statuses, store a key in state and resolve it when rendering.

The app bundles [Noto Sans Tamil](https://github.com/google/fonts/tree/main/ofl/notosanstamil) as a fallback font. Its license is in `assets/fonts/NotoSansTamil-OFL.txt`.

## Connect the admin gateway

The development environment is configured in `config/dev.json` for `http://localhost:8080/admin/api/v1`:

```sh
flutter run -d chrome --dart-define-from-file=config/dev.json
```

`config/prod.json` contains a placeholder URL; replace it with the deployed HTTPS gateway before a production build. The configured app uses backend login/refresh/logout, pending-driver KYC, declared controls, individual translations and read-only ride ratings through `karrgo_core`. Refresh credentials use secure storage; language/theme preferences use shared preferences. The remaining backend features and validation status are in [`progress.md`](progress.md). A device or emulator needs a reachable gateway address instead of host-only `localhost`.

## Structure

See [DEVELOPMENT_GUIDELINES.md](DEVELOPMENT_GUIDELINES.md) for source references, development conventions, and pending integration work.

- `lib/core/wrappers/r_bloc` contains the same RBloc, event and state base classes used by the Karrgo rider app. Feature BLoCs handle typed events and expose immutable states with event status and last-event metadata.
- `lib/core/app_providers.dart` wires app-wide dependencies. `lib/core/navigation` defines the URL routes and responsive shell. List filters use a route-scoped Cubit.
- `lib/core/ui` contains shared panels, controls, tables, design tokens and vector asset references. `lib/mock` holds sample directory and transaction data.

## Validate and build

```sh
flutter analyze
flutter test
flutter build web --release
flutter build apk --debug
flutter build ios --simulator --debug
flutter build macos --debug
```

For screenshots from Flutter widget tests, run `flutter test --dart-define=PREVIEWS=true` and open `build/previews`. To regenerate launcher icons after changing the crest, run `flutter test tool/launcher.dart` followed by `dart run flutter_launcher_icons`.
