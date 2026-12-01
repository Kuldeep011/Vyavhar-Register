# व्यवहार रजिस्टर (Vyavhar Register)

An offline-first, Hindi-first Android app for Indian families to record social-event gifts and shagun (**आया** / Received and **गया** / Given) across Shaadi, Tilak, Bhaat, Mundan, and Grih Pravesh.

## Architecture & Tech Stack
- **Flutter / Dart** (null-safe, Material 3, edge-to-edge, predictive back)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Database:** SQLite via `drift` + `sqlite3_flutter_libs` (indexed queries, paginated lists for 5,000+ entries)
- **Localization:** Hindi (`hi`, default) & English (`en`) via ARB (`lib/l10n/`)
- **Exports:** PDF (bundled `NotoSansDevanagari` TTF) & UTF-8 BOM CSV via `pdf` + `share_plus`
- **Backup & Restore:** Android Storage Access Framework (SAF) via `file_picker` (zero broad storage permissions)
- **App Lock:** Optional Biometric / Device PIN via `local_auth`
- **Monetization:** Google Mobile Ads + UMP Consent SDK (`google_mobile_ads`) & Google Play Billing (`in_app_purchase`) for one-time `vyavhar_pro` unlock

## Setup & Build

### 1. Prerequisites
- Flutter stable SDK (`flutter --version`)
- Android SDK Platform 36 (`compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`)
- Java 17+ (`keytool` for signing)

### 2. Install & Generate Code
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

### 3. Run Tests & Static Analysis
```bash
flutter analyze
flutter test
```

### 4. Release Signing Setup
> **IMPORTANT:** Never commit `android/key.properties` or `*.jks` files to version control (already listed in `.gitignore`). Keep a secure backup of your upload keystore!

If generating a new keystore:
```bash
keytool -genkeypair -v -keystore android/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Create `android/key.properties`:
```properties
storePassword=<YOUR_STORE_PASSWORD>
keyPassword=<YOUR_KEY_PASSWORD>
keyAlias=upload
storeFile=../upload-keystore.jks
```

### 5. Before Publishing to Google Play
1. Replace `com.placeholder.vyavhar_register` in `android/app/build.gradle.kts` (`namespace` & `applicationId`) and `MainActivity.kt` with your final package name.
2. Replace the test AdMob App ID in `android/app/build.gradle.kts` (`manifestPlaceholders["admobAppId"]`) and `AppConstants.releaseBannerAdUnitId` in `lib/core/constants/app_constants.dart` with your real AdMob IDs.
3. Host `store/privacy_policy.html` on HTTPS and update `AppConstants.privacyPolicyUrl`.
4. Create the one-time in-app product `vyavhar_pro` in Google Play Console.

### 6. Build Signed Release AAB
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`
