# Master configuration and finance API contracts

The current workspace contains only the Flutter Admin Panel. The forms and BLoCs introduced for Phase 2 use session-scoped demo state. They do not persist to a backend or publish configuration to Passenger or Driver applications. The map remains illustrative because this project has no interactive maps package or service-area API.

## Suggested endpoints

All endpoints should require the existing admin authentication and feature-specific permissions. List endpoints should support pagination with `page`, `pageSize`, `query`, and `active` filters. Writes should return a version, updated timestamp, and audit reference. Validation errors should identify the field and stable error code.

### Vehicle types

- `GET /api/v1/admin/vehicle-types`
- `POST /api/v1/admin/vehicle-types`
- `PATCH /api/v1/admin/vehicle-types/{id}`
- `PATCH /api/v1/admin/vehicle-types/{id}/status`

Fields should include `code`, localized `displayNames`, `imageReference`, `passengerCapacity`, `additionalFarePaise`, `displayOrder`, and `active`. The API must preserve inactive types for historical rides and reject duplicate codes. Price changes need versioning so prior rides keep their applied fare.

### Help and support

- `GET /api/v1/admin/configuration/support`
- `PUT /api/v1/admin/configuration/support`

Fields should include display name, customer and driver phone numbers, email, optional WhatsApp number, working hours, and active state. Passenger and Driver applications should fetch the same active configuration.

### Languages

- `GET /api/v1/admin/translations?language=en|ta&page=...&query=...&missing=...`
- `POST /api/v1/admin/translations/preview` for CSV upload validation only
- `POST /api/v1/admin/translations/apply` with the preview reference and expected version
- `PATCH /api/v1/admin/translations/{key}` for a single translation edit

Preview should return old and proposed values, `new|modified|unchanged|invalid` status, validation messages, and a short-lived preview reference. Apply must be idempotent, reject expired or stale versions, and mutate only valid additions or edits. Translation keys should remain stable and changes should propagate to Passenger and Driver app clients through their normal localization refresh strategy.

### Service areas

- `GET /api/v1/admin/service-areas`
- `POST /api/v1/admin/service-areas`
- `PATCH /api/v1/admin/service-areas/{id}`
- `PATCH /api/v1/admin/service-areas/{id}/status`
- `POST /api/v1/admin/service-areas/validate-point`

Persist `name`, `code`, state, country, boundary type, circular center and radius or polygon coordinates, supported vehicle type codes, and active state. Use a geospatial database for polygon validity, point-in-polygon, and overlap checks. For deterministic overlap handling, the backend should choose the most specific matching active area, then the lowest stable service-area code as a tie-breaker, and return the selected area ID. Booking and driver availability decisions must be server authoritative.

### Ride request settings

- `GET /api/v1/admin/configuration/ride-request`
- `PUT /api/v1/admin/configuration/ride-request`

Persist timeout seconds, active state, and updated timestamp. Validate a server-defined range and return the configuration version. Dispatched requests must store an immutable `expiresAt` so later setting changes do not alter an in-flight request. The Driver app countdown and ringing must use that timestamp, stop on terminal request events, and guard duplicate acceptance.

## Database and integration work still required

- Versioned vehicle type records and applied vehicle/fare snapshots on rides.
- Versioned support and ride request configuration records with audit history.
- Translation catalog and preview staging records, including optimistic version checks.
- Geospatial service area storage, overlap policy, and service-area selection metadata on relevant rides.
- Passenger app support/contact and localization refresh, pricing/service-area validation, and localized unavailable-service messaging.
- Driver app service-area availability enforcement and server-timestamp-based ride request countdown.
- Backend role permissions, request idempotency, validation error schema, and audit events for all configuration writes.

## Phase 3 pricing and finance contracts

The Phase 3 pricing and settlement controls are local demo state. They do not calculate customer quotes, apply discounts to rides, post ledger rows, transfer funds, or block driver ride access. Monetary values in the admin models are integer paise. Percentage configuration is stored as basis points. Coupon percentage eligibility and discount application remain backend decisions.

### Pricing configuration

