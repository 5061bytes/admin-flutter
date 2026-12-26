# KARRGO Admin Panel – Feature Enhancements and Master Configurations

## 1. Objective

Enhance the existing KARRGO Admin Panel to provide complete administrative control over pricing, commissions, payments, settlements, vehicles, languages, service areas, customer and driver management, notifications, banners, popups, and application configurations.

The Admin Panel should be responsive and work properly across Web, Desktop, Android and iOS wherever supported by the existing project.

## 2. General Development Instructions

Before starting implementation:

- Analyze the existing project structure, architecture, dependencies, routing, state management and reusable widgets.
- Read the existing `developer_guidlines.md` file completely.
- Follow all existing development guidelines.
- Follow the existing BLoC/state management implementation.
- Maintain the existing clean architecture and separation of presentation, domain and data layers.
- Reuse existing widgets, utilities, services, models, themes and API clients wherever possible.
- Do not create duplicate widgets or services.
- Do not unnecessarily introduce new packages.
- Do not modify unrelated working functionality.
- Do not hardcode business configurations that should be managed by the backend.
- Follow existing naming conventions.
- Use the existing `karrgo_core` package wherever applicable.
- Support responsive layouts for mobile, tablet, desktop and web.
- Handle loading, success, empty, error and retry states.
- Provide proper form validations and confirmation dialogs.
- All newly added user-facing text must support localization.
- Do not expose technical exceptions directly to the end user.
- Maintain consistency across the entire Admin Panel.

If any backend API is unavailable, follow the existing project's mock-data approach and document the required API contract. Do not assume that a mock operation represents a successful backend operation.

## 3. Prices Management

Enhance the existing Prices menu with the following tabs:

### 3.1 Fixed Price

Provide functionality to:

- Add fixed-price routes.
- Edit existing fixed prices.
- Activate/deactivate fixed-price routes.
- Configure pickup and destination locations.
- Configure vehicle-specific fixed prices.
- Search and filter fixed prices.

All fixed-price configurations must come from the backend.

Remove hardcoded location-specific pricing configurations.

### 3.2 Base Fare, KM Price and Additional Charges

Create a configurable pricing master.

Admin should be able to configure:

- Base fare amount.
- Distance covered by the base fare.
- Price per additional kilometre.
- Minimum ride fare.
- Additional charges.
- Vehicle-specific fare configurations.
- Applicable service area, if supported.
- Active/inactive status.

Use existing fare calculation rules as the reference and ensure that base fare and vehicle-specific charges are not applied twice.

Pricing changes should apply to future bookings without modifying previously completed rides.

### 3.3 Waiting Charges

Create a waiting charges master.

Provide configuration for:

- Free waiting duration.
- Waiting charge amount.
- Charge calculation interval.
- Vehicle type, if applicable.
- Maximum waiting charge, if applicable.
- Active/inactive status.

The waiting charge calculation must be controlled and validated by the backend.

### 3.4 Coupons

Create a coupon management section.

Provide functionality to:

- Add coupons.
- Edit coupons.
- Activate/deactivate coupons.
- Search and filter coupons.

Coupon configuration should include:

- Coupon code.
- Coupon name.
- Description.
- Discount amount.
- Discount type: fixed amount or percentage.
- Maximum discount amount, if applicable.
- Minimum ride fare, if applicable.
- Valid from and valid until.
- Usage limit.
- Per-user usage limit.
- Active/inactive status.

Coupon validation and discount calculations must be handled by the backend.

Applied coupon information must be reflected in ride details, payment details, settlement calculations and reports.

### 3.5 Cancellation Charges

Create a cancellation charges master.

Allow the admin to configure cancellation charges separately for:

- Passenger cancellation.
- Driver cancellation.

Support configuration of:

- Cancellation charge amount.
- Cancellation conditions.
- Applicable ride status.
- Free cancellation duration.
- Active/inactive status.

When a cancellation charge is applicable:

- Record it as an outstanding charge against the responsible passenger or driver.
- Passenger charges should be collected through an eligible future ride.
- Driver charges should be recovered through future ride earnings or driver settlement.
- Maintain the reference to the original cancelled ride.
- Prevent duplicate collection.
- Maintain pending, collected and waived statuses.
- Show cancellation charges separately in reports.

