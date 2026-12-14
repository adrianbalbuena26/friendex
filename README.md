# Friendex

**A 100% private, on-device Pokédex for the people in your life.**

Built with **Flutter Web (PWA)** in a flat 2D retro RPG / Pokédex aesthetic — zero cloud sync, zero phonebook import, zero accounts. Everything you save stays strictly inside your own browser/phone's local IndexedDB storage.

---

## Features

- **Home Screen**: Time-of-day pixel sky banner, upcoming birthday & plan reminders (with one-tap `.ics` export and plan delete), Favorites carousel, recent photo memories, and Month Recap cartridge launcher.
- **Friendex & Friend Circles**:
  - Searchable Friendex directory (`#001`, `#002`, ...) with custom Type tags, Favorites, and **Friend Circles** (group people by circle, set group Plans, and log Moments specifically for that friend group).
  - Full RPG Stats Card per person: auto-calculated Age from Birthday, Favorite Cake, customizable RPG Stat Bars + Pentagon Radar Chart, Strength / Weakness / Signature Move, Likes & Dislikes, Bio, in-person Meetup counter, and consecutive-day Streak tracker.
  - **On-Device Photo Pixelator**: Turn any photo into a crisp pixel-art avatar right on your phone (`12×12`, `16×16`, or `24×24` grid with `Pokédex Warm`, `Retro Handheld`, and `16-Bit Vivid` palettes).
- **Timeline — Living Spine**: Interactive 7-day week strip, upcoming reminders, and a chronological catch-up spine.
- **Save a Moment (Quick Capture)**: Instant ghost-text autocomplete, Friend Circle picker, floating participant pills (auto-creates stub Friendex entries for new names), `In-person` vs `Note only` toggle, inline location, up to 4 compressed photos, and inline Plans.
- **Month Recap — Cartridge Deck**: Interactive 5-slide monthly recap with photo collage, top companions, and streak highlights.
- **Offline `.zip` Backup & Restore**: Export or restore your entire database (JSON + binary photos & avatars) as a single local `.zip` file anytime.

---

## Privacy Architecture

- **No backend or cloud database**: Vercel only serves the static Flutter Web PWA files.
- **Local IndexedDB**: All people, moments, reminders, and compressed photos are stored locally in `friendex_local_db` on your device.
- **Installable PWA**: Add to your iPhone Home Screen (Safari → Share → *Add to Home Screen*) or Android Home Screen (*Install App*) for a full-screen app experience.

---

## Local Development

### Prerequisites
- Flutter SDK (with web enabled)

### Run locally
```bash
flutter pub get
flutter run -d chrome
```

### Run tests & production web build
```bash
flutter analyze --no-fatal-infos
flutter test
flutter build web --release
```

---

## Deployment (Vercel)

Configured out-of-the-box via [`vercel.json`](./vercel.json):
- Installs Flutter stable automatically on Vercel's Linux build container.
- Builds `build/web` via `flutter build web --release`.
- Serves PWA headers for `manifest.json`, `flutter_service_worker.js`, and SPA rewrites.
