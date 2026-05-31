import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/location_data.dart';
import '../services/gps_service.dart';

final gpsServiceProvider = Provider<GpsService>((ref) {
  final service = GpsService();
  ref.onDispose(service.dispose);
  return service;
});

final gpsStreamProvider = StreamProvider<LocationData>((ref) async* {
  final service = ref.watch(gpsServiceProvider);
  await service.startTracking();
  yield* service.locationStream;
});

final currentLocationProvider = Provider<LocationData?>((ref) {
  return ref.watch(gpsStreamProvider).valueOrNull;
});
