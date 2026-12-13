# Friendex — Cozy Retro Pixel-RPG Pokédex Design System

## 1. Visual Theme & Atmosphere
Friendex is a private, 100% on-device "Pokédex for people" Progressive Web App styled as a **warm, cozy flat 2D retro pixel-RPG handheld interface**. Rather than harsh bright neon, dark black walls, or chunky 3D drop shadows, every screen lives on a calm **warm cream parchment canvas** framed with **flat sandy biscuit-tan cards**, **uniform crisp espresso-brown 2px pixel borders** (strictly flat 2D—ZERO dark bottom shadows or 3D offset bars beneath cards or buttons), **retro pixel-art icons and framed pixel hero scenes**, and subtle **Pokédex HUD accents** (compact top status HUD bar with blue Dex XP/progress bar, warm terracotta-red primary action triggers, and pixel-gold streak counters).

- **Device Target**: Mobile-first PWA (390×844 mobile viewport; centered phone handheld frame on wider desktop screens)
- **Appearance Mode**: Warm Light Parchment Retro Pixel-RPG

---

## 2. Color Palette & Roles

| Role | Name | Hex | Usage |
| :--- | :--- | :--- | :--- |
| **Canvas Background** | Warm Cream Parchment | `#FAF2DC` | Main calm screen canvas background across all screens |
| **Header / Nav Surface** | Soft Butter Parchment | `#F5E6C8` | Top HUD bar background, bottom pixel-icon navigation bar, section pill chips |
| **Card Surface** | Warm Biscuit Tan | `#E5C79E` | Stacked horizontal memory/reminder cards, RPG stat tiles, button bases |
| **Secondary Panel / Calendar** | Apricot Parchment | `#F3CFA0` | Calendar grids, recessed panels, hero frame outer mat, secondary cards |
| **Inner Card Well / Highlight** | Light Sand Cream | `#F7EBD2` | Inner content wells, tag pill backgrounds, portrait frame mat, search inputs |
| **Primary Border & Ink** | Deep Espresso Brown | `#46291A` | Uniform flat 2px pixel borders on all cards/buttons, primary text, icon outlines (no drop shadows) |
| **Secondary Text** | Warm Cocoa Ink | `#7C5A43` | Subtitles, timestamps, muted dates, eyebrow labels |
| **Primary Accent (Pokédex CTA)** | Terracotta Pokédex Red-Orange | `#D87241` | Floating square `+` Moment button, primary tactile action buttons, active Pokédex markers |
| **Primary Accent Dark** | Burnt Rust Border | `#A84E24` | Subtle inner border tint on primary terracotta buttons, alert accents |
| **Secondary Accent (Dex HUD)** | Retro Pixel Blue | `#537DC2` | Top Pokédex progress/XP bar, scanner sensor badge, energy stat bars, `.ICS` badge |
| **Tertiary Accent (Streaks)** | Pixel Coin Gold | `#EAB43B` | Consecutive-day streak flames, favorite stars, meetup coin/badge counters, high-stat fills |
| **Success / In-Person** | Meadow Pixel Green | `#63A355` | `IN-PERSON` badges, completed checkmarks, full RPG stat bars, on-device status dot |
| **Weakness / Alert** | Brick Coral | `#C94B3B` | Weakness tags, overdue follow-up markers, dislike chips |

---

## 3. Typography Rules
**CRITICAL**: Strictly monospace / retro pixel typography everywhere — **NEVER use serif fonts**.
- **Display / Headers / Section Labels / Card Titles**: `Space Mono` (bold, retro pixel-terminal geometric crispness; in Flutter/web paired with `Silkscreen` / `Press Start 2P` pixel font) — crisp uppercase headers, entry IDs (`#001`), dates, and navigation labels.
- **Metadata / Counters / Micro Tags**: `Space Mono` (bold `10px–12px`, uppercase tracking `+0.06em`) — for difficulty/type pills (`COLLEGE`, `IN-PERSON`, `BIRTHDAY`), XP/Dex counters, and streak badges.
- **Readable Notes & Descriptions**: `Space Mono` or `IBM Plex Sans` (`13px–14px`, generous line-height `1.45`) in Deep Espresso Brown (`#46291A`) so personal catch-up notes and "How we met" flavor text remain calm and effortless to read.

