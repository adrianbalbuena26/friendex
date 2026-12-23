<p align="center">
  <img src="./docs/images/banner.png" alt="Memodex — A 100% Private, Offline-First Pokédex for Your People, Memories, and Personal Life" width="100%" />
</p>

<h1 align="center">Memodex</h1>

<p align="center">
  <strong>A 100% private, offline-first Pokédex for the people in your life — plus your personal plans, buy list, social QRs, and utang tracker.</strong>
</p>

<p align="center">
  Built with <strong>Flutter Web (PWA)</strong> &amp; <strong>Dart</strong> in a strictly flat 2D retro RPG × Stardew wooden-frame aesthetic with a custom pixel-art capybara companion. Zero cloud sync, zero phonebook import, zero accounts — everything stays privately inside your own phone's local IndexedDB storage.
</p>

---

## UI Previews

<table>
  <tr>
    <td align="center" width="33%">
      <img src="./docs/images/preview_home.png" alt="Home Screen" width="240" /><br />
      <strong>Home — Capybara Mascot &amp; Plans</strong>
    </td>
    <td align="center" width="33%">
      <img src="./docs/images/preview_friends.png" alt="Friends & Circle of Friends" width="240" /><br />
      <strong>Friends &amp; Circle of Friends</strong>
    </td>
    <td align="center" width="33%">
      <img src="./docs/images/preview_stats_card.png" alt="RPG Friend Stats Card" width="240" /><br />
      <strong>RPG Friend Stats Card</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="./docs/images/preview_memory_log.png" alt="Timeline — Memory Log" width="240" /><br />
      <strong>Timeline — Memory Log</strong>
    </td>
    <td align="center" width="33%">
      <img src="./docs/images/preview_personal_plans.png" alt="Personal Plans" width="240" /><br />
      <strong>Personal — Solo Plans</strong>
    </td>
    <td align="center" width="33%">
      <img src="./docs/images/preview_personal_utang.png" alt="Personal — Utang List" width="240" /><br />
      <strong>Personal — Utang List</strong>
    </td>
  </tr>
</table>

---

## Features

### 1. Home
- **Cloud-Sitting Capybara Mascot & Unified Sky-to-Grass Background**: A Pokémon-style pixel-art capybara sits in a floating cloud over a single seamless sky, matching clouds, ocean, and grass backdrop — greeting you by time of day via a flat-2D RPG dialogue box.
- **Month Recap Cartridge**: Quick launcher for your 5-slide monthly memories & stats deck.
- **Birthdays & Plans**:
  - **`SAVE TO CALENDAR`** with a custom **Event Date & Time** + **Custom Reminder Date & Time** picker (generates an offline `.ics` file for native iPhone/Android Calendar pop-up alerts).
  - **`DONE`** button to clear finished plans or mark a birthday celebrated for the current year (auto-returns next year).
  - **`DEL`** button to cancel/remove unneeded plans.
- **Favorites** 3-up quick cards, **Recent Memories** (with clickable photos), and one-tap **Local `.zip` Backup & Restore** in the top Pokédex header (featuring the Memodex capybara badge logo).

### 2. Friends & Circle of Friends
- **Circle of Friends (Groups)**: Select people from Memodex to create named circles (e.g. *Coffee Crew*, *College Barkada*, *Family*), assign badge colors, set group **Plans**, and log **Moments** specifically for that group.
- **Friends Directory**: Live search across names, cakes, likes, traits, and signature moves, filter by Type tags, sort by Recent / Meetups / Streak / Dex #, and **`DEL`** button (with confirmation) to remove an entry.
- **RPG Friend Stats Card**:
  - Direct **Upload / Take Photo** displayed cleanly as-is (stored locally on-device).
  - Auto-calculated **Age** from Birthday (with manual override), **Favorite Cake**, customizable **RPG Stat Bars** + **Pentagon Radar Chart**, **Strength / Weakness / Signature Move**, **Likes & Dislikes**, **How We Met**, in-person **Meetup counter**, and consecutive-day **Streak tracker**.

