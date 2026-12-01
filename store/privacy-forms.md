# Privacy forms — copy/paste answers

Draft for the Google Play **Data safety** form and the App Store **App Privacy**
labels. Keep it in sync with the build you upload: the release currently ships
with **Sentry disabled** (`SENTRY_DSN` empty) and **push not configured**
(no `google-services.json` / APNs key). If either changes, update these answers
and the privacy policy before submitting.

Legal docs:

- Privacy policy: https://moras98.github.io/amateur_tournaments/privacy-policy/
- Account deletion: https://moras98.github.io/amateur_tournaments/account-deletion/
- Terms: https://moras98.github.io/amateur_tournaments/terms-and-conditions/

Contact: **a.morascastro@gmail.com**

---

## Google Play — Data safety

### Overview answers

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (HTTPS to Supabase, Sentry, OpenStreetMap and the stores) |
| Do you provide a way for users to request that their data be deleted? | **Yes** |
| Account deletion URL | `https://moras98.github.io/amateur_tournaments/account-deletion/` |
| Is data sold? | **No** |
| Is data used for advertising or marketing? | **No** |
| Is data used for personalization? | **No** |

### Data types

| Data type | Collected | Shared | Optional | Purposes | Notes |
|---|---|---|---|---|---|
| Name | Yes | No | No | App functionality, Account management | Profile name; organizer name is public. |
| Email address | Yes | No | No | App functionality, Account management | Login and account recovery. |
| User IDs | Yes | No | No | App functionality, Analytics | Supabase user id; analytics events are tied to it but contain no name/email/phone. |
| Phone number | Yes | No | Yes | App functionality | Optional contact channel; visible to organizers of events the player joins. |
| Other info (date of birth, gender, sports) | Yes | No | Gender/sports optional; birth date required | App functionality | Birth date enforces 18+; never public. |
| Approximate location | Yes | Yes — OpenStreetMap (reverse geocoding) | Yes | App functionality | Used on-device for distance/order; coordinates are sent to Nominatim only when the user picks a venue/address. Not stored by us. |
| Precise location | Yes | Yes — OpenStreetMap (reverse geocoding) | Yes | App functionality | Same as above. |
| Photos | Yes | No | Yes | App functionality | Tournament banner uploaded by the organizer; profile photo comes from Google/Apple. |
| User-generated content (tournaments, inscriptions) | Yes | No | No | App functionality | Events, venues, team names and sign-up requests. |
| Reports (UGC moderation) | Yes | No | Yes | App functionality, Safety | Reporter user id, reported tournament/organizer, reason and optional note; reviewed internally, never public. |
| App interactions (product events) | Yes | No | No | Analytics | Event name + non-sensitive properties (sport, format, spots); no names, phones, emails or event text. |
| Device or other IDs | Yes | No | Yes | App functionality | APNs/FCM push token, only if notifications are accepted; deleted on sign-out/account deletion. |
| Crash logs / diagnostics | **No in this build** | No | — | — | Sentry is disabled while `SENTRY_DSN` is empty. If you add a DSN, declare **Crash logs** and **Diagnostics** with the *Diagnostics* purpose. |

### Shared with

| Recipient | Data | Purpose |
|---|---|---|
| Supabase | Account, content, analytics, push token | Backend, auth, storage, realtime |
| OpenStreetMap / Nominatim | Coordinates for reverse geocoding | App functionality (address lookup) |
| Google / Apple | Login identity, push token, purchase status | Sign-in, push delivery, subscriptions |
| Sentry | Crash logs and diagnostics | Only if `SENTRY_DSN` is configured |

Not shared for advertising. No data broker. No sale.

### Deletion

- In-app: **Profile → Delete account** (two confirmations).
- Web: account-deletion URL above.
- Deleted immediately: profile, tournaments, banners, inscriptions, push
  tokens, analytics rows tied to the user id, and moderation reports filed by
  the user (the cascade removes them). A small local block list lives only on
  the device and disappears on uninstall.
- Backups rotate out within 30 days.

---

## App Store — App Privacy labels

**Tracking:** No. The app does not track users across apps/websites and does
not use ATT.

**Data used to track you:** none.

**Data linked to you:**

| Category | Data | Purposes |
|---|---|---|
| Contact Info | Name, email address, phone number | App Functionality |
| User Content | Photos (tournament banner, profile photo), other user content (tournaments, inscriptions) | App Functionality |
| Identifiers | User ID, device ID (push token) | App Functionality, Analytics |
| Usage Data | Product interaction (tournament created, sign-up requested/confirmed) | Analytics |
| Diagnostics | Crash data / performance data | Only if Sentry is configured |

**Data not linked to you:**

| Category | Data | Purposes |
|---|---|---|
| Location | Coarse and precise location | App Functionality (distance/order and reverse geocoding) |

**Data not collected:** financial info (payments stay in Google Play/App
Store / off-app), health and fitness, contacts, messages, browsing history,
search history, sensitive info.

The in-app `ios/Runner/PrivacyInfo.xcprivacy` covers the required-reason APIs
and the same collected types; keep it aligned if you add a new SDK.
