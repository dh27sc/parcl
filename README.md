# Parcl

A parcel tracker for Seychelles, built with Flutter. Developed by **dh27sc**.

Add a tracking number and Parcl follows the parcel across carriers: DHL Express and most others through
Ship24, AliExpress / 4PX / Cainiao lines through Cainiao.

## What it does

- **Home** opens on what is still on its way, grouped by status: needs attention, ready for pickup, out for
  delivery, in transit, awaiting carrier. Delivered parcels sit behind their own tab.
- **Folded and unfolded** show the same information and actions. Unfolded, the list and the selected parcel
  sit side by side, split on the fold.
- **Notifications** for the events that matter: out for delivery, delivered, ready for pickup, and delays or
  failed attempts. A background check runs about every two hours while something is on its way, only with a
  network and a healthy battery, never overnight, and stops once everything is delivered.
- **Light and dark** themes that follow the phone, or a fixed choice in Settings.

## Build

```sh
cp lib/core/secrets.example.dart lib/core/secrets.dart   # then put your Ship24 API key in it
flutter pub get
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

`lib/core/secrets.dart` is ignored by git. Release builds are signed with the debug key for now, which is
fine for sideloading; an update only installs over a copy signed with the same key.

## Development

```sh
flutter test                                  # unit tests and the folded/unfolded parity check
flutter run --dart-define=PARCL_DEMO=true     # sample parcels, no saved data, no network
```

- `test/screenshots_test.dart` renders the main screens to PNG files (see its header for the flags).
- `test/live_tracking_test.dart` looks real tracking numbers up through the app's own tracking code.
- `--dart-define=PARCL_BG_TEST=true` makes the background check run 20 seconds after launch.

## Design

Flat neutral surfaces and one tint, grouped cards with hairlines, and a top bar that blurs once content
scrolls under it. Type is [Apfel Grotezk](https://www.collletttivo.it/typefaces/apfel-grotezk) by Luigi
Gorlero for Collletttivo (SIL OFL; licence in `assets/fonts`).

The original design handoff is kept in `resources/design_handoff_parcel_tracker`; its visual direction has
since been replaced, its functional requirements still apply.
