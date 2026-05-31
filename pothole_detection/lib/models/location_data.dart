import 'package:equatable/equatable.dart';

class LocationData extends Equatable {
  final double latitude;
  final double longitude;
  final double? heading;
  final double? speed;
  final double? accuracy;
  final DateTime timestamp;

  const LocationData({
    required this.latitude,
    required this.longitude,
    this.heading,
    this.speed,
    this.accuracy,
    required this.timestamp,
  });

  String get formattedCoords =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  String get formattedSpeed {
    if (speed == null) return '--';
    final kmh = speed! * 3.6;
    return '${kmh.toStringAsFixed(1)} km/h';
  }

  String get formattedHeading {
    if (heading == null) return '--';
    return '${heading!.toStringAsFixed(0)}°';
  }

  @override
  List<Object?> get props => [latitude, longitude, heading, speed, timestamp];
}
