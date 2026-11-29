# OyunRadar

Game discovery app for Android built on Flutter and the RAWG video game database.
Browse the catalogue, search, filter, read reviews and achievements, and keep a
local library of favourites, wishlist, played games and history. Turkish and
English ship in the box; AdMob (banner, interstitial, rewarded) funds it.

---

## 1. Architecture

```
lib/
  main.dart              binding, orientation lock, async init, provider overrides
  app.dart               MaterialApp.router + TestHarness
  router.dart            go_router: 5 shell tabs + /games, /game/:idOrSlug, /gallery, /reviews
  ads/                   AdMob initialisation, banner / interstitial / rewarded slots
  core/
    config/              AppConfig — every --dart-define switch lives here
    network/             RawgClient (dio + queue + cache), ResponseCache, ApiException
    storage/             LocalStore — SharedPreferences-backed user data
    theme/               Material 3 dark-first theme + Palette
    utils/               HtmlText, Fmt, RawgImage, BuildContext extensions
  data/
    models/              RAWG payloads: games, media, references, pages, GameQuery
    rawg_repository.dart one typed method per endpoint + the home shelf definitions
  state/                 Riverpod providers, settings, library, list targets
  l10n/                  app_en.arb, app_tr.arb + generated AppLocalizations
  ui/
    screens/             explore, search, browse, library, settings, list, detail, gallery, reviews
    widgets/             game cards, list view, filter sheet, sort menu, remote image, state views
```

**Data flow.** A screen watches a Riverpod provider → the provider calls
`RawgRepository` → `RawgClient` checks the two-tier cache (memory, then disk) →
only cache misses hit the network through a single-lane queue.

**Quota model.** A RAWG key allows roughly 20 requests/minute and 1000/day. The
client enforces `AppConfig.minRequestGap` (320 ms), retries with backoff, parks
for a cooldown after a 429, and serves stale cache while offline. The Cloudflare
Worker in `../proxy` adds edge caching and key rotation on top, so a few hundred
installs do not exhaust one key.

## 2. The API key never ships

The RAWG key is a server secret. It lives in the Worker's `RAWG_API_KEYS`
secret and is **never** compiled into the APK.

- Release builds point `RAWG_BASE_URL` at the Worker. When that value is set,
  `AppConfig.directApiKey` returns `null` and the client only sends
  `X-Proxy-Token` plus its `X-Device-Id` installation id.
- `RAWG_API_KEY` is a development convenience for hitting `api.rawg.io`
  directly; leave it out of release builds.
- `RawgClient` recursively strips any `key=<secret>` from cached payloads, so a
  key echoed back inside a URL cannot end up in on-device storage or logs.

Deploy and verify the Worker first: see `../proxy/DEPLOY.md`.

## 3. Build and run

```bash
flutter pub get
flutter gen-l10n                 # regenerates lib/l10n/generated (also runs on build)
flutter run                      # debug on a device or emulator
```

Without backend defines the app stays in local-library mode: Explore shows saved
games and Search only searches device snapshots. Use one of the commands below to
enable the live catalogue.

Debug run against the Worker:

```bash
flutter run \
  --dart-define=RAWG_BASE_URL=https://<worker>.<account>.workers.dev/api \
  --dart-define=RAWG_PROXY_TOKEN=<same value as the PROXY_TOKEN secret>
```

Debug run straight against RAWG (development only):

```bash
flutter run --dart-define=RAWG_API_KEY=<your rawg key>
```

### Configuration switches

All of them are `--dart-define` values read in `lib/core/config/app_config.dart`.

| Key | Purpose | Default |
| --- | --- | --- |
| `RAWG_BASE_URL` | Worker base URL, ends in `/api` | empty → `api.rawg.io` |
| `RAWG_PROXY_TOKEN` | Value sent as `X-Proxy-Token` | empty (no header) |
| `RAWG_API_KEY` | Dev-only direct key | empty |
| `ADMOB_APP_ID` | AdMob application id | Google test id |
| `ADMOB_BANNER` | Bottom banner unit | Google test id |
| `ADMOB_INLINE` | Medium-rectangle banner between content rows | Google test id |
| `ADMOB_INTERSTITIAL` | Interstitial unit | Google test id |
| `ADMOB_REWARDED` | Rewarded unit ("hide ads for 3 days") | Google test id |
| `SUPPORT_EMAIL` | Settings → support (`mailto:`) | empty |
| `PRIVACY_POLICY_URL` | Settings → privacy policy | empty |
| `TERMS_URL` | Settings → terms | empty |
| `PLAY_STORE_ID` | Used by Rate and Share | `com.fademstudio.oyunradar` |

The AdMob application id also has to reach `AndroidManifest.xml`. It is injected
from Gradle so it is declared once:

```bash
flutter build appbundle --release \
  -PADMOB_APP_ID=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY \
  --dart-define=RAWG_BASE_URL=https://<worker>.<account>.workers.dev/api \
  --dart-define=RAWG_PROXY_TOKEN=<token> \
  --dart-define=ADMOB_APP_ID=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY \
  --dart-define=ADMOB_BANNER=ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ \
  --dart-define=ADMOB_INLINE=ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ \
  --dart-define=ADMOB_INTERSTITIAL=ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ \
  --dart-define=ADMOB_REWARDED=ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ \
  --dart-define=SUPPORT_EMAIL=support@example.com \
  --dart-define=PRIVACY_POLICY_URL=https://example.com/privacy \
  --dart-define=TERMS_URL=https://example.com/terms \
  --dart-define=PLAY_STORE_ID=com.fademstudio.oyunradar
```