### Type Scale
- **Screen / HUD Title**: `16px–18px` Bold (`Space Mono`), tracking `+0.04em`
- **Card Title / Person Name**: `15px–16px` Bold (`Space Mono`)
- **Section Pill Label**: `11px` Bold (`Space Mono`), uppercase, tracking `+0.10em`
- **Micro Badge / Type Pill**: `10px` Bold (`Space Mono`), uppercase, tracking `+0.08em`
- **Body / Memory Notes**: `13px–14px` Regular (`IBM Plex Sans`), line-height `1.45`

---

## 4. Shape, Borders & Flat 2D Pixel Cleanliness
- **Corner Roundness (`ROUND_FOUR`)**: Crisp `3px–4px` micro-stepped corners on cards, buttons, and HUD containers; `0px–2px` sharp corners on pixel-art portrait frames, calendar day cells, and segmented stat bars.
- **Borders**: Every container, card, badge, and button uses a **uniform, flat 2D `2px solid #46291A`** Deep Espresso Brown border of equal thickness on all four sides.
- **ZERO Shadows & ZERO 3D Bottom Bars (`box-shadow: none`)**: Do **NOT** put any dark brown shadow, 3D offset drop shadow, or thicker bottom edge underneath any card, container, tile, badge, or button. Hierarchy comes purely from flat warm parchment tone layering (`#FAF2DC` canvas → `#F3CFA0` / `#E5C79E` flat cards → `#F7EBD2` inner wells) and crisp uniform `2px` outlines.
- **Zero Pure Black / Zero Pure White**: Use `#46291A` instead of `#000000`, and `#FAF2DC` / `#F7EBD2` instead of `#FFFFFF`.

---

## 5. Signature Layout & Component Patterns
1. **Top Retro HUD Status Bar**: Compact warm parchment top bar separated by a `2px` espresso-brown rule, containing a pixel menu/settings icon on the left, a Pokédex blue progress/entry-level pill (`DEX #18`), a meetup/streak counter pill, and a gold star/favorites counter pill on the right.
2. **Framed Pixel-Art Hero Panel**: Full-width double-bordered rectangular frame (`#F7EBD2` outer mat + `2px solid #46291A` inner border) showcasing a crisp 16-bit pixel-art scene or portrait sprite, with a small tucked orange-terracotta square info/action badge in the top-right corner.
3. **Section Header Pill & Rule**: Small light-cream bordered uppercase tag (`UPCOMING`, `FAVORITES`, `RECENT MEMORIES`) flush-left on a subtle horizontal rule with a tiny brown chevron on the right.
4. **Left-Tabbed Horizontal RPG Cards**: Stacked warm biscuit-tan (`#E5C79E`) horizontal cards with a small recessed left-edge emblem tab (showing a tiny pixel shield/portrait/type icon), main content block (pixel icon + bold title + crisp white/cream micro-pill tag), and a square tactile bordered action box on the right (`.ICS`, checkmark, or arrow).
5. **Floating Flat Square `+` Button**: Prominent warm terracotta (`#D87241`) flat 2D square pixel button with a uniform `2px solid #46291A` border (no bottom drop shadow) and crisp cream pixel `+` icon positioned bottom-right directly above the tab bar for instant "Save a Moment" capture.
6. **Warm Pixel-Icon Bottom Navigation Bar**: Cream parchment bottom bar topped by a `2px` espresso-brown divider line, featuring custom 16-bit pixel-art icons (Home cottage/Dex, People trainer/shield, Timeline calendar/scroll) with compact labels underneath and a warm brown active underline indicator.
7. **Pixel Calendar / Activity Grid** *(used on Timeline & Month Recap)*: Warm apricot bordered grid where each day tile contains tiny color-coded pixel squares indicating logged meetups, streaks, and reminders.
