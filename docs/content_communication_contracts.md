# Phase 5 content and communication integration contracts

No content, notification, banner, or popup API is present in the Admin workspace. The following contracts describe the work needed before demo controls can become production operations. Paths and field names are proposals for backend review.

## Legal documents

- `GET /api/v1/admin/legal-documents/{type}?locale={locale}` returns the published version, current draft, version number, updated timestamp, and publication status. Types are `terms` and `privacy`.
- `PUT /api/v1/admin/legal-documents/{type}/draft` stores sanitized HTML, locale, expected version, and an audit reason. Use optimistic concurrency so an old editor cannot replace a newer draft.
- `POST /api/v1/admin/legal-documents/{type}/publish` publishes a validated draft and creates an immutable version. The backend should sanitize HTML again and record admin ID, timestamp, locale, and previous version.
- Storage needs localized document metadata, draft content, immutable published versions, and an audit record. Preserve and migrate the current Passenger app's Terms and Privacy content before replacing its source. That app and its content source are not available in this workspace.
- Passenger clients need an authenticated/publicly scoped read path for the current published locale and a safe fallback locale. Publishing must not silently change the Driver app unless product requirements explicitly say so.

## Notifications

- `GET /api/v1/admin/notification-recipients?query=&audience=&cursor=` returns authorized, paginated recipient identifiers and display names. The UI must not fetch or expose unrelated personal data.
- `POST /api/v1/admin/notifications` accepts title, message, recipient scope/IDs, channel, optional HTTPS image URL, allowlisted destination and parameters, optional scheduled timestamp, and an idempotency key. Return a notification ID and queued status. The server resolves preferences and dispatches through FCM or the configured email service.
- `GET /api/v1/admin/notifications?cursor=` returns history, created/sent timestamps, delivery summaries, and safe failure codes. Detailed delivery results may require a paginated per-recipient endpoint.
- Only authorized administrators may send or schedule. The server must validate audience membership, destination allowlists, URLs, schedule bounds, preference suppression, and duplicate submissions. Never return provider credentials to the Admin client.
- Database/service work includes notification jobs, recipient snapshots, channel, schedule, delivery attempts/status, safe failure code, idempotency, and an audit reference.

## Banners and popups

- Proposed CRUD endpoints are `GET/POST /api/v1/admin/content/banners`, `PUT/DELETE /api/v1/admin/content/banners/{id}`, and equivalent `/popups` routes. Status changes should be explicit and audited.
- Banner data needs stable ID, name, optional title, HTTPS media URL/type, target app, allowlisted destination/parameters, display order, start/end timestamps with timezone, status, version, and audit metadata.
- Popup data needs title/message, optional media, target app, allowlisted primary/secondary actions, dismissible flag, frequency, priority, schedule, status, version, and audit metadata.
- The backend should resolve overlapping active popups deterministically. The current Admin demo permits at most one active popup and leaves whether the production rule should be global or audience-specific for product review.
- Passenger and Driver apps need active-content retrieval, media validation, cache invalidation/version handling, navigation destination support, schedule interpretation, and popup frequency persistence. The relevant apps are not available in this workspace.

## Authorization, security, and audit

All write endpoints require server-side role/permission checks. Record administrator ID, operation, object/version, previous and new values, timestamp, and reason where required. Validate and sanitize content server-side. Keep media access restricted to HTTPS and approved hosts where operationally feasible. The local admin demo state is session-only and does not imply a server write or delivery.
