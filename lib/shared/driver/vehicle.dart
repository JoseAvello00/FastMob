import 'ev_models.dart';

/// Field of the vehicle form, used to attach errors to a field.
enum VehicleField { model, plate, color, year }

/// The driver's electric vehicle.
class Vehicle {
  const Vehicle({
    required this.model,
    required this.plate,
    required this.color,
    required this.year,
  });

  final EvModel model;

  /// Normalized: uppercase, no hyphen ("RKT2E31").
  final String plate;
  final String color;
  final int year;

  /// "RKT2E31" -> "RKT-2E31"; old plates "ABC1234" -> "ABC-1234".
  String get displayPlate => plate.length == 7
      ? '${plate.substring(0, 3)}-${plate.substring(3)}'
      : plate;

  /// "BYD Dolphin Mini branco".
  String get description => '${model.name} ${color.toLowerCase()}'.trim();

  static const minYear = 2015;

  /// Mercosul (ABC1D23) or the old Brazilian pattern (ABC1234).
  static final _platePattern = RegExp(r'^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$');

  /// Uppercase without spaces or hyphens.
  static String normalizePlate(String value) =>
      value.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

  static bool isValidPlate(String value) =>
      _platePattern.hasMatch(normalizePlate(value));

  /// Errors of a vehicle form; empty when everything is valid.
  static Map<VehicleField, String> validate({
    required EvModel? model,
    required String plate,
    required String color,
    required String year,
    required int currentYear,
  }) {
    final errors = <VehicleField, String>{};
    if (model == null) errors[VehicleField.model] = 'Escolha o modelo.';
    if (!isValidPlate(plate)) {
      errors[VehicleField.plate] = 'Placa inválida. Ex.: RKT-2E31 ou ABC-1234.';
    }
    if (color.trim().length < 2) errors[VehicleField.color] = 'Informe a cor.';
    final parsed = int.tryParse(year.trim());
    if (parsed == null || parsed < minYear || parsed > currentYear + 1) {
      errors[VehicleField.year] = 'Ano entre $minYear e ${currentYear + 1}.';
    }
    return errors;
  }
}
