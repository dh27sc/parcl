# PARCL — Parcel Tracker · Build Spec

A parcel-tracking app for people following their own incoming packages. Two responsive
layouts: **compact phone** (single-column list + detail navigation) and **foldable / large
inner screen** (two-pane: parcel list ↔ live map + tracking detail). Bold, loud, clean:
color-block cards, chunky rounded corners, heavy display type. Ships with **light & dark**
themes and an in-app theme switch.

The reference implementation is the Design Component `Parcel Tracker.dc.html` (a static
design mockup). This spec translates it into build instructions for a real app.

---

## 1. Design tokens

### Typography
- **Display / headings:** `Archivo`, weights 700–900. Uppercase for screen titles
  (`INCOMING`, `PARCELS`), tight tracking (`letter-spacing: -0.02em`).
- **Body / labels:** `Archivo`, weights 500–700.
- **Mono accents:** `Space Mono`, weights 400/700 — tracking numbers, carrier names,
  timestamps, tiny caps labels (`GOOD MORNING`, `ETA`, `TRACKING HISTORY`).
- Google Fonts: `Archivo:wght@400;500;600;700;800;900` + `Space+Mono:wght@400;700`.

Type scale (px): screen title 34 / card title 29–30 / list item 15 / body 13–15 /
mono meta 10–12.

### Color — theme variables (CSS custom properties)
Drive everything themeable off these. Set them on a root/theme container; both layouts inherit.

| Token          | Dark      | Light     | Use                                  |
|----------------|-----------|-----------|--------------------------------------|
| `--bg`         | `#171311` | `#e7dfce` | screen background                    |
| `--tx`         | `#f5f2ec` | `#17130f` | primary text; **also** button/pill fill |
| `--mut`        | `#8b857c` | `#8b8474` | mono meta / muted labels             |
| `--dim`        | `#b7b0a6` | `#5c5346` | secondary values (ETA day, etc.)     |
| `--surf`       | `#211b18` | `#ffffff` | cards / list rows / stat tiles       |
| `--surf2`      | `#241d19` | `#dcd2be` | inactive filter pills                |
| `--border`     | `#2a221d` | `#d5cbb6` | pane divider / hairlines             |
| `--line`       | `#3a2f28` | `#d0c6b1` | timeline connector line              |
| `--dot-done`   | `#4a4139` | `#b6ab95` | completed timeline dot               |

**Inversion trick for controls:** circular icon buttons and the active filter pill use
`background: var(--tx)` with `color: var(--bg)`. So in dark mode they're light chips with
dark glyphs; in light mode they flip to dark chips with light glyphs — automatic contrast,
no per-theme rules.

### Brand / accent colors (theme-independent — same in both modes)
- Periwinkle `#6c6cf0` — featured/primary card
- Coral `#f0563a` — live indicators, delays, primary pin, alerts
- Yellow `#f3c33e` — "in transit" status text, brand mark accent
- Sky `#a6dbe8` — accents / active nav tile
- Cream `#efe7d7` — accents
- Ink `#17130f` — text on colored cards (always dark, regardless of theme)
- Map surface `#cfe4d9` (mint) — the map stays a light surface in both themes.

Status text colors: `IN TRANSIT / ARRIVING / OUT FOR DELIVERY` → `#f3c33e`;
`DELAYED` → `#f0563a`.

### Shape & elevation
- Card radius: 20px (list rows, stat tiles), 30px (featured card), 18px (mini-map, pills big).
- Pill radius: 18–20px. Icon buttons: full circle (40–44px).
- Device frame radius: phone 46px screen / 56px bezel; foldable 26px screen / 38px bezel.
- Shadows are soft and low: `0 40px 70px -28px rgba(20,32,20,.55)` on device; nav bar
  `0 -10px 30px rgba(0,0,0,.35)`.
- Icons: monoline, 2–2.6px stroke, round caps/joins.

---

## 2. Data model

```ts
type ParcelState = 'active' | 'done' | 'alert' | 'future';

interface ScanEvent {
  label: string;      // "Out for delivery"
  meta: string;       // "8:12 AM · Local courier, Astoria NY"
  state: ParcelState; // drives dot/line/text styling (see §5 timeline)
}

interface Parcel {
  id: string;
  item: string;          // "Air Max 90"
  color: string;         // accent hex for this parcel's tile + selected ring
  carrier: string;       // "DHL EXPRESS"
  track: string;         // "JD0148 8829 21"
  status: string;        // "OUT FOR DELIVERY"
  statusColor: string;   // "#f3c33e" | "#f0563a"
  eta: string;           // "Today · 2–4 PM"
  etaWindow: string;     // "2–4 PM" (map chip)
  distance: string;      // "1.2 mi"
  drop: string;          // "Front door"
  events: ScanEvent[];   // newest first
}
```

Seed data used in the mockup (5 parcels): Air Max 90 (DHL, out for delivery, periwinkle),
Paperback bundle (USPS, in transit, coral), Desk lamp (UPS, in transit, sky),
Camera lens (FedEx, delayed, yellow), Vinyl records (DHL, arriving, cream). Timeline events
are ordered newest→oldest; the first event is the current status (`active`, or `alert` if delayed).

