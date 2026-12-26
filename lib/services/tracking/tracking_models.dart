// Ship24 API response models.

class Ship24TrackingResponse {
  final Ship24Tracker tracker;
  final Ship24Shipment? shipment;
  final List<Ship24Event> events;

  const Ship24TrackingResponse({
    required this.tracker,
    this.shipment,
    this.events = const [],
  });

  factory Ship24TrackingResponse.fromJson(Map<String, dynamic> json) {
    return Ship24TrackingResponse(
      tracker: Ship24Tracker.fromJson(json['tracker'] as Map<String, dynamic>),
      shipment: json['shipment'] != null
          ? Ship24Shipment.fromJson(json['shipment'] as Map<String, dynamic>)
          : null,
      events: (json['events'] as List<dynamic>?)
              ?.map((e) => Ship24Event.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class Ship24Tracker {
  final String trackerId;
  final String trackingNumber;
  final bool isSubscribed;
  final bool isTracked;
  final String createdAt;

  const Ship24Tracker({
    required this.trackerId,
    required this.trackingNumber,
    this.isSubscribed = true,
    this.isTracked = false,
    this.createdAt = '',
  });

  factory Ship24Tracker.fromJson(Map<String, dynamic> json) {
    return Ship24Tracker(
      trackerId: json['trackerId'] as String? ?? '',
      trackingNumber: json['trackingNumber'] as String? ?? '',
      isSubscribed: json['isSubscribed'] as bool? ?? true,
      isTracked: json['isTracked'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}

class Ship24Shipment {
  final String? shipmentId;
  final String? statusCode;
  final String? statusCategory;
  final String statusMilestone;
  final String? originCountryCode;
  final String? destinationCountryCode;
  final Ship24Delivery? delivery;

  const Ship24Shipment({
    this.shipmentId,
    this.statusCode,
    this.statusCategory,
    this.statusMilestone = 'pending',
    this.originCountryCode,
    this.destinationCountryCode,
    this.delivery,
  });

  factory Ship24Shipment.fromJson(Map<String, dynamic> json) {
    return Ship24Shipment(
      shipmentId: json['shipmentId'] as String?,
      statusCode: json['statusCode'] as String?,
      statusCategory: json['statusCategory'] as String?,
      statusMilestone: json['statusMilestone'] as String? ?? 'pending',
      originCountryCode: json['originCountryCode'] as String?,
      destinationCountryCode: json['destinationCountryCode'] as String?,
      delivery: json['delivery'] != null
          ? Ship24Delivery.fromJson(json['delivery'] as Map<String, dynamic>)
          : null,
    );
  }
}

class Ship24Delivery {
  final String? estimatedDeliveryDate;
  final String? service;
  final String? signedBy;

  const Ship24Delivery({
    this.estimatedDeliveryDate,
    this.service,
    this.signedBy,
  });

  factory Ship24Delivery.fromJson(Map<String, dynamic> json) {
    return Ship24Delivery(
      estimatedDeliveryDate: json['estimatedDeliveryDate'] as String?,
      service: json['service'] as String?,
      signedBy: json['signedBy'] as String?,
    );
  }
}

class Ship24Event {
  final String eventId;
  final String trackingNumber;
  final String? status;
  final String occurrenceDatetime;
  final String? location;
  final String? courierCode;
  final String? statusCode;
  final String? statusCategory;
  final String statusMilestone;

  const Ship24Event({
    required this.eventId,
    required this.trackingNumber,
    this.status,
    required this.occurrenceDatetime,
    this.location,
    this.courierCode,
    this.statusCode,
    this.statusCategory,
    this.statusMilestone = 'pending',
  });

  factory Ship24Event.fromJson(Map<String, dynamic> json) {
    return Ship24Event(
      eventId: json['eventId'] as String? ?? '',
      trackingNumber: json['trackingNumber'] as String? ?? '',
      status: json['status'] as String?,
      occurrenceDatetime: json['occurrenceDatetime'] as String? ?? '',
      location: json['location'] as String?,
      courierCode: json['courierCode'] as String?,
      statusCode: json['statusCode'] as String?,
      statusCategory: json['statusCategory'] as String?,
      statusMilestone: json['statusMilestone'] as String? ?? 'pending',
    );
  }
}

/// Response wrapper for create tracker endpoint.
class Ship24CreateResponse {
  final Ship24Tracker? tracker;
  final List<Ship24Error> errors;

  const Ship24CreateResponse({this.tracker, this.errors = const []});

  factory Ship24CreateResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return Ship24CreateResponse(
      tracker: data?['tracker'] != null
          ? Ship24Tracker.fromJson(data!['tracker'] as Map<String, dynamic>)
          : null,
      errors: (json['errors'] as List<dynamic>?)
              ?.map((e) => Ship24Error.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  bool get hasErrors => errors.isNotEmpty;
}

/// Response wrapper for tracking results.
class Ship24ResultsResponse {
  final List<Ship24TrackingResponse> trackings;
  final List<Ship24Error> errors;

  const Ship24ResultsResponse({
    this.trackings = const [],
    this.errors = const [],
  });

  factory Ship24ResultsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return Ship24ResultsResponse(
      trackings: (data?['trackings'] as List<dynamic>?)
              ?.map((t) =>
                  Ship24TrackingResponse.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
      errors: (json['errors'] as List<dynamic>?)
              ?.map((e) => Ship24Error.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  bool get hasErrors => errors.isNotEmpty;
}

class Ship24Error {
  final String code;
  final String message;

  const Ship24Error({required this.code, required this.message});

  factory Ship24Error.fromJson(Map<String, dynamic> json) {
    return Ship24Error(
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }

  @override
  String toString() => '$code: $message';
}
