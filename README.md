# Parcl

A parcel tracker. Flutter, Android. By **dh27sc**.

Add a tracking number and follow the parcel from the seller to your door. DHL Express and most other
carriers are tracked through Ship24; AliExpress, 4PX and Cainiao lines through Cainiao.

## Features

- Home screen grouped by status: needs attention, ready for pickup, out for delivery, in transit,
  awaiting carrier. Delivered parcels move to their own tab.
- The parcel closest to arriving leads the list, with its progress, latest scan and estimate.
- Detail view with status, estimated delivery, last location and the full scan history.
- Carrier detected from the tracking number, or picked from Ship24's carrier list.
- Rename, copy the tracking number, or stop tracking. Press and hold a parcel for these.
- Pull to refresh, or refresh a single parcel.
- Light and dark themes. Follows the phone by default.

## Notifications

Parcl notifies on four events only: out for delivery, delivered, ready for pickup, and a delay or failed
delivery attempt. Ordinary scans stay quiet.

A background check runs about every two hours while something is on its way. It needs a network and a
battery that isn't low, skips the night, and stops once everything is delivered. On Honor, Xiaomi and
similar phones, set Parcl's battery use to unrestricted or the checks may be delayed.

## Foldables

Built and tested on an Honor Magic V5.

- Folded: the list, then the parcel as its own screen.
- Unfolded: list and parcel side by side, split on the hinge.
- Both layouts are the same two pages, so they always show the same information and actions. A test
  compares them and fails if they drift apart.
- Unfolding while a parcel is open keeps that parcel selected.

Two panes start at 600 dp, so tablets get the same layout.

## Tested on

- Honor Magic V5 (foldable), MagicOS 11
- Samsung Galaxy S26 Ultra

## API key

Parcl needs a Ship24 API key. Cainiao needs none.

1. Create a key in the [Ship24 dashboard](https://www.ship24.com/).
2. Copy `lib/core/secrets.example.dart` to `lib/core/secrets.dart`.
3. Put the key in `secrets.dart`.

`secrets.dart` is ignored by git, so the key stays out of the repository. It is compiled into the APK,
though: anyone you give a build to uses your Ship24 quota, and the key can be read out of the file.

## Build

```sh
flutter pub get
flutter build apk --release
```

The APK lands in `build/app/outputs/flutter-apk/`. Release builds are signed with the debug key, which is
enough for sideloading. Updates only install over a build signed with the same key.

## Development

```sh
flutter test
flutter run --dart-define=PARCL_DEMO=true
```

The demo flag runs on sample parcels with no saved data and no network.

## Licence

MIT. See `LICENSE`.

## Credits

Type: [Apfel Grotezk](https://www.collletttivo.it/typefaces/apfel-grotezk) by Luigi Gorlero for
Collletttivo, SIL Open Font License.