App state: `selectedParcelId` (drives the foldable detail pane) and `theme: 'dark' | 'light'`.
Persist `theme` (localStorage / system preference). In a real app, back these with live
carrier tracking APIs and a map provider (see §6).

---

## 3. Screens & layout

### Phone (≤ ~600px wide) — single column
1. **Status bar** — time + battery (mono).
2. **Greeting row** — avatar · "GOOD MORNING / {name}" · **theme toggle** · search · bell(with dot).
3. **Screen title** — `INCOMING` (display 34, uppercase).
4. **Featured card** (periwinkle) — the next-arriving parcel:
   - `ARRIVING TODAY` tag pill (ink) + open ↗ button.
   - Item name (display) + carrier (mono) + small package-art thumb.
   - **Mini live-map** strip: street grid, dashed route, home pin (coral) + destination pin
     (ink), `ETA {window}` chip.
   - Footer: "N stops away" + pulsing `LIVE` dot.
5. **Filter pills** — All · In transit · Delayed (active = inverted chip).
6. **Parcel list** — rows: colored package tile · item + carrier/track (mono) ·
   status (mono, colored) + ETA day. Tapping a row → full parcel detail screen (map + timeline;
   reuse the foldable's right-pane content stacked).
7. **Bottom nav** (dark floating bar, both themes): Home (active, sky tile) · Map · Activity · Settings.

### Foldable / large inner screen (≥ ~840px) — two pane, split on the crease
Left and right panes are **equal width** (split aligned to the device fold). If you offset for
a physical hinge, keep interactive targets off the crease; the mockup uses a clean 50/50.

- **Left pane (list):** header (`P` mark + `PARCELS` + add button + theme toggle) · filter pills ·
  scrollable parcel list. Selected row shows a 2px ring in the parcel's accent color.
- **Right pane (map + detail):**
  - **Map** (top, ~290px): street grid, dashed route, HOME pin (coral, labeled), animated
    courier pin (pulsing ring), `LIVE · ETA {window}` chip, zoom +/− controls.
  - **Detail** (below): carrier/track (mono) + item name (display) + status pill (parcel color).
  - **Stat tiles** row: ETA · DISTANCE · DROP-OFF.
  - **`TRACKING HISTORY`** vertical timeline (scrolls if long).

Selecting a parcel in the left list updates the entire right pane (map chip, stats, timeline).

**Responsive rule:** one component tree, two layouts. Below the breakpoint, render list →
push detail as a route/screen. At/above it, render list + detail side-by-side and keep both in
view. Suggested breakpoint ~840px inner width.

---

## 4. Components

- `ThemeToggle` — circle button, inverted fill; icon is a **half-filled circle** (CSS:
  `linear-gradient(90deg, currentColor 0 50%, transparent 50%)` inside a `border` circle).
  Toggles `theme`, persists it. Present in phone greeting row and foldable header.
- `IconButton` — 40–44px circle, `background: var(--tx)`, `color: var(--bg)`.
- `FilterPills` — segmented; active = inverted chip, inactive = `--surf2` / `--dim`.
- `ParcelRow` — used in both layouts; on foldable it's selectable (accent ring when active).
- `FeaturedCard` — periwinkle hero with embedded `MiniMap`.
- `Map` — route + pins + live chip + zoom controls. Placeholder in the mockup; wire a real
  provider in production (§6).
- `StatTile` — label (mono caps) + value (display).
- `Timeline` / `TimelineEvent` — dot + connector + label + meta (§5).
- `BottomNav` — dark bar, 4 destinations, active tile in sky.

---

## 5. Timeline event styling (by `state`)

| state    | dot border      | dot fill        | text color   | note                    |
|----------|-----------------|-----------------|--------------|-------------------------|
| `active` | `#f0563a`       | `#f0563a`       | `var(--tx)`  | current step            |
| `alert`  | `#f0563a`       | transparent     | `#f0563a`    | e.g. delay / exception  |
| `done`   | `var(--dot-done)` | `var(--dot-done)` | `var(--dim)` | completed step          |
| `future` | `var(--line)`   | transparent     | `var(--mut)` | not yet reached         |

Connector line: `var(--line)`; omit on the last event. Dots 14px, connector 2px.

---

## 6. Implementation notes

- **Placeholders to replace:** the package-art thumb and the maps are labeled placeholders.
  Swap the map for a real provider (Mapbox / Google Maps / MapLibre) — plot HOME (destination)
  and the live courier position, draw the route, keep the mint surface + ink pins to stay on-brand.
- **Live data:** back parcels with carrier tracking (e.g. via an aggregator or per-carrier APIs).
  `events[0]` is the current status; map `status`/`statusColor` from it.
- **Live indicators:** the pulsing `LIVE` dot and courier ping are CSS keyframes
  (`pulseDot`, `ring`) — reuse or replace with your motion system.
- **Accessibility:** ensure text/contrast holds in both themes (tokens above are tuned for it);
  give icon buttons `aria-label`s; hit targets ≥ 44px.
- **Theme:** default to system preference, allow the in-app toggle to override, persist choice.
- **Do not theme:** colored cards, map surface, and the dark bottom nav are intentionally
  constant across themes.

---

## 7. Suggested next screens (not yet designed)
Full parcel detail (phone), Add parcel (scan/enter tracking #), Notifications, Delivered/history,
Settings. Ask before building — extend the same token set and component library.
