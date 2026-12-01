# Google Play Pre-Launch Policy & Quality Checklist — Vyavhar Register

| # | Requirement | Status | Evidence |
|---|---|---|---|
| 1 | **Target SDK / Compile SDK** | **PASS** | `compileSdk = 36`, `targetSdk = 36` (Android 16, mandatory from Aug 31, 2026) in `android/app/build.gradle.kts`. `minSdk = 24`. |
| 2 | **Signed Release AAB** | **PASS** | Built `build/app/outputs/bundle/release/app-release.aab` signed with `android/upload-keystore.jks` via `android/key.properties` (excluded from git in `.gitignore`). Verified via `jarsigner -verify`. |
| 3 | **64-bit & 16 KB Page Size Support** | **PASS** | AAB includes `arm64-v8a`, `armeabi-v7a`, `x86_64` (`libapp.so`, `libflutter.so`, `libsqlite3.so`, `libdartjni.so`), `sqlite3_flutter_libs: 0.5.42`, and `packaging { jniLibs { useLegacyPackaging = false } }`. |
| 4 | **Minimal Permissions** | **PASS** | `AndroidManifest.xml` declares only `INTERNET`, `ACCESS_NETWORK_STATE`, `AD_ID` (AdMob), `com.android.vending.BILLING` (IAP), `USE_BIOMETRIC` (App Lock). Zero Contacts, SMS, Location, Call Log, or Storage permissions. |
| 5 | **SAF & Share Intents** | **PASS** | Backup/Restore uses `file_picker` (Android SAF `ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`); PDF/CSV export uses `share_plus` system share sheet. |
| 6 | **Privacy Policy** | **PASS** | `assets/legal/privacy_policy.md` (in-app offline viewer) & `store/privacy_policy.html` (hosting-ready) disclose local-only storage, AdMob Advertising ID, and contact email. |
| 7 | **Data Safety Form** | **PASS** | `store/play_console_declarations.md` matches actual SDKs (`google_mobile_ads` + `in_app_purchase`) and zero-backend architecture. |
| 8 | **Not Directed to Children** | **PASS** | Target age 18+, Designed-for-Families NOT enabled, IARC content rating answers prepared in `store/play_console_declarations.md`. |
| 9 | **Original Assets & No Trademarks** | **PASS** | Original `store/app_icon_512.png`, `mipmap-*/ic_launcher.png`, `store/feature_graphic_1024x500.png`, and `store/screenshots/` generated without third-party logos. |
| 10 | **R8 Minify & Resource Shrinking** | **PASS** | `isMinifyEnabled = true`, `isShrinkResources = true` in `android/app/build.gradle.kts` with `proguard-rules.pro` (verified release APK launch on physical device `FI69PRBU49JRKF4L` with zero `AndroidRuntime`/`flutter` errors). |
| 11 | **Edge-to-Edge & Predictive Back** | **PASS** | `enableEdgeToEdge()` in `MainActivity.kt`, `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` in `main.dart`, `android:enableOnBackInvokedCallback="true"` in `AndroidManifest.xml`. |
| 12 | **AdMob & UMP Consent & Safe Placement** | **PASS** | `AdsService` integrates Google UMP Consent SDK (`ConsentInformation` / `ConsentForm`). Banner ad (`SafeBannerAd`) is hidden on `EntryFormScreen`, hidden when Pro is active, and never covers buttons. |
| 13 | **IAP & Restore Purchase** | **PASS** | `IapService` integrates `in_app_purchase` (`vyavhar_pro`), with Upgrade and Restore Purchase buttons in both `ProUpgradeDialog` and `SettingsScreen`. |
| 14 | **Static Analysis & Tests** | **PASS** | `flutter analyze` passed with 0 issues; `flutter test` passed all 5 unit & widget tests (including 5,000-entry performance benchmark). |
| 15 | **Before Final Play Upload (Action for Developer)** | **INFO** | Replace `com.placeholder.vyavhar_register` with final package name, replace test AdMob IDs with live IDs, and host `store/privacy_policy.html` at an HTTPS URL. |
