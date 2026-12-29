# Backend integration progress

`[x]` means implemented and locally verified; `[ ]` means pending. The supplied backend integration guide defines the exposed gateway routes; `REQUIREMENTS.md` defines the wider product scope. Intercepted tests do not prove a live deployment.

- [x] Environment JSON configuration and centralized `Urls` endpoint registry.
- [x] `karrgo_core` `HttpUtil` transport, bearer token, refresh/replay and gateway envelope/error handling.
- [x] Session UI → BLoC → repository interface/implementation → data source interface/implementation for login, refresh and logout. Refresh token uses `FlutterSecureStorage`; access token stays in memory.
- [x] Backend pending-driver KYC listing and approve/reject/block with reason validation and confirmation.
- [x] Backend control listing and upsert for the five declared codes only; request expiry is in minutes.
- [x] English/Tamil translation listing and single-key upsert, with explicit `LAN_VERSION` update.
- [x] Partial translation/version failure reported without claiming rollback; manual recovery through Control Master.
- [x] Read-only ride rating lookup by UUID.
- [x] Feature repository and data-source layers plus workspace-scoped BLoCs.
- [x] Localized loading, empty, error, retry and write-confirmation UI for connected screens.
- [x] `SharedPreferences` remains the store for language, theme and other non-sensitive local preferences.
- [x] Focused intercepted API contract and secure-storage tests; `dart format lib test` and `flutter analyze` pass.
- [x] Full Flutter suite: 49 tests pass, including existing responsive/locale workflows and three new backend contract tests.
- [ ] Live gateway verification with an authorized account, browser CORS and device reachability.
- [ ] Backend translation bulk preview/apply and atomic key/version update.
- [ ] Full production scope listed below.

## Backend features required beyond exposed gateway routes

- Admin roles/permissions, menu claims, server authorization for every write, and audit trails for KYC, controls, translations, pricing, blocking and financial actions.
- Paginated ride search/detail/status, actual dispatch/assignment, driver/passenger search, rating aggregates and moderation, review notices and passenger/driver access controls. The exposed rating route is read-only.
- Backend vehicle type, help/support, service area/geofence and ride request settings APIs, validation, history and Passenger/Driver enforcement. Define overlapping service-area precedence before implementation.
- Fixed prices, base/distance/waiting/additional fares, coupon validation and usage, cancellation liabilities and commission configuration/history. Quotes and per-ride applied values must be server authoritative. Decide the commission base before calculation.
- Authoritative payment ledger, reconciliation, receivable/payable balances, partial and manual settlements, due dates, driver ride eligibility, duplicate protection, audit, and backend-confirmed payment status.
- Server reports and exports reconciled to rides and ledger entries.
- Durable terms/privacy draft, version and publishing APIs; source Passenger content migration; notification recipient search, delivery/history; banner and popup media, scheduling, retrieval and app behavior.
- Translation bulk upload preview/apply with stale-version handling, atomic translation/version updates, and cross-app language retrieval/version enforcement. Individual `PUT /admin/languages` alone does not satisfy bulk apply.
- Backend environment deployment details and a real production gateway URL. `config/prod.json` contains a placeholder and must be replaced before production builds.
