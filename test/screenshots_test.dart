// Renders the main screens to PNG files for looking at the design.
//
//   flutter test test/screenshots_test.dart --update-goldens \
//     --dart-define=SHOTS=/some/dir --dart-define=ICONS=/path/MaterialIcons-Regular.otf
//
// Skipped unless SHOTS is given.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcl/core/theme/parcl_theme.dart';
import 'package:parcl/data/repositories/memory_parcel_repository.dart';
import 'package:parcl/data/seed/seed_parcels.dart';
import 'package:parcl/features/home/providers/parcels_provider.dart';
import 'package:parcl/features/shell/screens/shell_screen.dart';
import 'package:parcl/services/storage/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _dir = String.fromEnvironment('SHOTS');
const _icons = String.fromEnvironment('ICONS');

Future<void> _fonts() async {
  SharedPreferences.setMockInitialValues({});
  await PreferencesService.init();
  final text = FontLoader('Apfel Grotezk');
  for (final f in ['Regular', 'Mittel', 'Fett']) {
    text.addFont(rootBundle.load('assets/fonts/ApfelGrotezk-$f.otf'));
  }
  await text.load();
  if (_icons.isNotEmpty) {
    final bytes = File(_icons).readAsBytesSync();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await icons.load();
  }
}

Future<void> _app(WidgetTester tester, Size size, bool dark) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.view.padding = const FakeViewPadding(top: 72, bottom: 40);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      parcelRepositoryProvider
          .overrideWithValue(MemoryParcelRepository(seedParcels())),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? ParclTheme.dark() : ParclTheme.light(),
      home: const ShellScreen(),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _shot(WidgetTester tester, String name) =>
    expectLater(find.byType(MaterialApp), matchesGoldenFile('$_dir/$name.png'));

void main() {
  final skip = _dir.isEmpty;

  for (final dark in [false, true]) {
    final t = dark ? 'dark' : 'light';
    testWidgets('folded $t', (tester) async {
      await _fonts();
      await _app(tester, const Size(360, 800), dark);
      await _shot(tester, 'folded_home_$t');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -260));
      await tester.pumpAndSettle();
      await _shot(tester, 'folded_home_scrolled_$t');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Camera lens').first);
      await tester.pumpAndSettle();
      await _shot(tester, 'folded_detail_$t');
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -220));
      await tester.pumpAndSettle();
      await _shot(tester, 'folded_detail_scrolled_$t');
    }, skip: skip);

    testWidgets('unfolded $t', (tester) async {
      await _fonts();
      await _app(tester, const Size(800, 720), dark);
      await tester.tap(find.text('Camera lens').first);
      await tester.pumpAndSettle();
      await _shot(tester, 'unfolded_$t');
    }, skip: skip);
  }

  testWidgets('dialogs', (tester) async {
    await _fonts();
    await _app(tester, const Size(360, 800), false);
    await tester.tap(find.byTooltip('Track a parcel'));
    await tester.pumpAndSettle();
    await _shot(tester, 'add_dialog');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Keyboard').first);
    await tester.pumpAndSettle();
    await _shot(tester, 'actions_sheet');
    await tester.tapAt(const Offset(20, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await _shot(tester, 'settings');
  }, skip: skip);
}
