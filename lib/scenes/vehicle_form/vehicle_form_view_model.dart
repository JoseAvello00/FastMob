import 'package:flutter/widgets.dart';

import '../../shared/driver/driver_service.dart';
import '../../shared/driver/ev_models.dart';
import '../../shared/driver/vehicle.dart';
import '../../shared/safe_notifier.dart';
import 'vehicle_form_coordinator.dart';

/// Register or edit the driver's electric vehicle.
///
/// Field errors only show after the first save attempt.
class VehicleFormViewModel extends ChangeNotifier with SafeNotifier {
  VehicleFormViewModel({
    required this._driverService,
    required this._coordinator,
    Vehicle? current,
    int? currentYear,
  }) : isEditing = current != null,
       currentYear = currentYear ?? DateTime.now().year,
       _model = current?.model,
       _plate = current?.displayPlate ?? '',
       _color = current?.color ?? '',
       _year = current?.year.toString() ?? '';

  final DriverService _driverService;
  final VehicleFormCoordinator _coordinator;

  final bool isEditing;
  final int currentYear;

  EvModel? _model;
  String _plate;
  String _color;
  String _year;
  bool _submitted = false;
  bool _isSaving = false;
  String? _errorMessage;

  List<EvModel> get models => EvModels.all;
  EvModel? get model => _model;
  String get plate => _plate;
  String get color => _color;
  String get year => _year;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Map<VehicleField, String> validate() => Vehicle.validate(
    model: _model,
    plate: _plate,
    color: _color,
    year: _year,
    currentYear: currentYear,
  );

  String? errorFor(VehicleField field) => _submitted ? validate()[field] : null;

  void _changed() {
    _errorMessage = null;
    notifyListeners();
  }

  void onModelChanged(EvModel? value) {
    _model = value;
    _changed();
  }

  void onPlateChanged(String value) {
    _plate = value;
    _changed();
  }

  void onColorChanged(String value) {
    _color = value;
    _changed();
  }

  void onYearChanged(String value) {
    _year = value;
    _changed();
  }

  /// Saves the vehicle; true when the server accepted it.
  Future<bool> submit() async {
    if (_isSaving) return false;
    _submitted = true;
    _errorMessage = null;
    final model = _model;
    if (validate().isNotEmpty || model == null) {
      notifyListeners();
      return false;
    }

    _isSaving = true;
    notifyListeners();
    final result = await _driverService.saveVehicle(
      Vehicle(
        model: model,
        plate: Vehicle.normalizePlate(_plate),
        color: _color.trim(),
        year: int.parse(_year.trim()),
      ),
    );
    _isSaving = false;
    if (result case DriverFailure(:final message)) _errorMessage = message;
    notifyListeners();
    return result is DriverSuccess;
  }

  void close(BuildContext context) => _coordinator.close(context);
}
