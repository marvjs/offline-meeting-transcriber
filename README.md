# Meeting Notes

**Record conversations. Review transcripts. Capture decisions.**

Meeting Notes is a local-first meeting recorder and transcription workspace for Android and iOS. It supports phones and tablets in portrait and landscape, with responsive layouts. Chrome is a development preview, not a production platform. No user account or developer-operated backend is required.

## What the app does

- First-launch onboarding, local language selection and replayable introduction.
- Meeting library, search, recording consent, audio recording, pause/resume and playback.
- On-device multilingual Whisper transcription after the initial model download, timestamped text, manual speaker labels and corrections, decision/action tags.
- Selectable transcript sections, formatted PDF, plain-text and separate audio export.
- Local meeting storage and passphrase-encrypted notes/metadata backup and restore. Audio is not included in notes backups; export it separately.
- Light/dark appearance, adaptive navigation, five interface languages (English, French, Spanish, German, Portuguese), and 99 speech-language choices plus Auto. Speech recognition quality varies by language and device. Speaker labels are manual, not automatic diarization.
- Daily limits, Pro upgrade, restore purchases and consent-gated library banner ads.

## Developer setup

Use the generated `offline-meeting-transcriber` project. Flutter with compatible Dart SDK (the local packages require at least Dart 3.11.5), Python 3 and native mobile build tools are required. For iOS, use macOS/Xcode. The app targets Android API 24+ and iOS 15.6+; verify actual Gradle/iOS deployment settings and plugin compatibility before releasing.

```powershell
flutter pub get
flutter gen-l10n
flutter run -d chrome -t lib/main/main_development.dart --dart-define=USE_FAKE_PURCHASE_CLIENT=true
```

Chrome simulates mobile-only services for low-resource development. Fake purchase prices and ads are not live, and audio is simulated. The preview does not validate native microphone, Whisper, store, or ad SDK integration. Never publish with `USE_FAKE_PURCHASE_CLIENT=true`.

## Localizations

All new UI copy must use generated `AppLocalizations` values (including labels, validation, errors, semantic labels, onboarding and paywalls). The speech language catalogue is independent of the UI locale. Edit `lib/l10n/arb/app_*.arb` in all five locales, preserve placeholders, then run:

```powershell
flutter gen-l10n
python -X utf8 tool/check_meeting_localization.py
```

The checker covers key parity, nonempty values and common direct UI literals; it is not a full AST/runtime audit. Review every reachable UI in each language. Native app names and microphone prompts use localized platform resources; localized store listings are configured separately in Play Console and App Store Connect.

## Artwork and branding

The waveform identity uses ink blue, violet and lavender. Source: `tool/generate_meeting_artwork.py` (Python standard library only; no Pillow, API or font downloads). The three original Dart entry points delegate to this single source. The artwork is text-free so it can be reused across locales without embedding English. There are no generated screenshots or fabricated product claims.

| Asset | File | Size |
|---|---|---|
| Launcher master | `assets/launcher/app_icon.png` | 1024 x 1024, opaque |
| Android adaptive foreground | `assets/launcher/app_icon_adaptive.png` | 1024 x 1024, transparent |
| Google Play icon | `assets/store/play_store_icon.png` | 512 x 512, opaque |
| Google Play feature graphic | `assets/store/feature_graphic.png` | 1024 x 500, opaque RGB |
| Regular splash (light/dark) | `assets/splash/splash_logo_{light,dark}.png` | 1024 x 1024, transparent |
| Android 12+ splash (light/dark) | `assets/splash/splash_icon_android12_{light,dark}.png` | 1152 x 1152, transparent |

Regenerate all source artwork with `python -X utf8 tool/generate_meeting_artwork.py all`, or run individual existing entry points:

```powershell
dart run tool/generate_app_icon.dart
dart run tool/generate_splash_assets.dart
dart run tool/generate_feature_graphic.dart
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Each Dart script accepts an optional output path (directory for splash). The icon script also regenerates the adaptive foreground and Play icon at their default paths. The pre-generated source PNGs are checked in; only the last two commands are needed to regenerate platform resources after installing this branding patch. Chrome receives preview launcher/splash resources too. Windows and macOS desktop icon generation are disabled because they are not production targets. The splash uses a symbol only, so no static language is baked in. Check Android 12+, older Android, and iOS light/dark startup on devices; verify launcher masks. Upload the store icon and feature graphic manually; do not upload the adaptive foreground. Use real screenshots for store screenshot slots.

## Subscriptions and monetization

Free daily allowance: three recordings, 30 transcription minutes, two formatted PDF exports. Pro removes these caps and banner ads. Existing data, manual editing and plain data portability are not locked behind Pro. Local limits are not tamper-proof.

`packages/purchase_repository/lib/src/models/models.dart` defines `SubscriptionPlan.none`, `basic`, `plus`, `premium`, and `lifetime`. `AppState.isUserSubscribed` treats every non-`none` value as Pro. `SubscriptionPlanX.parse` matches the first non-none enum name found in the identifier. The entitlement update checks the first active entitlement ID, then falls back to its product ID. No enum or purchase code changes are part of this release branding patch; build_runner is not required.

Suggested production configuration (prices are hypotheses, not hardcoded store prices):

| Product ID | Billing | Suggested USD price | Plan |
|---|---|---:|---|
| `premium_monthly` | Monthly | 4.99 | `premium` |
| `premium_annual` | Annual | 29.99 | `premium` |
| `lifetime` | Non-consumable | 49.00 | `lifetime` (or `premium` when using a shared premium entitlement) |

Configure `premium` as the RevenueCat entitlement, attach the products and expose them in the current offering. Set actual pricing and localized store metadata in the stores. Keep identifiers unambiguous: the existing parser matches substrings in enum order. The current fake client has `basic` (4.99), `plus` (39.99) and `lifetime` (99.99) test products; the two fake subscriptions are both marked `subscription`, not annual. Fake restore uses `premium_entitlement`. These are not production offerings. The current application displays localized store price strings in the live paywall.

### AdMob and release configuration

Set real AdMob application IDs (with `~`, not `/`) in `android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist` (`GADApplicationIdentifier`). Check iOS especially: the original starter used an ad-unit ID here. The branding patch does not modify these IDs. Configure UMP consent and the privacy disclosures. Native adaptive banner requests use Google test units in debug and your configured release banner ID; a banner is eligible only on the idle library surface after completed review and when consent/network/free entitlement permit it. Chrome fake banners are for layout testing only. No interstitial or rewarded placement is added by this app.

Android release build example (substitute real public SDK key and banner unit; configure signing and store version first):

```powershell
flutter build appbundle --release -t lib/main/main_development.dart `
  --dart-define=USE_FAKE_PURCHASE_CLIENT=false `
  --dart-define=REVENUECAT_ANDROID_API_KEY=YOUR_PUBLIC_ANDROID_SDK_KEY `
  --dart-define=ADMOB_ANDROID_BANNER_ID=YOUR_ANDROID_BANNER_UNIT_ID
```

On macOS, build the IPA with `flutter build ipa --release -t lib/main/main_development.dart --dart-define=USE_FAKE_PURCHASE_CLIENT=false --dart-define=REVENUECAT_IOS_API_KEY=YOUR_PUBLIC_IOS_SDK_KEY --dart-define=ADMOB_IOS_BANNER_ID=YOUR_IOS_BANNER_UNIT_ID`. Do not embed secret server keys. Confirm package/bundle identifiers from native project settings, signing, version, app privacy disclosures and store configuration. RevenueCat and AdMob require connectivity; the core local meeting workflow does not after the speech model is downloaded.

## Checks before release

```powershell
flutter analyze lib --no-fatal-infos --no-fatal-warnings
flutter test test/meeting_model_test.dart test/meeting_dialog_test.dart test/meeting_onboarding_test.dart test/meeting_language_test.dart
python -X utf8 tool/check_meeting_localization.py
```

- Test all five UI languages, search languages outside the UI locale set, phone/tablet layouts and large text. Review native language strings separately.
- On Android/iOS devices: onboarding, permission denial, microphone recording, pause/stop, interruption recovery, model download, offline inference, playback, exports, backup/restore and daily limits. PDF fonts for non-Latin scripts require verification.
- Sandbox-test purchase, restore, cancellation, expiry/renewal, offline entitlement behavior, real store prices, and Pro ad removal. Validate UMP and offline/no-fill behavior.
- Verify native launch artwork and signed release builds. No Android/iOS release has been verified by this branding patch.

## Data and project structure

`lib/meeting/` contains the workspace, model, speech implementation, language picker, preview and onboarding. `lib/l10n/arb/` contains translation resources. Existing purchase and user repositories handle entitlements. `tool/` holds reusable artwork and localization tooling. No account or cloud workspace is required. The speech model needs an initial download. Local notes are not a guarantee of encrypted-at-rest storage; encrypted backups are separate from ordinary local storage. Obtain recording consent, review applicable privacy requirements and back up important data before uninstalling.
