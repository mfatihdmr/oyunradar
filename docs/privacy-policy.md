# OyunRadar — Privacy Policy

**Effective date:** December 27, 2026
**Contact:** muhammetfatihdemr@gmail.com
**App:** OyunRadar (`com.fademstudio.oyunradar`), version 1.0.0

## 1. Overview

OyunRadar is a video game discovery and tracking app. It has **no account
system or user-profile backend**. Catalogue requests use the Cloudflare Worker
proxy described in section 3. It does not collect personal data beyond what is
described below.

## 2. Data stored only on your device

The following data stays on your device in local storage:

- Your library: favourites, wishlist, played games and history
- Your personal ratings and notes
- Search history and app preferences (theme, language, filters)
- An offline cache of catalogue data from RAWG (clearable in Settings)
- Release reminders for wishlisted games, scheduled locally on your device
  (no data is sent anywhere to create or deliver them)

You can also export your library (favourites, wishlist, played games,
ratings, notes, history and game snapshots) as a JSON file from
**Settings > Export library**, and merge a previous export back with
**Settings > Import library**. Exports stay under your control; the app never
uploads them anywhere.

Use **Settings > Reset library** to remove library and history data, **Settings >
Clear cache** to remove cached catalogue data, or uninstall the app to remove
all locally stored app data.

None of this data is uploaded to an OyunRadar account. Catalogue queries and
technical request data are sent as described in section 3.

## 3. Catalogue requests (RAWG proxy)

Game data is fetched from RAWG through a Cloudflare Worker proxy operated by
the developer. Requests to the proxy carry:

- The catalogue query itself (search terms, filters, paging)
- Your IP address, processed by Cloudflare's edge as with any web request

The proxy forwards requests to api.rawg.io. It stores no user profiles and
keeps no per-user history. RAWG's own terms and privacy policy apply to the
upstream data:
https://rawg.io/privacy-policy

## 4. Advertising (Google AdMob)

Ads are served by Google AdMob (Google Mobile Ads SDK), including banner and
interstitial formats. The SDK may use:

- A cookie-like advertising identifier
- Approximate location (country-level)
- Device and model information

These are governed by Google's privacy policy:
https://policies.google.com/privacy

You can:

- Answer Google's consent form when it appears (required in some regions,
  e.g. the EEA and UK, before ads can be shown)
- Open ad privacy and consent options in the app when available
  (**Settings > Ads > Ad privacy options**)
- Reset your advertising id via Android Settings > Google > Ads

Where consent regulations apply, ads are only requested after you grant
consent; where they do not, the app shows ads to keep it free. Ads cannot be
disabled inside the app itself.

## 5. Crash diagnostics (Firebase Crashlytics)

In release builds the app reports crashes and non-fatal errors to Google
Firebase Crashlytics so stability problems can be fixed. Reports contain the
stack trace, the app version, device model and OS version. They do **not**
contain your library, ratings, notes, search terms or any personal data, and
Crashlytics collection is disabled in debug builds. Reports are governed by
Google's privacy policy: https://policies.google.com/privacy

## 6. Permissions

The app requests **internet access** in its Android manifest and, if you
enable wishlist release reminders, the **notification permission** used to
schedule those local alerts. The AdMob SDK may also use the device advertising
ID where permitted. The app never requests
location, camera, contacts, microphone, or storage permissions. Video trailers
play inside the app and do not access your camera or microphone.

## 7. Children's privacy

The app is intended for general audiences and is not directed at children. Ad
requests use a **PG maximum content rating**, and Google's advertising policies
still apply.

## 8. Data deletion

Because all personal data is stored only on your device, deletion is simple:
use **Settings > Reset library** for library and history data, **Settings >
Clear cache** for cached catalogue data, or uninstall the app to remove all
locally stored app data. No server-side copy exists to delete. If you have
questions, contact muhammetfatihdemr@gmail.com.

## 9. Changes

If this policy changes, the updated version will be published at this URL and
the effective date above will be revised.
