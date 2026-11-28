import '../places/place.dart';
import 'ride_category.dart';

export 'ride_rating.dart';
export 'ride_result.dart';

enum PaymentMethod {
  pix('pix', 'Pix'),
  card('card', 'Cartão'),
  cash('cash', 'Dinheiro');

  const PaymentMethod(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// Life cycle of a ride, as in `docs/api/rides.md`.
enum RideStatus {
  searching('searching', 'Procurando motorista'),
  driverAssigned('driver_assigned', 'Motorista confirmado'),
  driverArriving('driver_arriving', 'Motorista a caminho'),
  inProgress('in_progress', 'Em viagem'),
  completed('completed', 'Concluída'),
  cancelled('cancelled', 'Cancelada'),
  noDriver('no_driver', 'Sem motoristas');

  const RideStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  bool get hasDriver =>
      this == driverAssigned || this == driverArriving || this == inProgress;
}

class Driver {
  const Driver({
    required this.id,
    required this.name,
    required this.rating,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.plate,
    required this.batteryPercent,
  });

  final String id;
  final String name;
  final double rating;
  final String vehicleModel;
  final String vehicleColor;
  final String plate;

  /// Charge of the electric vehicle, 0 to 100.
  final int batteryPercent;

  String get vehicle => '$vehicleModel $vehicleColor'.trim();
}

class Ride {
  const Ride({
    required this.id,
    required this.status,
    required this.category,
    required this.origin,
    required this.destination,
    required this.priceCents,
    required this.paymentMethod,
    required this.co2AvoidedGrams,
    this.driver,
    this.etaSeconds,
  });

  final String id;
  final RideStatus status;
  final RideCategory category;
  final Place origin;
  final Place destination;
  final int priceCents;
  final PaymentMethod paymentMethod;
  final int co2AvoidedGrams;
  final Driver? driver;

  /// Time for the driver to arrive (or to reach the destination while
  /// `inProgress`).
  final int? etaSeconds;

  Ride copyWith({RideStatus? status, Driver? driver, int? etaSeconds}) {
    return Ride(
      id: id,
      status: status ?? this.status,
      category: category,
      origin: origin,
      destination: destination,
      priceCents: priceCents,
      paymentMethod: paymentMethod,
      co2AvoidedGrams: co2AvoidedGrams,
      driver: driver ?? this.driver,
      etaSeconds: etaSeconds ?? this.etaSeconds,
    );
  }
}