Release `assemble`/`bundle` tasks reject a missing or test `ADMOB_APP_ID` Gradle
property and incomplete keystore settings. Release startup also validates every
Dart define through `AppConfig.releaseIssues`, including the HTTPS proxy, token,
production ad units, support email, legal URLs and store id.
`AppConfig.usingTestAds` is true when any Google test id is still in place —
check it before uploading; test ids earn nothing and using production ids in
test traffic violates the AdMob policy.

### Release signing

Create `android/keystore.properties` (git-ignored, together with `android/keystores/`):

```properties
storeFile=../keystores/oyunradar.jks
storePassword=...
keyAlias=oyunradar
keyPassword=...
```

`storeFile` resolves against `android/app/`, so `../keystores/...` points at
`android/keystores/`. `android/app/build.gradle.kts` always uses the `release`
signing config for release builds and fails if the keystore or any required
property is missing; it never silently falls back to the debug key. Debug builds
are unaffected.

Generate the upload keystore once:

```bash
keytool -genkeypair -v -keystore android/keystores/oyunradar.jks \
  -alias oyunradar -keyalg RSA -keysize 2048 -validity 10000
```

## 4. Ads

| Placement | Where | Rule |
| --- | --- | --- |
| Banner | Bottom of every shell tab | Adaptive anchored size, rebuilt on rotation |
| Inline banner | Medium-rectangle slots on Explore, in the library list and on the detail screen | Loaded per slot, disposed with the widget |
| Interstitial | Leaving a game detail screen | At most once per 4 minutes and once per 4 detail views |
| Rewarded | Settings → "Hide ads" | Grants a 3-day ad-free window, stackable |

Ads disappear entirely when the user turns the switch off in Settings, when the
rewarded window is active, or in low-data mode.

## 5. Localisation

- Source of truth: `lib/l10n/app_en.arb` and `lib/l10n/app_tr.arb` (272 keys,
  kept at parity).
- Language follows the device by default and can be pinned to Turkish or English
  in Settings; the change applies immediately, no restart.
- Dates, numbers and compact counters go through `Fmt` with the active locale tag.
- RAWG returns translated tag rows for the same slug; `GameSummary` keeps the
  English one so chips are never duplicated.

## 6. Tests

```bash
flutter analyze lib test
flutter test
flutter test test/widget/explore_screen_test.dart --dart-define=RAWG_BASE_URL=https://example.invalid/api
```

- `test/core` — HTML cleanup, locale formatters, CDN resize URLs, `LocalStore`
  (including corrupt-storage and cap behaviour), `ResponseCache` and cache access
  without backend configuration.
- `test/data` — `GameQuery` request mapping and client-side refinement, RAWG
  payload parsing, review query routing, offline snapshots, page arithmetic.
- `test/state` — deep-link round trips for list targets, personalised recommendation
  queries, library and settings notifiers.
- `test/widget` — rating badge, game tile, empty states, TR/EN rendering, the
  review platform filter, and Explore's local/catalogue states on a narrow screen.

## 7. Tooling

```powershell
powershell -ExecutionPolicy Bypass -File tool/make_icon.ps1   # re-renders assets/icon/*.png
dart run flutter_launcher_icons                               # writes the Android mipmaps
```

The launcher art is generated by `tool/make_icon.ps1` with System.Drawing, so
the repository carries no binary source asset.

## 8. Privacy

The app stores favourites, ratings, notes and history on the device only. There
is no account, no analytics SDK and no server of our own beyond the RAWG proxy,
which sees requests and an installation id. AdMob collects under its own policy,
which is why `PRIVACY_POLICY_URL` must be set to a real page before release and
declared in the Play Console data-safety form.

## 9. Android toolchain

| Component | Version | Where |
| --- | --- | --- |
| Android Gradle plugin | 8.9.1 | `android/settings.gradle.kts` |
| Gradle wrapper | 8.11.1 | `android/gradle/wrapper/gradle-wrapper.properties` |
| Kotlin | 2.1.0 | `android/settings.gradle.kts` |
| compileSdk / targetSdk | 36 | `android/app/build.gradle.kts` |
| NDK | 27.0.12077973 | `android/app/build.gradle.kts` |
| minSdk | 23 | `android/app/build.gradle.kts` (AdMob requires 23) |

`androidx.core` 1.18 (pulled in by the current plugin set) refuses to build
below AGP 8.9.1 and compileSdk 36, so these are pinned explicitly instead of
inheriting `flutter.compileSdkVersion`.

## 10. Release checklist

Everything above this line is code and can be verified locally. These steps
touch Google's servers, so they are done by hand:

1. Deploy the Worker (`../proxy/DEPLOY.md`) and confirm `/health` plus a
   `X-Cache: HIT` on a repeated request.
2. Create the upload keystore and `android/keystore.properties`.
3. In AdMob create the app plus an anchored banner, a medium-rectangle inline
   banner, an interstitial and a rewarded unit; record all ids.
4. Build the release bundle with every `--dart-define` filled in, then check
   `AppConfig.usingTestAds` is false and `AppConfig.releaseIssues` is empty at
   runtime.
5. Upload the AAB to Play Console internal testing; install on a real device and
   verify search, detail, gallery, trailer playback, library persistence across a
   restart, the personalised shelf, review platform filters, language switching,
   consent/privacy options and the rewarded ad.
6. Play Console store listing: title, short and full description, screenshots
   taken from the running app, category (**Tools**, subject to the current Play
   Console options — the app discovers and tracks games rather than being one),
   relevant tags if offered, launcher icon (`assets/icon/app_icon.png`), feature
   graphic, default language Turkish with English added.
7. Play Console policy forms: privacy policy URL, data safety declaration
   (device-only storage, AdMob advertising identifiers), ads declaration,
   content rating questionnaire, target audience and app access.
8. Only after the above are approved: promote from internal → closed → open
   testing → production.

