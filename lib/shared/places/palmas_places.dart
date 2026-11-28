import 'package:latlong2/latlong.dart';

import 'place.dart';

/// Palmas (TO): service area and well-known places.
///
/// Coordinates are approximate (checked by eye on OpenStreetMap); confirm
/// them at openstreetmap.org before a demo.
abstract final class Palmas {
  static const LatLng center = LatLng(-10.1844, -48.3336);

  /// Corners of the service area; the map never leaves this box.
  static const LatLng serviceAreaSouthWest = LatLng(-10.40, -48.48);
  static const LatLng serviceAreaNorthEast = LatLng(-10.05, -48.20);

  /// Stand-in for the device location until GPS is added.
  static const Place myLocation = Place(
    id: 'my_location',
    name: 'Meu local',
    address: 'Quadra 104 Sul, Palmas',
    location: LatLng(-10.1890, -48.3305),
  );

  static const List<Place> places = [
    Place(
      id: 'girassois',
      name: 'Praça dos Girassóis',
      address: 'Centro, Palmas',
      location: LatLng(-10.1844, -48.3336),
    ),
    Place(
      id: 'airport',
      name: 'Aeroporto de Palmas',
      address: 'Av. Joaquim Teotônio Segurado, Sul',
      location: LatLng(-10.2915, -48.3570),
    ),
    Place(
      id: 'cesamar',
      name: 'Parque Cesamar',
      address: 'Quadra 506 Sul, Palmas',
      location: LatLng(-10.2040, -48.3215),
    ),
    Place(
      id: 'uft',
      name: 'UFT · Campus Palmas',
      address: 'Quadra 109 Norte, Palmas',
      location: LatLng(-10.1790, -48.3600),
    ),
    Place(
      id: 'graciosa',
      name: 'Praia da Graciosa',
      address: 'Orla do lago, Palmas',
      location: LatLng(-10.1880, -48.3640),
    ),
    Place(
      id: 'capim_dourado',
      name: 'Capim Dourado Shopping',
      address: 'Quadra 107 Norte, Palmas',
      location: LatLng(-10.1735, -48.3330),
    ),
    Place(
      id: 'rodoviaria',
      name: 'Rodoviária de Palmas',
      address: 'Quadra 1002 Sul, Palmas',
      location: LatLng(-10.2470, -48.3240),
    ),
  ];
}
