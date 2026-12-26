# KARRGO Admin project instructions

## Source of truth and product scope

- Read [REQUIREMENTS.md](REQUIREMENTS.md) for the complete business and product requirements. It is the source of truth for the full requested scope.
- Read [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) before implementation and update the relevant status and blocker whenever work changes.
- Preserve [DEVELOPMENT_GUIDELINES.md](DEVELOPMENT_GUIDELINES.md). Keep its project guidance current without replacing or deleting it.
- The only connected Admin API is sign-in/sign-out. Prices, operational records, settings, translations, reviews, payments, reports, themes, content, notifications, banners, popups, service areas and vehicle types are demo/session-local unless a feature repository is connected to a real API.
- Never describe local demo edits as persisted production changes, actual dispatch, published content, delivered notifications, confirmed payment or money transfer.

## Project structure

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | App bootstrap and localized router application. |
| `lib/core/app_providers.dart` | App-wide and signed-in workspace providers. |
| `lib/core/app_cubit.dart` | Admin language and app appearance state. |
| `lib/core/lan` | Admin message keys and English/Tamil catalogs. |
| `lib/core/navigation` | Routes, auth redirect, responsive shell and navigation. |
| `lib/core/ui` | Shared design tokens, controls, layouts, filters, downloads and artwork. |
| `lib/core/wrappers/r_bloc` | Local RBloc event, state and BLoC base classes. |
| `lib/features/session` | Authentication, sign-in/out, session expiry and auth repository. |
| `lib/features/operations` | Overview, ride list, assignment and illustrative service map. |
| `lib/features/administration` | Vehicle, support, language, service-area and request masters. |
| `lib/features/pricing` | Fixed prices, fare/waiting/coupon/cancellation/commission masters. |
| `lib/features/payments` | Payment records, refunds, disputes and settlement demo. |
| `lib/features/reports` | Sample reports and local exports. |
| `lib/features/directory` | Driver/customer lists, ratings, reviews and driver state. |
| `lib/features/content` | Workspace-scoped session-local terms, notifications, banners and popups. |
| `lib/features/themes` | Rider/driver theme preview and local selection. |
| `lib/mock` | Illustrative sample rides, people and payments. Never authoritative fixtures. |
| `docs` | Proposed backend contracts and integration dependencies. |
| `test` | BLoC, widget, localization, API contract and workflow checks. |

## Architecture and conventions

- This is a Flutter/Dart application using `flutter_bloc`, local `RBloc` wrappers, `go_router`, and shared `karrgo_core` utilities.
- Put screens in `lib/features/<feature>/presentation`, events/states/BLoCs in `presentation/bloc`, domain models in `domain`, and API/persistence code in `data`.
- Register app-wide dependencies in `lib/core/app_providers.dart`. Scope signed-in feature state to `workspaceProviders` so signing out discards session-local work.
- Add routes in `lib/core/navigation/routes.dart`. Keep paths and identifiers stable across locales, validate route parameters, and preserve authentication redirects.
- Reuse `lib/core/ui` components, tokens, utilities and existing models/services. Avoid duplicate widgets and unnecessary dependencies.
- Use package imports exclusively for project Dart imports and exports. Use `package:karrgo_admin_f/...` for this app and the corresponding package name for shared libraries. Do not use `../`, `../../`, or same-directory relative imports.
- Keep BLoC events typed and states immutable. Validate money and workflow transitions in BLoC/domain code as well as forms. Handle loading, empty, error, retry and success where applicable.
- Store money as integer paise. Use backend-authoritative calculations, balances and financial status. Do not infer a commission base or settlement rule that is awaiting a product/backend decision.
- Localize new UI text in English and Tamil through `lib/core/lan`. Add the same stable key and matching placeholders to both catalogs. Keep identifiers, user input and API field names as data.
- Keep credentials and tokens out of BLoC states, logs and local preferences. Use `HttpUtil` from `karrgo_core` for connected API requests.
- Follow authentication, authorization, audit, validation, confirmation, privacy, responsive layout and accessibility requirements in `REQUIREMENTS.md`.

## Verified pending work and dependencies

The implementation plan is the detailed status register. Current major work remains in progress or blocked as follows.

- Production API/database integration is absent outside authentication. Draft contracts are in `docs/master_configuration_and_finance_contracts.md` and `docs/content_communication_contracts.md`. Drafts are not agreed APIs.
- Pricing configuration exists as local demo state. Server-side quote/coupon/cancellation/commission logic, history, per-ride immutable snapshots and authoritative calculation rules remain.
- Payments and settlements are demo shells. An authoritative ledger, reconciliation, due/overdue balances, partial settlement recording, ride eligibility enforcement, permission checks and audit remain.
- Reports use sample records. Coupon deductions, ledger transactions, cancellation amounts, commission and settlement status need authoritative backend data and matching exports.
- Vehicle, support, language, control, geofence and ride-ring masters are local. CSV/XLSX translation preview/apply and the generic control editor are implemented against session-local state. Authenticated API loading/saving, backend refresh, interactive map authoring and cross-app enforcement remain.
- Driver/passenger ratings and reviews use samples. Durable moderation, notices, blocks, role enforcement and audit remain.
- Terms, notifications, banners and popups are session-local. Passenger source legal text is unavailable in this workspace. Durable publishing, delivery, media storage and cross-app retrieval remain.
- Backend and Passenger/Driver projects are unavailable. Do not claim app localization, geofencing, ringing lifecycle, notification delivery or mobile content behavior is integrated.
- Commission calculation base and overlapping service-area precedence are explicitly deferred in `IMPLEMENTATION_PLAN.md` until a product/backend decision.
- Theme, responsive navigation, back behavior, loading/error states and accessibility require continued acceptance testing. Do not promote an item to complete based on a visible screen alone.

## Working and verification rules

- Before changes, inspect the current feature code, tests, dependencies and task-specific instructions. Check for existing reusable widgets and patterns.
- Format Dart changes and run relevant tests. Before finishing a Dart change, follow the repository guidance to run `dart format lib test`, `flutter analyze`, and `flutter test` where the environment permits.
- Check mobile, tablet and desktop widths, English and Tamil, larger text, system back and unsaved form behavior for relevant UI changes.
- Update `IMPLEMENTATION_PLAN.md` with verified status, precise blockers, dependencies and remaining work. Continue independent client-side work while integrations are blocked.
- Do not modify unrelated working behavior. Do not add a dependency unless the need is justified and consistent with the existing stack.
