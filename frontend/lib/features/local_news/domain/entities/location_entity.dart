import 'package:equatable/equatable.dart';

/// Domain entity for the device's current GPS position.
/// [Architecture rule 2.1] Pure Dart — no platform packages.
class LocationEntity extends Equatable {
  final double lat;
  final double lng;
  final double? accuracyMeters;

  /// Reverse-geocoded label, e.g. "Bogotá, Colombia". Populated when available.
  final String? label;

  const LocationEntity({
    required this.lat,
    required this.lng,
    this.accuracyMeters,
    this.label,
  });

  LocationEntity copyWith({String? label}) => LocationEntity(
        lat: lat,
        lng: lng,
        accuracyMeters: accuracyMeters,
        label: label ?? this.label,
      );

  @override
  List<Object?> get props => [lat, lng];
}
