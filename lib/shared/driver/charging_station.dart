import 'package:latlong2/latlong.dart';

/// Electric vehicle charging station ("eletroposto").
class ChargingStation {
  const ChargingStation({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    required this.pricePerKwhCents,
    required this.connector,
    this.partnerBonusPercent = 0,
  });

  final String id;
  final String name;
  final String address;
  final LatLng location;
  final int pricePerKwhCents;

  /// Extra discount of partner stations, added to the driver's level.
  final int partnerBonusPercent;

  /// "CCS2 · 60 kW".
  final String connector;

  bool get isPartner => partnerBonusPercent > 0;
}

/// FICTITIOUS charging stations of Palmas (TO), for the demo. Positions are
/// near well-known places; names and prices are made up.
abstract final class ChargingStations {
  static const all = <ChargingStation>[
    ChargingStation(
      id: 'girassois',
      name: 'Eletroposto Girassóis',
      address: 'Av. Teotônio Segurado, Centro',
      location: LatLng(-10.1830, -48.3360),
      pricePerKwhCents: 219,
      connector: 'CCS2 · 60 kW',
      partnerBonusPercent: 10,
    ),
    ChargingStation(
      id: 'capim_dourado',
      name: 'Eletroposto Capim Dourado',
      address: 'Quadra 107 Norte',
      location: LatLng(-10.1722, -48.3318),
      pricePerKwhCents: 229,
      connector: 'CCS2 · 120 kW',
      partnerBonusPercent: 5,
    ),
    ChargingStation(
      id: 'graciosa',
      name: 'Eletroposto Orla da Graciosa',
      address: 'Orla do lago, Graciosa',
      location: LatLng(-10.1895, -48.3615),
      pricePerKwhCents: 199,
      connector: 'Tipo 2 · 22 kW',
    ),
    ChargingStation(
      id: 'cesamar',
      name: 'Eletroposto Cesamar',
      address: 'Quadra 506 Sul',
      location: LatLng(-10.2055, -48.3240),
      pricePerKwhCents: 189,
      connector: 'CCS2 · 50 kW',
      partnerBonusPercent: 10,
    ),
    ChargingStation(
      id: 'uft',
      name: 'Eletroposto UFT',
      address: 'Quadra 109 Norte, campus',
      location: LatLng(-10.1780, -48.3575),
      pricePerKwhCents: 209,
      connector: 'Tipo 2 · 22 kW',
      partnerBonusPercent: 5,
    ),
    ChargingStation(
      id: 'aeroporto',
      name: 'Eletroposto Aeroporto',
      address: 'Av. Teotônio Segurado, Sul',
      location: LatLng(-10.2890, -48.3560),
      pricePerKwhCents: 239,
      connector: 'CCS2 · 150 kW',
    ),
  ];

  static ChargingStation? byId(String id) {
    for (final station in all) {
      if (station.id == id) return station;
    }
    return null;
  }
}
