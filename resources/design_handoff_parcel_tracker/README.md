# Handoff: PARCL — Parcel Tracker

## Overview
PARCL is a parcel-tracking app for people following their **own incoming packages**. It ships
in two responsive layouts — a **compact phone** view (single-column list, tap-through to detail)
and a **foldable / large inner-screen** view (two-pane: parcel list ↔ live map + tracking detail
split on the device crease). Visual direction: **bold, loud, clean** — color-block cards, chunky
rounded corners, heavy display type. Includes **light & dark** themes with an in-app switch.

## About the Design Files
The files in this bundle are **design references created in HTML** — a prototype showing the
intended look and behavior, **not production code to copy directly**. `Parcel Tracker.dc.html` is
a "Design Component" (a self-contained HTML file with inline styles and a small logic class);
open it in a browser to see the two layouts side-by-side and to click the foldable list and the
theme toggle.

Your task is to **recreate these designs in the target codebase's environment** (React, Vue,
SwiftUI, Jetpack Compose, native, etc.) using its established patterns, component library, and
tokens. If no environment exists yet, choose the most appropriate framework for the project and
implement there. Do not ship the HTML directly.

## Fidelity
**High-fidelity (hifi).** Final colors, typography, spacing, radii, and interactions are all
specified below and in `PARCL-spec.md`. Recreate the UI faithfully using your codebase's existing
libraries. The only intentional **placeholders** are: the package-art thumbnail and the maps
(street grid + route are stylized) — wire these to a real map provider and real assets.

---

## Screens / Views

### 1. Phone — Home (parcel list)
- **Purpose:** land on active incoming parcels; see the next arrival at a glance; drill into one.
- **Layout:** single column, 20px side padding, dark floating bottom nav pinned at the bottom.
  Frame: 390×844 (screen 370×800, radius 46).
  1. **Status bar** — time (mono) left, battery glyph right, 24px tall.
  2. **Greeting row** (flex, gap 9, margin-top 20): 46px avatar tile · text block
     (`GOOD MORNING` mono 11 `--mut` / name Archivo 800/19 `--tx`) · **theme toggle** ·
     search button · bell button (with coral notification dot). Buttons are 44px circles.
  3. **Title** — `INCOMING`, Archivo 900/34, uppercase, `letter-spacing:-.02em`, `--tx`.
  4. **Featured card** — periwinkle `#6c6cf0`, radius 30, padding 18:
     - Top: `ARRIVING TODAY` pill (ink bg `#17130f`, white text, yellow dot) + ↗ button (38px ink circle).
     - Item name Archivo 900/29 ink · `Nike · via DHL Express` mono 12 · 66px art thumb (striped placeholder).
     - **Mini-map** strip (78px, radius 18, mint `#cfe4d9`): CSS street grid, dashed ink route,
       coral home pin + ink destination pin, `ETA 2–4 PM` ink chip.
     - Footer: "3 stops away" (700/13) + pulsing coral `LIVE` dot + mono label.
  5. **Filter pills** — All · In transit · Delayed. Active = inverted chip (`--tx` bg / `--bg` text),
     inactive = `--surf2` bg / `--dim` text. Radius 20, padding 9×16.
  6. **Parcel list** — rows (gap 10): `--surf` bg, radius 20, padding 13×14. 44px colored package
     tile (accent per parcel, ink box icon) · item (800/15 `--tx`) + carrier/track (mono 11 `--mut`) ·
     right-aligned status (mono 10/700, `#f3c33e` transit or `#f0563a` delayed) + ETA day (12 `--dim`).
     Tap → full detail (reuse foldable right pane, stacked).
  7. **Bottom nav** — dark bar `#0c0a09`, radius 26, 64px, 4 items: Home (active, 44px sky `#a6dbe8`
     tile) · Map · Activity · Settings (inactive `#7d766c`). Stays dark in both themes.

### 2. Foldable — List ↔ Map + Detail (two-pane)
- **Purpose:** browse the list and inspect one parcel's live location + scan history at once.
- **Layout:** screen 974×672 (radius 26), **50/50 split aligned to the crease**; subtle crease
  gradient down the center. Left pane 487px, right pane fills.
  - **Left pane (list):** padding 26. Header: `P` mark tile (ink bg, yellow glyph) + `PARCELS`
    (900/24 `--tx`) · **theme toggle** + add(+) button (40px). Filter pills. Scrollable list of
    selectable `ParcelRow`s (same as phone rows). **Selected row:** 2px ring in the parcel's accent color.
    Right edge: 1px `--border` divider.
  - **Right pane (map + detail):**
    - **Map** (290px, mint `#cfe4d9`): CSS street grid + two "road" bands, dashed ink route
      (single SVG path), **HOME** coral pin (labeled) + animated courier pin (pulsing ring),
      top-left `LIVE · ETA {window}` ink chip, bottom-right zoom +/− (40px white tiles). Map surface
      stays light in both themes.
    - **Detail** (padding 22×26): carrier/track (mono 11 `--mut`) + item name (900/30 `--tx`) +
      status pill (parcel accent bg, ink text, ink dot).
    - **Stat tiles** (gap 10): ETA · DISTANCE · DROP-OFF — each `--surf` tile radius 18, mono caps
      label `--mut` + value 800/17 `--tx`.
    - **`TRACKING HISTORY`** label (mono 11 `--mut`) + vertical **timeline** (scrolls if long).

