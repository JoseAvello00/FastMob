/// Electric vehicle model a driver can register. Battery and range come with
/// the model, so the driver does not type technical data.
class EvModel {
  const EvModel({
    required this.id,
    required this.name,
    required this.batteryKwh,
    required this.rangeKm,
    this.isMotorcycle = false,
  });

  final String id;
  final String name;

  /// Usable battery capacity.
  final int batteryKwh;

  /// Range on a full charge (manufacturer figure, rounded).
  final int rangeKm;
  final bool isMotorcycle;

  @override
  bool operator ==(Object other) => other is EvModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Models accepted by FastMob (all 100% electric). Figures are approximate.
abstract final class EvModels {
  static const all = <EvModel>[
    EvModel(
      id: 'byd_dolphin_mini',
      name: 'BYD Dolphin Mini',
      batteryKwh: 38,
      rangeKm: 280,
    ),
    EvModel(
      id: 'byd_dolphin',
      name: 'BYD Dolphin',
      batteryKwh: 44,
      rangeKm: 290,
    ),
    EvModel(id: 'byd_seal', name: 'BYD Seal', batteryKwh: 82, rangeKm: 460),
    EvModel(
      id: 'renault_kwid_etech',
      name: 'Renault Kwid E-Tech',
      batteryKwh: 27,
      rangeKm: 180,
    ),
    EvModel(id: 'gwm_ora_03', name: 'GWM Ora 03', batteryKwh: 48, rangeKm: 230),
    EvModel(id: 'volvo_ex30', name: 'Volvo EX30', batteryKwh: 64, rangeKm: 330),
    EvModel(
      id: 'voltz_evs',
      name: 'Voltz EVS (moto)',
      batteryKwh: 4,
      rangeKm: 120,
      isMotorcycle: true,
    ),
  ];

  static EvModel? byId(String id) {
    for (final model in all) {
      if (model.id == id) return model;
    }
    return null;
  }
}