## 4. Commission Management

Provide a separate Commission Management tab inside Prices.

The initial business rule is:

- During the first 30 days after driver registration, KARRGO collects ₹10 per completed ride.
- After the first 30 days, KARRGO collects 15% of the applicable ride fare.

However, these values must not be hardcoded.

Provide configuration fields for:

- Initial commission period in days.
- Initial fixed commission amount per ride.
- Commission percentage after the initial period.
- Effective date.
- Active/inactive status.

Default values:

- Initial period: 30 days.
- Fixed commission: ₹10.
- Regular commission: 15%.

Requirements:

- The backend must determine the applicable commission.
- Calculate eligibility using the driver's registration date.
- Maintain commission configuration history.
- Store the commission applied to each completed ride.
- Do not recalculate historical ride commissions when configuration changes.
- Show commission details in ride details, driver earnings, payments, settlements and reports.
- Define and document the commission calculation base, including how coupons, additional charges, waiting charges and cancellation charges affect it.
- Do not silently change existing financial calculation rules.

## 5. Payments and Driver Settlements

Redesign the existing Payments menu to support cash-based ride payments and settlements between KARRGO and drivers.

Sometimes, ride payments are collected directly from passengers by drivers in cash.

Depending on the ride fare, commission, coupons, cancellation charges and other adjustments, either:

- The driver needs to pay KARRGO.
- KARRGO needs to pay the driver.

Create two primary tabs.

### 5.1 Receivables – Driver Pays KARRGO

Display summary information:

- Total outstanding amount to receive.
- Total overdue amount.
- Number of drivers with pending settlements.
- Amount received during the selected period.

Display a driver-wise list containing:

- Driver ID.
- Driver name.
- Mobile number.
- Total completed rides.
- Total cash collected.
- Total commission.
- Outstanding cancellation charges.
- Other adjustments.
- Pending settlement amount.
- Settlement due date.
- Settlement status.
- Ride eligibility status.

Provide actions:

- View settlement details.
- View transaction history.
- Record payment received.
- Record partial payment.
- Block driver from accepting new rides.
- Unblock driver.

Blocking ride access should not prevent a driver from logging in, viewing previous rides, contacting support or accessing settlement information.

### 5.2 Payables – KARRGO Pays Driver

Display summary information:

- Total outstanding amount payable.
- Total overdue amount.
- Number of drivers awaiting payment.
- Amount paid during the selected period.

Display a driver-wise list containing:

- Driver ID.
- Driver name.
- Coupon reimbursements, where applicable.
- Incentives, if applicable.
- Other adjustments.
- Total payable amount.
- Previously paid amount.
- Pending amount.
- Settlement status.

Provide actions:

- View settlement details.
- View transaction history.
- Record payment.
- Record partial payment.
- View payment reference.

Do not represent a payment as successfully transferred unless the backend or payment provider confirms it.

If direct payment integration is unavailable, provide a manual settlement recording option with transaction reference and payment method.

### 5.3 Settlement Configuration

Provide admin-configurable settlement rules.

Initial settlement frequency should be weekly.

Allow configuration of:

- Settlement frequency.
- Settlement day.
- Payment grace period.
- Maximum permitted outstanding balance.
- Automatic ride-blocking option.
- Ride-blocking threshold.

Settlement statuses should include:

- Pending.
- Partially settled.
- Settled.
- Overdue.
- Failed, wherever applicable.

### 5.4 Financial Consistency

Maintain a proper backend-controlled financial ledger.

The ledger should separately track:

- Ride fare.
- Cash collected by driver.
- KARRGO commission.
- Coupon discount.
- Coupon reimbursement.
- Waiting charges.
- Additional charges.
- Cancellation charges.
- Incentives.
- Adjustments.
- Settlement payments.
- Outstanding balance.

Prevent duplicate transactions and duplicate settlements.

Maintain audit history for financial operations.

Use precise decimal arithmetic for monetary calculations. Do not use floating-point calculations as the authoritative financial calculation mechanism.

The backend must be the source of truth for financial balances.

## 6. Reports Enhancement

Analyze and update all affected existing reports.

Include the following information wherever applicable:

- Total completed rides.
- Total cancelled rides.
- Gross ride fare.
- Base fare.
- Distance fare.
- Waiting charges.
- Additional charges.
- Cancellation charges.
- Total coupon discount amount.
- Coupon reimbursement amount.
- Actual passenger-paid amount.
- Driver earnings.
- KARRGO commission.
- Cash collected by drivers.
- Total receivables.
- Total payables.
- Settled amount.
- Outstanding amount.
- Overdue settlements.
- Net platform earnings.

Provide filters for:

- Date range.
- Driver.
- Passenger.
- Vehicle type.
- Service area.
- Settlement status.
- Coupon code.

Update existing report exports accordingly.

Ensure that reports reconcile with ride records and financial ledger transactions.

## 7. Terms and Conditions and Privacy Policy

Enhance the existing Terms and Conditions and Privacy Policy management screens.

Admin users should not require HTML knowledge.

Provide a user-friendly rich-text or block-based content editor.

Support the following operations:

- Add heading.
- Add subheading.
- Add paragraph.
- Add numbered list.
- Add bullet list.
- Edit existing content.
- Remove content.
- Reorder content blocks.
- Bold, italic and underline formatting.
- Preview content before publishing.

Generate appropriate HTML internally.

Examples:

- Heading generates an appropriate heading tag.
- Paragraph generates a paragraph tag.
- Lists generate appropriate HTML list tags.

Do not require the administrator to manually enter HTML tags.

Requirements:

- Obtain the initial Terms and Conditions and Privacy Policy content from the existing KARRGO passenger/ride application.
- Preserve existing content during migration.
- Sanitize generated HTML.
- Prevent unsafe HTML and scripts.
- Support draft and published states.
- Maintain document version and last updated date.
- Provide preview functionality.
- Support localization wherever applicable.

## 8. Header and Navigation Improvements

### 8.1 Language Selection

- Remove the language selection option from individual screen headers.
- Move language selection into the Settings screen.
- Persist the selected language.
- Apply language changes throughout the Admin Panel.

### 8.2 Back Navigation

- Provide a back icon on all navigable screens.
- Use the existing navigation architecture.
- Ensure proper back navigation on Android, iOS, Web and Desktop.
- Support Android system back navigation.
- Do not introduce duplicate navigation routes.
- Do not show a non-functional back button on root screens.
- Show an unsaved changes confirmation when required.

### 8.3 Mobile Bottom Navigation

Reduce the mobile bottom navigation bar to a maximum of four items.

Suggested navigation:

1. Dashboard.
2. Rides.
3. Payments.
4. More.

The More option should display all remaining authorized menus.

Reuse the existing desktop sidebar navigation where appropriate.

Ensure that mobile and desktop navigation remain responsive.

## 9. Theme Management

Enhance the existing Admin Panel theme system.

Provide a Theme Settings option inside Settings.

Support multiple themes, not just light and dark.

Suggested themes:

- Light.
- Dark.
- Midnight.
- Ocean.
- Forest.
- Purple.
- Glass Light.
- Glass Dark.
- System Default.

Requirements:

- Maintain a centralized theme configuration.
- Use existing theme extensions and design tokens wherever possible.
- Provide adaptive foreground colors based on the background.
- Support theme-specific gradients and backgrounds.
- Support glassmorphism effects where appropriate.
- Ensure sufficient text contrast.
- Ensure cards remain distinguishable from the screen background.
- Maintain the visual hierarchy of highlighted cards across all themes.
- Highlighted cards may use different colors depending on the selected theme.
- Preserve semantic colors for success, warning, error and informational states.
- Apply themes to dialogs, tables, forms, menus, buttons, icons and navigation components.
- Persist the selected theme.
- Apply theme changes immediately.

Fix existing issues in the night/dark theme where cards and background colors are too similar.

Avoid hardcoded widget-level colors.

Glass effects must not negatively affect scrolling performance, readability or accessibility.

## 10. Splash Screen

Simplify the existing splash screen.

Requirements:

- Display the KARRGO application logo in the center.
- Display a small loading indicator below the logo.
- Remove the text "Checking your session".
- Continue existing session validation internally.
- Preserve existing authentication and navigation behavior.
- Apply the selected theme where available.