- `GET /api/v1/admin/pricing-configurations?vehicleCode=...&serviceAreaCode=...&active=...`
- `POST /api/v1/admin/pricing-configurations`
- `PATCH /api/v1/admin/pricing-configurations/{id}`
- `GET /api/v1/admin/waiting-charge-configurations`
- `POST /api/v1/admin/waiting-charge-configurations`
- `PATCH /api/v1/admin/waiting-charge-configurations/{id}`

Persist versioned base fare, included distance, per-kilometre charge, minimum fare, extra charge, vehicle/service-area applicability, free waiting duration, waiting interval, cap, and active state. Each dispatched/completed ride must retain an immutable snapshot of the selected rule version and applied component amounts. Backend quote logic must ensure base and vehicle-specific charges are included once.

### Coupons and cancellation charges

- `GET /api/v1/admin/coupons`
- `POST /api/v1/admin/coupons`
- `PATCH /api/v1/admin/coupons/{id}`
- `PATCH /api/v1/admin/coupons/{id}/status`
- `POST /api/v1/coupons/validate`
- `GET /api/v1/admin/cancellation-charge-rules`
- `PUT /api/v1/admin/cancellation-charge-rules/{party}`

Coupon validation and discount calculation must be server-side, enforce date/fare/usage constraints, and be idempotent. Rides and ledgers should store the coupon and discount snapshot plus any reimbursement obligation. Cancellation liability should reference the original ride and responsible party, use pending/collected/waived states, and prevent duplicate collection.

### Commission history

- `GET /api/v1/admin/commission-configurations`
- `POST /api/v1/admin/commission-configurations`
- `GET /api/v1/admin/rides/{rideId}/commission`

Persist effective-dated immutable configuration versions and the exact applied commission snapshot per completed ride. Driver registration date determines the applicable period on the backend. The commission calculation base is intentionally unresolved in this client change. Product and backend owners must specify whether coupon discount, waiting/additional charges, cancellation charges, and reimbursements are included before a server formula is implemented. Do not infer a new base from the demo report or apply a client-side commission calculation.

### Driver settlements and ledger

- `GET /api/v1/admin/settlements?direction=receivable|payable&status=...&from=...&to=...`
- `GET /api/v1/admin/drivers/{driverId}/settlements`
- `GET /api/v1/admin/settlements/{id}/transactions`
- `POST /api/v1/admin/settlements/{id}/transactions` with an idempotency key
- `GET /api/v1/admin/ledger?driverId=...&rideId=...&from=...&to=...`
- `GET /api/v1/admin/configuration/settlement`
- `PUT /api/v1/admin/configuration/settlement`

Ledger entries should separately identify ride fare, driver cash collection, commission, coupon discount/reimbursement, waiting/additional charges, cancellation liability, incentives, adjustments, settlement payment, and outstanding balance. Use signed integer paise or decimal-safe database types, immutable entries, audit events, idempotency, and reconciliation. A manual settlement entry must remain recorded as pending/unconfirmed until an authorized administrator provides the reference and the receiving process confirms it. Ride blocking must only disable acceptance of new rides and must not affect login, history, support, or settlement access.

### Reports and exports

- `GET /api/v1/admin/reports/financial?from=...&to=...&driverId=...&passengerId=...&vehicleCode=...&serviceAreaCode=...&settlementStatus=...&couponCode=...`
- `GET /api/v1/admin/reports/financial/export` with the same filters

Reports must reconcile to ride snapshots and ledger rows. Return completed/cancelled rides, fare components, coupon values, passenger-paid amount, driver earnings, commission, driver cash, receivables/payables, settled/outstanding/overdue values, and net platform earnings. Pagination, export limits, authorization, timezone, and error contracts need to be agreed with the backend team.

## Proposed database additions for Phase 3

- Versioned pricing, waiting, coupon, cancellation, commission, and settlement rule tables.
- Applied rule and charge snapshots on rides.
- Coupon usage and reimbursement obligations.
- Cancellation liabilities with original ride, responsible party, collection state, and idempotency key.
- Immutable ledger entries, settlement batches, payment references, and audit records.
- Report query indexes for time, driver, passenger, vehicle, area, settlement status, and coupon code.
