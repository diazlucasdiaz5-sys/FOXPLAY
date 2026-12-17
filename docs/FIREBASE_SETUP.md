# Firebase setup

Configure a real Firebase project before enabling cloud features.

1. Create the project and register Android and Windows applications.
2. Install FlutterFire CLI and run `flutterfire configure`.
3. Place Android credentials only in `android/app/google-services.json`.
4. Use generated Firebase options for Windows; do not add service-account keys to
   the app or repository.
5. Enable Email/Password authentication.
6. Create Firestore and Storage databases in a production region.
7. Deploy rules with:

```sh
firebase deploy --only firestore:rules,storage
```

Create the initial admin by setting a custom role field from a trusted server
process. The client must never grant itself the `admin` role.

APK files are private submissions until an authorized process publishes a reviewed
artifact. Firebase rules enforce ownership and size/type limits, but must be paired
with malware scanning and cryptographic integrity checks before distribution.

## Administrator access

Grant administrator access from a trusted server or Firebase Admin SDK only. Set
either a custom claim named `admin` to `true`, or set the user's Firestore profile
role to `admin`. Never expose a client action that lets a user change their role.

Deploy moderation functions with:

```sh
cd functions
npm install
firebase deploy --only functions
```

The review function rejects approval unless both `integrityStatus` and
`malwareStatus` are set to `approved`. The action is written to an immutable
server-audited `adminAudit` collection.
