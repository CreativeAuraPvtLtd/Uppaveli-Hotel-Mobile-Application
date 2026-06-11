# Configuration Reference

## Project Info

| | |
|---|---|
| Package | `com.uppuveli.app` |
| Framework | Flutter (Dart SDK >=3.3.0) |
| Version | `1.0.6+12` |
| State management | Riverpod (`flutter_riverpod` + `riverpod_generator`) |
| Backend | Firebase (Firestore, Auth, Storage, FCM, App Check, Cloud Functions) |
| Platforms | Android, iOS, macOS, Web, Windows, Linux |

## Placeholders to Replace

All secrets have been stripped. Search for `YOUR_` to find every placeholder:

| Placeholder | File(s) | What to put |
|---|---|---|
| `YOUR_*_API_KEY` | `firebase_options.dart` | From `flutterfire configure` |
| `YOUR_*_APP_ID` | `firebase_options.dart`, `firebase.json` | From `flutterfire configure` |
| `YOUR_FIREBASE_PROJECT_ID` | `.firebaserc`, `firebase.json`, `firebase_options.dart` | Your Firebase project ID |
| `YOUR_KEYSTORE_PASSWORD` / `YOUR_KEY_PASSWORD` | `android/key.properties` | Your keystore credentials |
| `YOUR_ANDROID_SDK_PATH` / `YOUR_FLUTTER_SDK_PATH` | `android/local.properties` | Auto-populated by Android Studio |
| `YOUR_IOS_OAUTH_CLIENT_ID` | `ios/Runner/Info.plist` | `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` |
| `YOUR_APPLE_TEAM_ID` | `ios/Runner.xcodeproj/project.pbxproj` | Apple Developer Team ID |
| `YOUR_ADMIN_UID_HERE` | `functions/seed-admins.js` | Firebase Auth UID of your admin user |
| `YOUR_ADMIN_EMAIL@example.com` | `functions/index.js` | Admin notification email |
| `YOUR_RECAPTCHA_V3_SITE_KEY` | `lib/main.dart` | reCAPTCHA key for App Check (optional) |
| `YOUR_STRIPE_PUBLISHABLE_KEY` | `lib/main.dart` | Stripe key (commented out, unused) |

Fastest path: run `flutterfire configure --project=YOUR_PROJECT_ID` — this regenerates `firebase_options.dart`, `google-services.json`, and `GoogleService-Info.plist` in one shot.

## Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Firebase deploy:

```bash
firebase login
firebase use YOUR_PROJECT_ID
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

Seed data:

```bash
cd functions && npm install
node seed-admins.js
node seed-app-version.js
```

## Android

### Signing

Generate a new keystore (never commit the `.jks` file):

```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks \
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Update `android/key.properties` with real passwords.

Register SHA-1/SHA-256 fingerprints in Firebase Console (Project Settings > Android app) for Google Sign-In:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android
keytool -list -v -keystore android/app/upload-keystore.jks -alias upload
```

### Build config

- Namespace/App ID: `com.uppuveli.app`
- Java 11, core library desugaring enabled
- ProGuard rules in `android/app/proguard-rules.pro`

## iOS

### Signing

Set `YOUR_APPLE_TEAM_ID` in `project.pbxproj`. Bundle ID: `com.uppuveli.app`.

### Info.plist

- `GIDClientID` and `CFBundleURLSchemes` must match `GoogleService-Info.plist` values
- `NSCameraUsageDescription` / `NSPhotoLibraryUsageDescription` — profile photo
- `UIBackgroundModes` — `remote-notification`

### Apple Sign-In

Enable "Sign in with Apple" capability in Xcode and Apple Developer portal. Configure in Firebase Console with Team ID and Service ID.

### Pods

```bash
cd ios && pod install && cd ..
```

## Cloud Functions

Location: `functions/`. Runtime: Node.js 18, `firebase-functions` v5.

| Function | Trigger | Action |
|---|---|---|
| `sendBookingConfirmation` | `onCreate` `/bookings/{id}` | Email to guest + admin via `/mail` collection |
| `sendPushNotification` | `onCreate` `/notifications/{id}` | FCM multicast to all `/user_tokens` |

Requires **Trigger Email from Firestore** extension — install from Firebase Console, configure SMTP, set collection path to `mail`.

## Push Notifications

- `PushNotificationService` handles FCM init, token registration to `/user_tokens`, and token refresh
- iOS: upload APNs key to Firebase Console > Cloud Messaging
- Android: no extra config beyond `google-services.json`

## State Management (Riverpod)

Key providers in `lib/core/providers/`:

| Provider | Purpose |
|---|---|
| `authProvider` | Auth state, sign-in/out |
| `bookingProvider` | Booking flow state |
| `userProvider` / `userDisplayNameProvider` | User profile from Firestore |
| `notificationProvider` | Hotel notifications |
| `themeProvider` | `AppColors` — primary gold `#D4AF37` |

Other providers: room, spa, activity, restaurant, menu, beverage, dining menu, spa menu, favorites, search, pricing, connectivity, onsite location.

Regenerate after modifying annotated providers: `dart run build_runner build --delete-conflicting-outputs`

## Build

```bash
flutter build apk --release          # Android APK
flutter build appbundle --release     # Play Store bundle
flutter build ios --release           # iOS
flutter build web --release           # Web
```

## External URLs

| What | Where |
|---|---|
| Booking WebView URL | `lib/pages/webview_bookingP.dart` |
| App Store / Play Store URLs | `lib/core/services/version_check_service.dart` |
| Delete account form | `lib/pages/editProfileP.dart` — `_deleteAccountFormUrl` |

Update the Firestore doc `app_versions/current` after each release.

## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── core/
│   ├── data/          # Static data
│   ├── models/        # Firestore models
│   ├── providers/     # Riverpod providers
│   ├── services/      # Business logic
│   ├── utils/
│   └── widgets/       # Shared UI
└── pages/             # Screens

functions/             # Cloud Functions (Node.js)
firestore.rules        # Firestore security rules
firestore.indexes.json # Composite indexes
storage.rules          # Storage security rules
```