### 3. Timeline — Memory Log & Save a Moment
- **Interactive 7-Day Week Strip** paired with a chronological **Memory Log**.
- **Expandable Multi-Photo Lightbox**: Displays all photos attached to a moment; tap any photo to expand large with pinch-to-zoom, `< PREV` / `NEXT >` navigation, and thumbnail strip.
- **Save a Moment (Quick Capture)**: Ghost-text name autocomplete, **Circle of Friends** quick picker, floating participant pills (auto-creates stub entries for new names), `In-person` vs `Note only` toggle, inline location, up to 4 compressed photos, and inline **Plan** scheduling.
- **Month Recap — Cartridge Deck**: 5-slide tap-through monthly recap with photo collage, top companions, and streak highlights.

### 4. Personal Tab
- **Personal Plans**: Track solo errands, appointments, and goals separate from friends/family — with **`ADD TO CALENDAR`**, **`REMIND ME`** (custom date & time iPhone Calendar alert), **`DONE`**, and **`DEL`**.
- **What to Buy**: Shopping/errand list with optional `PHP` budget, store notes, individual or **`SAVE FULL BUY LIST TO CALENDAR`** custom date & time reminders, **`DONE`**, and **`DEL`**.
- **My Social QR Codes**: Import saved QR code images (Instagram, Facebook, TikTok, LinkedIn, GCash, Discord, etc.) from your phone and tap any card to open a high-contrast **full-screen scanner view** offline.
- **Utang List**: Track **I OWE FRIENDS** vs. **FRIENDS OWE ME** with live `PHP` totals, 1-tap preset amounts (`PHP 20` – `PHP 1,000`) + custom input, quick friend chips, `UNPAID` / `ALL` / `PAID` filters, and **`MARK PAID`** tracking.

---

## Architecture

### System & Offline-First PWA Architecture

```mermaid
flowchart TB
    subgraph PWA["Offline-First PWA Shell (Vercel Static Hosting)"]
        HTML["web/index.html + Memodex Logo Icons"]
        BOOT["web/flutter_bootstrap.js<br/>(Custom Loader, No Self-Unregister SW)"]
        SW["web/sw.js (memodex-offline-v6)<br/>Cache-First Assets + Nav Fallback"]
        ENGINE["Self-Hosted CanvasKit<br/>(--no-web-resources-cdn)"]
        FONTS["Google Fonts CDN +<br/>Bundled Static TTFs (google_fonts/)"]
    end

    subgraph UI["Presentation Layer (lib/ui/)"]
        HOME["HomeScreen<br/>Cloud Capybara, Birthdays & Plans"]
        FRIENDS["PeopleListScreen<br/>Friends & Circle of Friends"]
        DETAIL["PersonDetailScreen &<br/>GroupDetailScreen"]
        TIMELINE["TimelineScreen<br/>Week Strip & Memory Log"]
        CAPTURE["SaveMomentScreen &<br/>MonthRecapScreen"]
        PERSONAL["PersonalScreen<br/>Plans, Buy List, QR, Utang"]
        KIT["Flat-2D Design Kit<br/>PixelWoodFrame, WoodSignboard,<br/>WoodPlankButton, PhotoViewer"]
    end

    subgraph STATE["State & Domain Layer"]
        STORE["App Store (ChangeNotifier)<br/>+ InheritedNotifier Scope"]
        MODELS["Domain Models<br/>Person, FriendGroup, Moment,<br/>FollowUpReminder, PersonalModels"]
    end

    subgraph DATA["On-Device Data Layer (lib/data/)"]
        REPO["Local Repository<br/>Meetup/Streak Engine & Persistence"]
        IDB["LocalDbService (idb_shim)<br/>IndexedDB: state + media stores"]
        ICS["IcsService<br/>RFC 5545 Timed .ics Alerts"]
        ZIP["ZipBackupService (archive)<br/>Offline .zip JSON + Media"]
        IMG["Image Service (image)<br/>Square Avatar & Photo Compression"]
        WEBIO["WebIoService (package:web)<br/>Browser File Picker & Downloads"]
    end

    HTML --> BOOT --> ENGINE
    HTML --> SW
    SW -.caches.-> ENGINE
    SW -.caches.-> FONTS

    UI --> KIT
    UI --> STORE
    STORE --> MODELS
    STORE --> REPO
    REPO --> IDB
    REPO --> ICS
    REPO --> ZIP
    REPO --> IMG
    REPO --> WEBIO
```

