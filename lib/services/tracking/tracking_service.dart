import '../../data/models/parcel.dart';

/// Abstract tracking service — decouples the app from any specific API provider.
abstract class TrackingService {
  /// Create a tracker and get initial results for a tracking number.
  /// Returns the parcel with populated events, or throws on failure.
  Future<Parcel> trackParcel({
    required String trackingNumber,
    String? courierCode,
    String destinationCountryCode = 'SC', // Seychelles
  });

  /// Refresh tracking data for an existing parcel.
  /// Returns an updated parcel with the latest events.
  Future<Parcel> refreshParcel(Parcel existing);
}

class TrackingException implements Exception {
  final String message;
  final String? code;

  const TrackingException(this.message, {this.code});

  @override
  String toString() => 'TrackingException: $message${code != null ? ' ($code)' : ''}';
}
