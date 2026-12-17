# FOXPLAY

FOXPLAY is a Flutter game-discovery app targeting Android and Windows, with a dark
interface and an orange fox-inspired identity.

## Current MVP

- Browse a local sample catalog and filter by name, developer, or genre.
- Switch between the catalog and a favorites view persisted on Android and Windows.
- Open game details, including platform, version, size, and review status.
- Responsive layout for phone, tablet, and desktop-sized screens.
- Load catalog metadata from a local JSON asset through a replaceable repository interface.
- Persist a local profile name and platform preference for the catalog.
- Provide local FOXPLAY STUDIO draft creation, validation, persistence and removal.
- Prepare real Firebase Authentication integration through a replaceable account repository.
- Add Firestore and Storage security rules for user data, favorites, drafts, games and APK submissions.
- Add private APK submissions with required pending-review, malware, integrity and admin-review states.
- Add a private APK upload flow with `.apk` validation, size limits and submission status tracking.
- Add server-side administrative review with Cloud Functions and immutable audit records.

Sample titles are clearly marked as demos. They are not verified publications and
cannot be downloaded. FOXPLAY must not present a title as safe until a real review,
file-integrity, and malware-scanning service is integrated.

## Run locally

Install the stable Flutter SDK and enable Android and Windows desktop development.
If the platform runner folders are not present in your checkout, create them once:

```sh
flutter create --platforms=android,windows .
```

Then run:

```sh
flutter pub get
flutter run
flutter test
```

Build an Android APK with `flutter build apk`. A Windows `.exe` build requires a
Windows host with the Flutter Windows toolchain; run `flutter build windows` there.

## Roadmap

1. **Store MVP (current):** responsive catalog, search, categories, details, and favorites.
2. **Service foundation:** API, database, account authentication, developer and admin roles.
3. **Publishing pipeline:** secure upload/storage, APK metadata and permission inspection,
   malware scanning, integrity checks, and auditable human review.
4. **Downloads and library:** signed/validated releases, progress, version history, and
   user library backed by the service.
5. **Payments and community:** integrate a payment provider without storing card data,
   then add ratings, reports, and notifications.

Real authentication, downloads, moderation, and payments are intentionally not
simulated in this client-only starting point.
