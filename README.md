<!-- Lang switch -->

**English** · [Español](./README.es.md)

# Moonphy — Daily Lunar Calendar & One-Card Tarot 🌙🐱

[![Live Site](https://img.shields.io/badge/Live-moonphy.netdan.dev-F882A4?style=for-the-badge&logo=firebase&logoColor=140148)](https://moonphy.netdan.dev)
[![Flutter](https://img.shields.io/badge/Flutter-3.47-4A339F?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Lighthouse](https://img.shields.io/badge/Lighthouse-100%2F100%2F100%2F100-16D9D1?style=for-the-badge&logo=lighthouse&logoColor=140148)](https://pagespeed.web.dev/analysis?url=https%3A%2F%2Fmoonphy.netdan.dev)
[![Firebase Hosting](https://img.shields.io/badge/Hosting-Firebase%20Multi--Site-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](./firebase.json)
[![Security](https://img.shields.io/badge/Security-OWASP%20Hardened-10B981?style=for-the-badge&logo=owasp&logoColor=white)](./firebase.json)
[![License](https://img.shields.io/badge/License-Proprietary%20(All%20Rights%20Reserved)-EF4444?style=for-the-badge)](./LICENSE)
[![Ko-fi](https://img.shields.io/badge/Support-Ko--fi-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/netdan)

**Moonphy** (`moonphy.netdan.dev` — _"Living between lunar cycles"_) is a responsive **Flutter Web & Mobile** lunar calendar and daily one-card Tarot application built with an astronomical **NASA LRO** 3D-rotatable Moon, official **USNO** phase ephemerides in the user's local timezone, bilingual **EN / ES** support, adaptive **Dark Neon / Light Sakura** themes, and **100 / 100 / 100 / 100** Lighthouse scores on mobile and desktop.

<p align="center">
  <img src="./web/og-image.png" alt="Moonphy — Daily Lunar Calendar & One-Card Tarot" width="760" />
</p>

---

## Key Features

- **Daily Lunar Stage (`/`):**
  - Real-time lunar phase name, illumination percentage, lunar age (days), and waxing/waning cycle indicator.
  - Smooth day-by-day navigation via `<` / `>` buttons, horizontal swipe gestures, keyboard arrows (`←` / `→`), and a **5-day circular orbital arc forecast**.
  - **Interactive 3D Moon Easter Egg:** grab and drag the photorealistic NASA LRO Moon in any direction — it spins smoothly on a 3D spherical mesh (`canvas.drawVertices`) and permanently stays where you leave it (persisted via `SharedPreferences`) while the astronomical night shadow stays accurate.
- **Monthly Lunar Calendar (`/calendar`):**
  - Full 28 / 29 / 30 / 31-day lunar grid with leap-year support and stylized lavender-violet lunar phase discs for every day.
  - Monthly principal phase milestone cards (New Moon, First Quarter, Full Moon, Last Quarter) converted automatically to the **user's local timezone** (no raw UTC).
- **One-Card Daily Tarot Reading ("See my future"):**
  - Powered by [`tarotapi.dev`](https://tarotapi.dev/) with all 78 Rider-Waite-Smith cards mapped to CORS-enabled card artwork, upright/reversed orientation (rotated 180° when reversed), meanings, and full iconography.
  - Automatic localization of card titles, meanings, and descriptions matching the active UI language (`EN`, `ES`, `PT`, `FR`).
- **Bilingual Experience & Adaptive Theme:**
  - Defaults automatically to the user's browser/device locale and OS theme (`ThemeMode.system`).
  - Discreet **`ES / EN`** language switcher and **`System | Light | Dark`** theme chooser persisted in `SharedPreferences`.
  - Full text selection enabled (`SelectionArea`) across all pages and the Tarot dialog.
- **Clean Routing & Dedicated `/about` Page:**
  - Path-based web routing (`/`, `/calendar`, `/about`) with zero `#` fragments (`usePathUrlStrategy`).
- **100/100 Performance, Security & Agentic Discoverability:**
  - Instant astronomical HTML/CSS App Shell (`< 0.5s` first paint with live Jean Meeus phase calculation + `moon_lro.webp`) and progressive on-interaction Flutter Web hydration.
  - OWASP-hardened HTTP headers (`HSTS preload`, `CSP`, `COOP`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`).
  - Complete SEO & AI-agent discovery: `robots.txt`, `sitemap.xml`, `llms.txt`, JSON-LD `WebApplication`, and a schema-validated **ARD manifest** at [`/.well-known/ard.json`](./web/.well-known/ard.json).
  - Deferred GA4 analytics (`web/analytics-init.js`) automatically disabled on `localhost`.

---

## Architecture & Ecosystem

| Component | Target / Source | Role |
| --- | --- | --- |
| **Web & Mobile App** | [dan-netrunner/moonphy](https://github.com/dan-netrunner/moonphy) (`https://moonphy.netdan.dev`) | Flutter 3.47 app deployed to Firebase Hosting (`moonphy` multi-site) |
| **Astronomical Data** | [USNO Astronomical Applications API](https://aa.usno.navy.mil/data/api) + Jean Meeus engine | Official lunar phase milestones + instant offline calculation |
| **Lunar Imagery** | NASA Lunar Reconnaissance Orbiter (LRO) nearside mosaic (`assets/images/moon_lro.webp`) | Public-domain 512×512 WebP texture mapped onto a 3D hemisphere |
| **Tarot Oracle** | [tarotapi.dev](https://tarotapi.dev/) + Rider-Waite-Smith deck | Random 1-card draws with localized meanings & imagery |
| **DNS & Edge** | Cloudflare (`netdan.dev`) → Firebase Hosting (`soul-cloud-tech`) | Custom subdomain `moonphy.netdan.dev` with managed HTTPS |

---

## Project Structure

```text
lib/
├── main.dart                         # App entrypoint, URL routing (/, /calendar, /about)
├── data/
│   ├── lunar_repository.dart         # USNO sync + local timezone conversion + Meeus fallback
│   ├── usno_api_client.dart          # USNO /api/moon/phases/date & /api/rstt/oneday client
│   ├── tarot_card.dart               # 78-card RWS image mapping & localized card names
│   └── tarot_service.dart            # tarotapi.dev client + translation with in-memory cache
├── domain/
│   ├── lunar_calculator.dart         # Jean Meeus astronomical phase & illumination math
│   ├── lunar_day.dart                # Immutable lunar day & milestone model
│   ├── lunar_phase_type.dart         # 8 canonical lunar phases
│   └── spanish_date_formatter.dart   # Localized date formatting (EN / ES / PT / FR)
├── l10n/
│   ├── app_strings.dart              # Multilingual UI strings & editorial phase descriptions
│   └── locale_controller.dart        # Persisted ES / EN override controller
├── pages/
│   ├── daily_lunar_page.dart         # Centered daily lunar view + "See my future" CTA
│   ├── monthly_calendar_page.dart    # Full monthly lunar grid + milestone cards
│   └── about_page.dart               # Dedicated centered /about page
├── theme/
│   ├── app_tokens.dart               # Moonphy Neon (Dark) & Sakura Light color tokens
│   ├── app_theme.dart                # Material 3 Newsreader + Inter typography factory
│   ├── theme_controller.dart         # System / Light / Dark persistence
│   └── lunar_rotation_controller.dart # 3D quaternion trackball controller (Easter Egg)
├── utils/
│   ├── external_link*.dart           # Cross-platform external URL launcher
│   └── url_strategy*.dart            # Path URL strategy + GA4 SPA page_view sync
└── widgets/
    ├── app_shell.dart                # Centered header, mobile nav, ES/EN switch, SelectionArea
    ├── moon_phase_illustration.dart  # 3D NASA LRO Moon renderer + neon calendar discs
    ├── five_day_strip.dart           # Circular orbital arc 5-day forecast
    ├── tarot_reading_dialog.dart     # Interactive 1-card Tarot modal dialog
    ├── theme_chooser.dart            # 3-way System / Light / Dark control
    └── site_footer.dart              # Centered Moonphy card & cyber status bar (/about)
```

---

## Local Development, Tests & Deployment

```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis and all unit/widget/pixel tests (27 tests)
flutter analyze
flutter test

# 3. Run locally in Chrome
flutter run -d chrome

# 4. Build optimized production web bundle (dart2js + valid source maps)
flutter build web --release --source-maps -O4

# 5. Preview the production bundle locally
python3 -m http.server 8181 --bind 127.0.0.1 --directory build/web

# 6. Deploy exclusively to the moonphy Firebase Hosting multi-site target
firebase deploy --only hosting:moonphy --project soul-cloud-tech
```

---

## License

**Proprietary — All Rights Reserved.** See [`LICENSE`](./LICENSE) for full terms.

This repository is publicly visible solely for inspection and portfolio reference. You may **not** copy, modify, host, distribute, or use this software or its brand assets without prior express written authorization from the copyright holder.

---

<p align="center">
  © 2026 Moonphy · Made in outer space. · <a href="https://moonphy.netdan.dev">moonphy.netdan.dev</a>
</p>
