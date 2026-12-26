import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import 'tracking_api_client.dart';

class Courier {
  final String code;
  final String name;

  const Courier({required this.code, required this.name});
}

/// Fetches and caches the full courier list from Ship24.
final courierListProvider = FutureProvider<List<Courier>>((ref) async {
  final client = Ship24ApiClient(apiKey: ParclConfig.ship24ApiKey);
  final raw = await client.getCouriers();
  return raw
      .map((c) => Courier(
            code: c['courierCode'] as String? ?? '',
            name: c['courierName'] as String? ?? '',
          ))
      .where((c) => c.code.isNotEmpty && c.name.isNotEmpty)
      .toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
});
