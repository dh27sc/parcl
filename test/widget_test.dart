import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcl/core/theme/parcl_theme.dart';
import 'package:parcl/data/models/delivery_status.dart';
import 'package:parcl/data/repositories/memory_parcel_repository.dart';
import 'package:parcl/data/seed/seed_parcels.dart';
import 'package:parcl/features/home/providers/filter_provider.dart';
import 'package:parcl/features/home/providers/parcels_provider.dart';
import 'package:parcl/features/shell/screens/shell_screen.dart';
import 'package:parcl/services/notifications/status_change.dart';
import 'package:parcl/services/tracking/combined_tracking_service.dart';

ProviderContainer _container() => ProviderContainer(overrides: [
      parcelRepositoryProvider
          .overrideWithValue(MemoryParcelRepository(seedParcels())),
    ]);

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      parcelRepositoryProvider
          .overrideWithValue(MemoryParcelRepository(seedParcels())),
    ],
    child: MaterialApp(theme: ParclTheme.light(), home: const ShellScreen()),
  ));
  await tester.pumpAndSettle();
}

void main() {
  test('provider statuses fold into the canonical set', () {
    const cases = {
      'OUT FOR DELIVERY': DeliveryStatus.outForDelivery,
      'IN TRANSIT': DeliveryStatus.inTransit,
      'ACCEPTED': DeliveryStatus.inTransit,
      'DELIVERED': DeliveryStatus.delivered,
      'DELAYED': DeliveryStatus.exception,
      'FAILED ATTEMPT': DeliveryStatus.exception,
      'AVAILABLE FOR PICKUP': DeliveryStatus.pickup,
      'INFO RECEIVED': DeliveryStatus.pending,
      'PENDING': DeliveryStatus.pending,
      'SOME_NEW_CAINIAO_CODE': DeliveryStatus.pending,
    };
    cases.forEach((raw, status) {
      expect(DeliveryStatus.fromRaw(raw), status, reason: raw);
    });
  });

  test('home defaults to active parcels, most urgent first', () {
    final c = _container();
    addTearDown(c.dispose);
    final sections = c.read(parcelSectionsProvider);
    // The parcel out for delivery leads on its own card; the rest follow.
    expect(c.read(nextUpProvider)?.item, 'Camera lens');
    expect(sections.map((s) => s.status), [
      DeliveryStatus.exception,
      DeliveryStatus.pickup,
      DeliveryStatus.inTransit,
      DeliveryStatus.pending,
    ]);
    expect(
      sections.expand((s) => s.parcels).any(
            (p) => p.deliveryStatus == DeliveryStatus.delivered,
          ),
      isFalse,
    );

    c.read(parcelViewProvider.notifier).state = ParcelView.delivered;
    expect(c.read(parcelSectionsProvider).single.parcels.length, 2);
  });

  test('only changes worth acting on are notified', () {
    final p = seedParcels().firstWhere((p) => p.item == 'Running shoes');
    expect(notableChange(p, p.copyWith(events: [])), isNull,
        reason: 'new scans, same status');
    expect(
      notableChange(p, p.copyWith(status: 'OUT FOR DELIVERY'))?.title,
      'Running shoes is out for delivery',
    );
    expect(
      notableChange(p, p.copyWith(status: 'DELIVERED'))?.title,
      'Running shoes was delivered',
    );
    expect(
      notableChange(p, p.copyWith(status: 'FAILED ATTEMPT'))?.title,
      'Running shoes: delivery attempt failed',
    );
    final pending = p.copyWith(status: 'INFO RECEIVED');
    expect(notableChange(pending, p), isNull, reason: 'started moving');
  });

  test('all-digit numbers never go to Cainiao', () {
    expect(CombinedTrackingService.cainiaoMayKnow('4520118836'), isFalse);
    expect(CombinedTrackingService.cainiaoMayKnow('LP3098812345CN'), isTrue);
    expect(CombinedTrackingService.cainiaoMayKnow('4PX3001234567890CN'), isTrue);
    expect(
      CombinedTrackingService.cainiaoMayKnow('AB123', courierCode: 'dhl-express'),
      isFalse,
    );
    expect(
      CombinedTrackingService.cainiaoMayKnow('123456', courierCode: '4px'),
      isTrue,
    );
  });

  // Folded and unfolded must give the same information about a parcel.
  testWidgets('folded and unfolded show the same parcel information',
      (tester) async {
    Set<String> texts() => tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((t) => t.isNotEmpty)
        .toSet();

    // Unfolded: list and the first parcel's detail side by side.
    await _pump(tester, const Size(800, 2400));
    final unfolded = texts();
    expect(find.byTooltip('Refresh all'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byTooltip('Track a parcel'), findsOneWidget);
    expect(find.byTooltip('Refresh'), findsOneWidget);
    expect(find.byTooltip('More actions'), findsOneWidget);

    // Folded: the list, then the same parcel opened.
    await _pump(tester, const Size(360, 2400));
    final foldedList = texts();
    expect(find.byTooltip('Refresh all'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byTooltip('Track a parcel'), findsOneWidget);
    // The unfolded detail pane opens on the next-up parcel.
    await tester.tap(find.text('Camera lens').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Refresh'), findsOneWidget);
    expect(find.byTooltip('More actions'), findsOneWidget);
    final folded = {...foldedList, ...texts()};

    expect(unfolded.difference(folded), isEmpty,
        reason: 'only when unfolded');
    expect(folded.difference(unfolded), isEmpty, reason: 'only when folded');
  });
}
