# Android build for Pip & Pebble: Star Adventure

This adds an Android app to the site repository. The app is a thin Capacitor wrapper
around the same offline game that is published in `pwa/` - no ads, no analytics, no
network calls, no permissions except INTERNET (needed by the WebView bridge).

## What is in here

| Path | What it is |
| --- | --- |
| `package.json`, `package-lock.json` | Capacitor 9.1.0 toolchain |
| `capacitor.config.json` | appId `com.pipandpebble.staradventure`, webDir `pwa` |
| `pwa/` | the web build the app wraps (same files as the live site) |
| `android/` | the Capacitor Android project, already configured |
| `.github/workflows/android.yml` | builds a signed release APK and AAB on GitHub runners |
| `scripts/make-keystore.sh` | one-time upload keystore generator (run locally, never committed) |

## App settings

- appId / applicationId: `com.pipandpebble.staradventure`
- App name: Pip & Pebble: Star Adventure
- versionName `3.5.1`, versionCode `1` (raise versionCode by 1 for every store upload)
- minSdk 26 (Capacitor 9 minimum), compileSdk 37, targetSdk 36 (Play's rule from 31 Aug 2026)
- Portrait locked, adaptive icon and splash generated from the existing art
- No ad SDK, no analytics, no permissions beyond INTERNET

## Repository secrets the workflow needs

Set these in Settings -> Secrets and variables -> Actions:

- `ANDROID_KEYSTORE_BASE64` - the keystore file, base64 on one line
- `KEYSTORE_PASSWORD` - keystore password
- `KEY_ALIAS` - `pipandpebble`
- `KEY_PASSWORD` - key password (same as the keystore password with the script above)

`scripts/make-keystore.sh` prints all four values once. Run it on a trusted machine,
keep the `.p12` file and the password in a password manager, and never commit either.
Losing the key means no further updates to the same Play listing.

## Running the build

Push to `main` (anything touching `pwa/`, `android/`, `package.json` or the workflow),
or run the workflow manually from the Actions tab. The signed APK and AAB come out as
the `pip-pebble-android` artifact, kept for 30 days.

Local build, if a machine ever has the Android SDK: `npm ci && npx cap sync android &&
cd android && ./gradlew assembleRelease bundleRelease`.

## Notes

- `pwa/` is the copy the app wraps. If you prefer a single source of truth, GitHub Pages
  can serve from a `/docs` folder, so the site files could live there and `webDir` could
  point at `docs` instead.
- The service worker and manifest in `pwa/` are inert inside the app; the assets are
  loaded from the APK itself.
- Bump `versionCode` in `android/app/build.gradle` before every store upload; stores
  reject a build that reuses one.
