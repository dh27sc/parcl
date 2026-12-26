import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../models/scan_event.dart';

/// Sample parcels for the demo mode: one in every status the app knows.
List<Parcel> seedParcels() {
  final now = DateTime.now();
  ScanEvent e(String label, String meta,
          [ParcelEventState state = ParcelEventState.done]) =>
      ScanEvent(label: label, meta: meta, state: state);

  Parcel p(
    String id,
    String item,
    String carrier,
    String track,
    String status,
    String eta,
    int minutesAgo,
    List<ScanEvent> events,
  ) =>
      Parcel(
        id: 'demo_$id',
        item: item,
        color: '#6c6cf0',
        carrier: carrier,
        track: track,
        status: status,
        statusColor: '#f3c33e',
        eta: eta,
        etaWindow: '',
        distance: '',
        drop: '',
        events: events,
        updatedAt: now.subtract(Duration(minutes: minutesAgo)),
      );

  return [
    p('1', 'Camera lens', 'DHL', '4520118836', 'OUT FOR DELIVERY', 'Today', 12, [
      e('With delivery courier', '8:12 AM · Victoria, Mahé',
          ParcelEventState.active),
      e('Arrived at delivery facility', '6:40 AM · Victoria, Mahé'),
      e('Clearance processing complete', 'Yesterday · Mahé, Seychelles'),
      e('Departed facility', 'Mon · Dubai, United Arab Emirates'),
      e('Processed at facility', 'Sun · Leipzig, Germany'),
      e('Shipment picked up', '19 Dec · Wetzlar, Germany'),
    ]),
    p('2', 'Running shoes', 'DHL', '7719004512', 'IN TRANSIT', 'Tue', 12, [
      e('Departed facility', '3:05 AM · Dubai, United Arab Emirates',
          ParcelEventState.active),
      e('Arrived at facility', 'Yesterday · Dubai, United Arab Emirates'),
      e('Processed at facility', 'Mon · East Midlands, United Kingdom'),
      e('Shipment picked up', '21 Dec · London, United Kingdom'),
    ]),
    p('3', 'LP3098812345CN', '4PX', 'LP3098812345CN', 'IN TRANSIT', 'TBD', 95, [
      e('Departed from transit country', 'Yesterday · Addis Ababa, Ethiopia',
          ParcelEventState.active),
      e('Arrived at transit hub', 'Sat · Addis Ababa, Ethiopia'),
      e('Departed origin airport', '18 Dec · Shenzhen, China'),
      e('Accepted by carrier', '15 Dec · Shenzhen, China'),
    ]),
    p('4', 'Keyboard', 'FEDEX', '771200439118', 'DELAYED', 'TBD', 95, [
      e('Clearance delay: documents required', '9:30 AM · Mahé, Seychelles',
          ParcelEventState.alert),
      e('Arrived in destination country', 'Yesterday · Mahé, Seychelles'),
      e('Departed hub', 'Fri · Paris, France'),
    ]),
    p('5', 'Phone case', 'SEYCHELLES-POST', 'RB402118834SG',
        'AVAILABLE FOR PICKUP', 'TBD', 240, [
      e('Ready for collection', 'Yesterday · Victoria Central Post Office',
          ParcelEventState.active),
      e('Arrived at post office', 'Yesterday · Victoria, Mahé'),
      e('Released by customs', 'Mon · Mahé, Seychelles'),
    ]),
    p('6', 'Desk lamp', 'UNKNOWN', 'UJ558201144YP', 'INFO RECEIVED', 'TBD',
        240, []),
    p('7', 'Paperbacks', 'DHL', '3391827745', 'DELIVERED', 'TBD', 2900, [
      e('Delivered', '22 Dec · Beau Vallon, Mahé', ParcelEventState.active),
      e('With delivery courier', '22 Dec · Victoria, Mahé'),
      e('Clearance processing complete', '21 Dec · Mahé, Seychelles'),
    ]),
    p('8', 'Headphones', 'UPS', '1Z999AA10123456784', 'DELIVERED', 'TBD',
        8000, [
      e('Delivered', '12 Dec · Anse Royale, Mahé', ParcelEventState.active),
      e('Out for delivery', '12 Dec · Victoria, Mahé'),
    ]),
  ];
}