### 100% On-Device Privacy & Offline Data Flow

```mermaid
flowchart LR
    USER["User on iPhone / Android / Desktop"] --> APP["Memodex Flutter Web PWA"]

    APP -->|"Save Friends, Circles,<br/>Memories, Plans, QRs, Utang"| IDB[("Device IndexedDB<br/>100% Local On-Device")]
    IDB -->|"Instant Offline Read"| APP

    APP -->|"Save to Calendar / Remind Me<br/>(Custom Date & Time)"| ICS["Local .ics File"]
    ICS -->|"Native Pop-Up Alerts"| CAL["iPhone / Android Calendar"]

    APP -->|"Export / Restore ZIP"| ZIP["Local memodex-backup.zip<br/>(JSON + Photos + QRs)"]

    VERCEL["Vercel CDN"] -.->|"Serves static app files ONLY<br/>(Zero user data ever sent)"| SW["Service Worker Cache<br/>(Airplane Mode Ready)"]
    SW --> APP
```

---

## Tech Stack & Design System

| Layer | Technology / Details |
| :--- | :--- |
| **Framework & Language** | Flutter Web (PWA) • Dart 3 |
| **Local Persistence** | IndexedDB via `idb_shim` (with in-memory fallback for unit tests) |
| **Media & Packaging** | `image` (photo compression & square avatar crop), `archive` (`.zip` backup/restore), `web` (`dart:js_interop` file I/O) |
| **Typography (Online + Offline)** | `google_fonts` (`Press Start 2P`, `Silkscreen`, `Pixelify Sans`) with exact static `.ttf` weights bundled in `google_fonts/` & cached by `sw.js` |
| **Offline PWA Engine** | Custom `web/sw.js` + `web/flutter_bootstrap.js` + self-hosted CanvasKit (`--no-web-resources-cdn`) |
| **UI/UX & Mascot** | Strictly flat 2D (zero drop shadows), Pokédex hardware header with custom Capybara Badge Logo, cloud-sitting Capybara mascot over unified sky-and-grass backdrop, Stardew wooden-gold `PixelWoodFrame`, honey-oak `WoodSignboard` & `WoodPlankButton` |
| **Hosting** | Static deployment on **Vercel** (`vercel.json`) |

---

## Install & Use Offline on Your Phone

1. Open your deployed **Memodex** Vercel URL in **Safari** (iPhone) or **Chrome** (Android) while online.
2. Wait ~3 seconds for the app to finish loading, then **refresh once** while online so `sw.js` caches CanvasKit, bundled fonts, logo, mascot, and assets.
3. Tap **Share → Add to Home Screen** (iPhone Safari) or **Install App** (Android Chrome).
4. Open **Memodex** from your Home Screen once while online — after that, it opens and runs **100% offline (even in Airplane Mode)**.

*(Use the **ZIP** button in the top bar anytime to save an offline backup of all your entries, photos, and QR codes.)*

---

## Local Development

### Prerequisites
- Flutter SDK (with web enabled)

### Run locally
```bash
flutter pub get
flutter run -d chrome
```

### Analyze, test & build offline PWA release
```bash
flutter analyze --no-fatal-infos
flutter test
flutter build web --release --no-web-resources-cdn
```
