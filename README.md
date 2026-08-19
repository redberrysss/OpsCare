# OpsCare — Smart Facility Maintenance & Operations

OpsCare is a cross-platform Flutter application that replaces scattered maintenance reporting with an accountable, organization-scoped ticket workflow. It is designed for employees, technicians, facility managers, and administrators across offices, campuses, factories, hotels, hospitals, and multi-site facilities.

## Current foundation

- Material 3 light/dark enterprise design system and responsive mobile shell
- Firebase email/password repository with safe local preview when credentials are absent
- Riverpod state and `go_router` navigation
- Typed ticket priorities/statuses, Firestore serialization, rule-based priority assistance
- Guided issue creation, request list, detail timeline, and role-aware action surface
- Firestore transaction pattern for immutable ticket updates
- Custom-claim-based Firestore and Storage tenant rules
- Required composite indexes and unit coverage for priority classification

The local preview is intentionally labelled and is not presented as production data. Production builds use Firestore repositories once Firebase native configuration is installed.

## Architecture

`lib/app` owns routing and design tokens. `lib/core` contains platform services and reusable widgets. Features are separated into `data`, `domain`, and `presentation`; UI code does not query Firestore directly. All tenant data carries `organizationId`, while sensitive authorization uses custom claims in security rules.

## Firebase setup

1. Create Android and iOS apps in one Firebase project.
2. Install FlutterFire CLI and run `flutterfire configure`.
3. Add the generated platform configuration files without committing secrets.
4. Enable Email/Password Authentication, Firestore, Storage, Messaging, Analytics, and Crashlytics.
5. Deploy `firestore.rules`, `storage.rules`, and `firestore.indexes.json`.
6. Use an Admin SDK/Cloud Function to assign `organizationId` and `role` custom claims. Never let clients grant privileged roles.
7. Implement a callable `createTicket` function that increments an organization/year counter transactionally and writes numbers such as `OPS-2026-00481`.

## Run and test

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Android requires a configured application ID and `google-services.json`. iOS requires the matching bundle ID, `GoogleService-Info.plist`, push capability, APNs key, camera/photo descriptions, and notification permissions.

## Firestore collections

Core collections are `organizations`, `users`, `tickets`, `ticket_updates`, `ticket_comments`, `assets`, `maintenance_schedules`, `work_logs`, `inventory_items`, `notifications`, and `audit_logs`. Every operational document is organization scoped. Ticket updates and audit logs are immutable from clients.

## Roadmap

Next production slices are Cloud Functions for ticket numbering/notifications, media upload compression, complete technician/manager shells, asset QR scanning, SLA timers, comments, preventive schedules, offline write indicators, admin configuration, emulator security tests, and device-specific visual QA. AI categorization and predictive maintenance remain future work until backed by a real model.

## Screenshots

Add verified Android and iOS captures here after Firebase configuration and device QA.