Selecting a parcel on the left updates the whole right pane (map chip, name, status, stats, timeline).

---

## Interactions & Behavior
- **Select parcel (foldable):** click a left-list row → sets `selectedParcelId` → right pane
  re-renders; selected row gains a 2px accent ring.
- **Theme toggle:** click the moon button (phone greeting row / foldable header) → toggles
  `theme` between `dark` and `light`; persists. Icon buttons auto-invert (`bg:var(--tx)`,
  `color:var(--bg)`).
- **Phone row tap:** navigate to full parcel detail screen (map + timeline stacked).
- **Live indicators:** `LIVE` dot pulse and courier ping are CSS keyframes:
  `pulseDot` (scale 1→1.55, opacity 1→.35, 1.6s) and `ring` (scale .6→2.4, opacity .55→0, 1.8s).
- **Responsive:** one component tree, breakpoint ~840px inner width. Below → list screen that
  pushes detail as a route. At/above → list + detail side-by-side, both visible.

## State Management
- `selectedParcelId: string` — drives the foldable detail pane (default first parcel).
- `theme: 'dark' | 'light'` — default to system preference, override via toggle, persist
  (localStorage). 
- Production: back parcels with live carrier tracking; `events[0]` is the current status; derive
  `status`/`statusColor` from it.

## Design Tokens

**Theme variables** (set on a root container; both layouts inherit):

| Token | Dark | Light |
|---|---|---|
| `--bg` | `#171311` | `#e7dfce` |
| `--tx` | `#f5f2ec` | `#17130f` |
| `--mut` | `#8b857c` | `#8b8474` |
| `--dim` | `#b7b0a6` | `#5c5346` |
| `--surf` | `#211b18` | `#ffffff` |
| `--surf2` | `#241d19` | `#dcd2be` |
| `--border` | `#2a221d` | `#d5cbb6` |
| `--line` | `#3a2f28` | `#d0c6b1` |
| `--dot-done` | `#4a4139` | `#b6ab95` |

**Control inversion:** icon buttons + active pill use `background:var(--tx); color:var(--bg)` →
light chip / dark glyph in dark mode, flipped in light mode.

**Accent colors** (constant across themes): periwinkle `#6c6cf0`, coral `#f0563a`, yellow
`#f3c33e`, sky `#a6dbe8`, cream `#efe7d7`, ink `#17130f` (text on colored cards), map mint `#cfe4d9`.
Status text: transit/arriving `#f3c33e`, delayed `#f0563a`.

**Timeline event styling by `state`:**
| state | dot border | dot fill | text |
|---|---|---|---|
| active | `#f0563a` | `#f0563a` | `var(--tx)` |
| alert | `#f0563a` | transparent | `#f0563a` |
| done | `var(--dot-done)` | `var(--dot-done)` | `var(--dim)` |
| future | `var(--line)` | transparent | `var(--mut)` |
Connector line `var(--line)`, omitted on the last event. Dots 14px, connector 2px.

**Typography:** Archivo (400–900) display/body; Space Mono (400/700) for meta/labels/tracking #s.
Scale: title 34 / card 29–30 / list 15 / body 13–15 / mono meta 10–12. Uppercase + `-.02em` on titles.

**Radius:** rows/tiles 20, featured 30, mini-map/stat 18, pills 18–20, icon buttons full circle.
**Shadow:** device `0 40px 70px -28px rgba(20,32,20,.55)`; nav `0 -10px 30px rgba(0,0,0,.35)`.
**Icons:** monoline, 2–2.6px stroke, round caps/joins.

## Assets
- Fonts: Google Fonts `Archivo` + `Space Mono`.
- Icons: inline monoline SVGs (search, bell, box, home, map-pin, activity, sliders, arrows, plus).
  Replace with your codebase's icon set, matching stroke weight.
- **Placeholders to replace:** package-art thumbnail (striped block) and the maps — wire a real
  provider (Mapbox / Google Maps / MapLibre); keep the mint surface + ink pins to stay on-brand.
- Data model reference: see `PARCL-spec.md` §2.

## Files
- `Parcel Tracker.dc.html` — the HTML design reference (both layouts, interactive: click the
  foldable list + theme toggle). Open in a browser.
- `PARCL-spec.md` — condensed spec (tokens, data model, components, build notes).

## Next screens (not yet designed)
Full parcel detail (phone), Add parcel (scan/enter tracking #), Notifications, Delivered/history,
Settings — extend the same tokens and component library; confirm scope before building.