## 11. Vehicle Type Master

Enhance the existing Vehicle Management option.

This module represents vehicle categories, not individual driver vehicles.

Examples:

- Bike.
- Auto.
- Car.
- Car XL.

All vehicle types must come from the backend.

Provide functionality to:

- Add vehicle types.
- Edit vehicle types.
- Activate/deactivate vehicle types.
- View vehicle images.
- Search and filter vehicles.
- Configure display order.

Fields:

- Vehicle type/code.
- Vehicle name.
- Display name.
- Vehicle image URL or image reference.
- Number of passengers allowed.
- Additional fare applicable to the vehicle type.
- Display order.
- Active/inactive status.

Support localized display names where applicable.

Ensure that inactive vehicle types are not available for new bookings but remain visible in historical ride records.

Ensure that vehicle-specific additional fares integrate correctly with the pricing master.

## 12. Language Master Management

All KARRGO applications use backend-controlled language configurations.

The existing localization structure uses key-value pairs.

Create a Language Management module in the Admin Panel.

### 12.1 Language Listing

Display a searchable table with the following columns:

- Key.
- English.
- Tamil.
- Edit action.

Provide:

- Search by key.
- Search by English content.
- Search by Tamil content.
- Pagination.
- Add new translation.
- Edit existing translation.
- Filter missing translations.
- Validation for duplicate keys.

Preserve existing translation keys.

Do not rename or delete keys without identifying their usage across applications.

Design the underlying architecture to support additional languages in the future.

### 12.2 Bulk Upload

Provide a bulk upload option supporting:

- CSV.
- XLSX.
- XLS, only if compatible with the existing implementation.

The file structure must be:

| key | english | tamil |
|---|---|---|
| welcome | Welcome | வரவேற்கிறோம் |
| book_ride | Book Ride | பயணத்தை முன்பதிவு செய்க |
| cancel_ride | Cancel Ride | பயணத்தை ரத்து செய்க |

Provide:

- Preview sample structure button.
- Download sample CSV/XLSX template.
- File selection.
- File format validation.
- Mandatory column validation.
- Duplicate key validation.
- UTF-8 and Tamil character support.
- Upload progress indication.

### 12.3 Bulk Upload Preview API

After selecting and uploading a file:

- Call a backend preview/validation API.
- The preview API must not permanently modify language configurations.
- The backend should compare uploaded values with existing values.
- The backend must return old values, new values, validation errors and change status.

Supported change statuses:

- New.
- Modified.
- Unchanged.
- Invalid.

### 12.4 Change Preview UI

Display the API response using a comparison grid.

Columns:

- Key.
- English.
- Tamil.
- Change status.

For modified entries:

- First row displays old values.
- Second row displays new values.
- Highlight only modified cells.
- Clearly label old and new values.

For new entries:

- Display a plus icon.
- Display the new translation values.

For unchanged entries:

- Display a no-change indicator.
- Do not classify unchanged entries as invalid.

For invalid entries:

- Display an error icon.
- Display the validation reason.
- Prevent invalid changes from being applied.

Display summary counts:

- Total uploaded entries.
- New entries.
- Modified entries.
- Unchanged entries.
- Invalid entries.

### 12.5 Apply Changes

Provide an Apply Changes button.

When clicked:

- Show confirmation.
- Call the backend apply API using the validated preview reference or equivalent version-controlled mechanism.
- Apply only valid new and modified translations.
- Prevent duplicate submissions.
- Handle stale preview conflicts.
- Refresh the language listing after successful completion.

Uploading a file alone must not update production translations.

## 13. Help and Support Master

Create a Help and Support configuration master.

Provide configuration for:

- Support display name.
- Customer care phone number.
- Driver support phone number.
- Support email address.
- WhatsApp support number, if applicable.
- Support working hours.
- Active/inactive status.

All applications should retrieve support details from the backend.

Remove hardcoded support details wherever applicable.

## 14. Passenger and Driver Ratings

Enhance existing passenger and driver management screens.

Display:

- Average star rating.
- Total number of ratings.
- Total number of reviews.

Use a five-star rating representation.

Provide rating-based search and filters.

Show rating distribution where applicable:

- 5-star.
- 4-star.
- 3-star.
- 2-star.
- 1-star.

Users without ratings should be displayed as "Not rated" instead of being treated as having a zero-star rating.

## 15. Reviews Management

Create a Reviews Management menu with two tabs.

### 15.1 Driver Reviews

Display reviews submitted by passengers about drivers.

Include:

- Driver details.
- Passenger details.
- Ride reference.
- Star rating.
- Review content.
- Review date.
- Review status.

Provide actions:

- View review details.
- View related ride.
- Send warning notification.
- Block driver.
- Unblock driver.
- Mark review as reviewed.

### 15.2 Passenger Reviews

Display reviews submitted by drivers about passengers.

Include:

- Passenger details.
- Driver details.
- Ride reference.
- Star rating.
- Review content.
- Review date.
- Review status.

Provide actions:

- View review details.
- View related ride.
- Send warning notification through email or FCM.
- Block/unblock passenger, subject to administrative permissions.
- Mark review as reviewed.

Provide filters for rating, date range, user and review status.

Do not automatically block users based only on a low rating.

Administrative blocking actions must require a reason and maintain audit history.

## 16. Notification Management

Create a Notification Management menu.

Admin should be able to send notifications to:

- All users.
- All drivers.
- All passengers.
- Selected drivers.
- Selected passengers.
- A particular driver.
- A particular passenger.

Notification form fields:

- Notification title.
- Notification message.
- Target audience.
- Notification channel.
- Image URL, optional.
- Navigation destination, optional.
- Scheduled delivery time, if supported.

Supported channels:

- Firebase Cloud Messaging.
- Email, where backend integration is available.

Provide:

- User search and selection.
- Notification preview.
- Confirmation before sending.
- Notification history.
- Sent date and time.
- Delivery status, when available.
- Failure reason, when available.

The backend must handle notification delivery.

Never expose Firebase service account credentials or private server credentials in the Admin Panel.

Respect user notification preferences where applicable.

## 17. Banner Management

Create a Banner Management menu.

Provide functionality to:

- Add banners.
- Edit banners.
- Activate/deactivate banners.
- Preview banners.
- Configure display order.

Fields:

- Banner name.
- Banner title, optional.
- Media URL.
- Banner type: Image or Video.
- Target application: Passenger, Driver or Both.
- Navigation destination.
- Navigation parameters, if applicable.
- Display order.
- Start date.
- End date.
- Active/inactive status.

Only allow supported navigation destinations.

Validate media URLs.

All active banner configurations must be retrieved from the backend by the respective applications.

## 18. Popup Management

Create a Popup Management menu.

Follow the same scope as Banner Management.

Additional configuration:

- Popup title.
- Popup message.
- Popup media.
- Primary action button.
- Secondary action button, optional.
- Dismissible status.
- Display frequency.
- Target application.
- Start date and end date.
- Display priority.
- Active/inactive status.

Display frequency options may include:

- Once per user.
- Once per application session.
- Once per day.
- Every eligible application launch.

Ensure that multiple active popups do not create an unusable application experience.

Support popup preview in the Admin Panel.

## 19. Remove Hardcoded Tenkasi and Courtallam Configurations

Remove hardcoded Tenkasi and Courtallam-specific configurations from the application wherever applicable.

This includes:

- Location-specific menu items.
- Hardcoded service areas.
- Hardcoded ride restrictions.
- Hardcoded fixed-price routes.
- Hardcoded business configurations.

Replace them with backend-controlled service areas and pricing configurations.

Do not delete historical ride records or existing valid database configurations.

Tenkasi and Courtallam should still be configurable through the new service area management module.

The application must support expansion to any new city or region without requiring application code changes.

## 20. Service Area Management – Geofencing

Create a Service Area Management menu.

This module determines where KARRGO services are available.

Integrate with the existing Google Maps implementation wherever applicable.

### 20.1 Service Area Configuration

Provide two supported boundary types:

**Circular service area**

- Select a center location on the map.
- Configure radius in kilometres.
- Display the coverage boundary on the map.

**Polygon service area**

- Allow admin to select multiple points on the map.
- Connect points to create a service boundary.
- Allow editing and removing boundary points.
- Display the selected coverage region.

Example:

