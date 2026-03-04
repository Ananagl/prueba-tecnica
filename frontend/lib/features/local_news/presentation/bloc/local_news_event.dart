import 'package:equatable/equatable.dart';

abstract class LocalNewsEvent extends Equatable {
  const LocalNewsEvent();
  @override
  List<Object?> get props => [];
}

/// Load nearby articles using the device's GPS location.
class LoadLocalNewsEvent extends LocalNewsEvent {
  final double radiusKm;
  const LoadLocalNewsEvent({this.radiusKm = 25.0});
  @override
  List<Object?> get props => [radiusKm];
}

/// Change the search radius and reload articles.
class ChangeRadiusEvent extends LocalNewsEvent {
  final double radiusKm;
  const ChangeRadiusEvent(this.radiusKm);
  @override
  List<Object?> get props => [radiusKm];
}
