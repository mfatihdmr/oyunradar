# OyunRadar — Privacy Policy

**Effective date:** November 29, 2026
**Contact:** muhammetfatihdemr@gmail.com
**App:** OyunRadar (`com.fademstudio.oyunradar`), version 1.0.0

## 1. Overview

OyunRadar is a video game discovery and tracking app. It has **no server of
its own** and requires no account. It does not collect personal data beyond
what is described below.

## 2. Data stored only on your device

The following data stays on your device in local storage and is removed when
you uninstall the app or use the in-app "reset library" option:

- Your library: favourites, wishlist, played games and history
- Your personal ratings, notes and custom lists
- Search history and app preferences (theme, language, filters)
- An offline cache of catalogue data from RAWG (clearable in Settings)

None of this data leaves your device except as anonymous catalogue requests
described in section 3.

## 3. Catalogue requests (RAWG proxy)

Game data is fetched from RAWG through a Cloudflare Worker proxy operated by
the developer. Requests to the proxy carry:

- The catalogue query itself (search terms, filters, paging)
- A random installation id generated on first launch (not linked to your
  identity, used only for rate limiting and abuse prevention)
- Your IP address, processed by Cloudflare's edge as with any web request

The proxy forwards requests to api.rawg.io. It stores no user profiles and
keeps no per-user history. RAWG's own terms and privacy policy apply to the
upstream data:
https://rawg.io/privacy-policy

## 4. Advertising (Google AdMob)

Ads are served by Google AdMob (Google Mobile Ads SDK), including banner,
interstitial and rewarded formats. The SDK may use:

- A cookie-like advertising identifier
- Approximate location (country-level)
- Device and model information

These are governed by Google's privacy policy:
https://policies.google.com/privacy

You can:

- Turn off personalized ads in **Settings > Ads**
- Open ad privacy options (UMP consent) in the app
- Reset your advertising id via Android Settings > Google > Ads

## 5. Permissions

The app only needs **internet access**. It never requests location, camera,
contacts, microphone, or storage permissions. Video trailers play inside the
app and do not access your camera or microphone.

## 6. Children's privacy

The app is rated for general audiences and is not directed at children.
Advertising is configured to exclude children where the platform supports it.

## 7. Data deletion

Because all personal data is stored only on your device, deleting it is
simple: use **Settings > Reset library** inside the app, or uninstall the app.
No server-side copy exists to delete. If you have questions, contact
muhammetfatihdemr@gmail.com.

## 8. Changes

If this policy changes, the updated version will be published at this URL and
the effective date above will be revised.