Admin can search for Tenkasi, select the surrounding locations and configure the service boundary without hardcoding any location in the applications.

### 20.2 Service Area Fields

- Service area name.
- Service area code.
- State.
- Country.
- Boundary type.
- Center latitude and longitude, for circular boundaries.
- Radius, for circular boundaries.
- Polygon coordinates, for polygon boundaries.
- Supported vehicle types.
- Active/inactive status.

### 20.3 Admin Operations

- Add service area.
- Edit service area.
- Activate/deactivate service area.
- View boundaries on a map.
- Search locations.
- Search and filter service areas.
- Test whether a selected location is within the service area.

Validate invalid polygons, invalid coordinates and overlapping service areas.

Define deterministic handling of overlapping service areas.

### 20.4 Passenger Application Behavior

The passenger application should validate service availability using backend configuration.

When the passenger location or selected pickup location is outside the supported service area, display a localized message:

"Service is currently not available in your location."

Prevent unsupported ride bookings.

Pickup and destination validation rules should be configurable so that future requirements can support intercity rides or trips ending outside the service area.

### 20.5 Driver Application Behavior

When a driver's current location is outside an authorized active service area:

- Display a service unavailable message.
- Prevent the driver from becoming available for new rides in that area.
- Prevent assignment of unsupported new ride requests.
- Do not interrupt an already active ride.

### 20.6 Backend Validation

The backend must perform authoritative geofence validation.

Do not rely only on frontend location validation.

For circular boundaries, use distance-based location validation.

For polygon boundaries, use point-in-polygon validation or an appropriate geospatial database implementation.

Handle unavailable location permissions and inaccurate GPS readings appropriately.

## 21. Ride Request Configuration

Create a Ride Request Settings section.

Provide admin control over the duration of the incoming ride request ringing and acceptance countdown in the Driver application.

Fields:

- Ride request timeout in seconds.
- Active/inactive status.
- Last updated date.

Use the existing ride request duration as the initial default. If the current implementation uses 15 seconds, retain 15 seconds.

Requirements:

- The configuration must come from the backend.
- The Driver application must use this configuration for the ringing duration and countdown.
- Backend request expiry and frontend countdown must remain synchronized.
- Use a backend-provided expiration timestamp where possible.
- Stop ringing when the request expires, is accepted, rejected or cancelled.
- Configuration changes must not modify already dispatched ride request expiry times.
- Validate minimum and maximum configurable durations.
- Handle application foreground and background states.
- Prevent duplicate ride acceptance.

## 22. Settings Menu

Organize the Settings menu into appropriate sections.

Include:

- Language selection.
- Theme selection.
- Help and Support Master.
- Ride Request Settings.
- Settlement Configuration.
- Terms and Conditions.
- Privacy Policy.
- Other existing application settings.

Avoid duplicating configuration screens across multiple menus.

## 23. Security and Audit Requirements

All administrative operations must follow existing authentication and authorization rules.

Implement or reuse:

- Role-based access control.
- Permission-based menu visibility.
- Backend authorization.
- Input validation.
- Confirmation dialogs for sensitive operations.
- Audit logging.
- Secure API communication.
- Error handling.

Audit history should include, where applicable:

- Administrator ID.
- Operation.
- Previous value.
- Updated value.
- Timestamp.
- Reason for change.

Sensitive operations include:

- Financial settlements.
- Commission changes.
- Pricing changes.
- User blocking.
- Bulk language updates.
- Legal document publishing.
- Mass notifications.
- Service area changes.

Do not store sensitive information in application logs.

## 24. Backend API Integration

Analyze existing API endpoints before creating new endpoint definitions.

Reuse existing APIs wherever possible.

For each new or modified feature, identify:

- API endpoint.
- HTTP method.
- Request model.
- Response model.
- Pagination requirements.
- Validation requirements.
- Error responses.
- Authorization requirements.

Maintain the existing architecture:

Presentation → BLoC → Use Case → Repository → Data Source → API Client.

Use the actual architecture found in the project if it differs from the above.

If backend projects are not available in the current workspace:

- Do not create unrelated backend projects.
- Do not claim that backend implementation is complete.
- Document required API contracts.
- Document required database changes.
- Document required business logic.
- Document changes required in Passenger and Driver applications.
- Clearly identify pending integrations.

If the relevant backend and mobile application projects are available and within the authorized workspace, implement the necessary changes while following their existing architecture and development guidelines.

## 25. Create AGENTS.md

Create or update `AGENTS.md` in the project root.

Read the existing `developer_guidlines.md` file and include all relevant development instructions.

Do not delete the existing developer guidelines.

The AGENTS.md file must contain:

### Project Overview

- KARRGO ecosystem overview.
- Admin Panel responsibilities.
- Passenger application responsibilities.
- Driver application responsibilities.
- Backend responsibilities.
- Shared `karrgo_core` package responsibilities.

### Technical Details

- Actual technology stack.
- Flutter and Dart versions.
- State management approach.
- Project architecture.
- Folder structure.
- Navigation architecture.
- API integration approach.
- Localization approach.
- Theme management.
- Shared widgets.
- Dependency management.

Obtain these details from the existing project. Do not invent versions or dependencies.

### Development Rules

- Existing coding standards.
- Naming conventions.
- Architecture rules.
- Reusable widget rules.
- API integration rules.
- Error handling.
- Form validation.
- Localization rules.
- Theme usage.
- Responsive UI requirements.
- Testing requirements.
- Security rules.
- Financial calculation rules.

### Business Rules

Document:

- Pricing calculations.
- Commission calculations.
- Coupon handling.
- Cancellation charges.
- Driver settlements.
- Vehicle configurations.
- Service area validation.
- Ride request timeout.
- Review management.
- Notification management.
- Banner and popup management.

### Implementation Status

Maintain the following sections:

- Completed features.
- Work in progress.
- Pending features.
- Pending backend APIs.
- Pending database changes.
- Pending Passenger application changes.
- Pending Driver application changes.
- Known issues.
- Testing requirements.
- Future enhancements.

Keep feature status accurate.

Update AGENTS.md whenever a major feature is implemented or an important architectural decision is made.

Do not mark incomplete functionality as completed.

## 26. Implementation Strategy

Do not implement all features as a single unstructured change.

Implement in the following phases:

**Phase 1 – Foundation**
- Project analysis.
- AGENTS.md.
- Navigation improvements.
- Theme management.
- Splash screen.
- Settings restructuring.

**Phase 2 – Master Configurations**
- Vehicle Master.
- Help and Support Master.
- Language Master.
- Service Area Master.
- Ride Request Settings.

**Phase 3 – Pricing and Finance**
- Fixed prices.
- Base fares.
- Additional charges.
- Waiting charges.
- Coupons.
- Cancellation charges.
- Commission management.
- Financial ledger integration.
- Driver settlements.
- Reports.

**Phase 4 – User Management**
- Driver ratings.
- Passenger ratings.
- Reviews management.
- User blocking and warnings.

**Phase 5 – Content and Communication**
- Terms and Conditions editor.
- Privacy Policy editor.
- Notification management.
- Banner management.
- Popup management.

**Phase 6 – Validation**
- API integration verification.
- Unit tests.
- BLoC tests.
- Widget tests.
- Financial calculation tests.
- Responsive UI testing.
- Theme testing.
- Localization testing.
- Regression testing.

## 27. Final Acceptance Criteria

After each implementation phase:

- Run Dart formatting on modified files.
- Run Flutter analyze.
- Run relevant tests.
- Fix newly introduced errors and warnings.
- Verify existing features are not broken.
- Verify responsive layouts.
- Verify all supported themes.
- Verify English and Tamil localization.
- Verify loading, empty and error states.
- Update AGENTS.md.
- Record pending dependencies.

At the end, provide a concise implementation summary containing:

1. Features completed.
2. Files created.
3. Files modified.
4. Existing widgets reused.
5. New dependencies, if any, with justification.
6. Backend APIs integrated.
7. Pending backend APIs.
8. Required database changes.
9. Required Passenger and Driver application changes.
10. Testing and analysis results.
11. Known limitations.
12. Remaining work.

Start by analyzing the existing project and preparing an implementation checklist. Then proceed with implementation phase by phase.

Do not unnecessarily rewrite existing working code. Follow the existing project structure, development guidelines and reusable components throughout the implementation.