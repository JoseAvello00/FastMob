/// Ride categories. The whole FastMob fleet is electric; each category says
/// how much CO₂ an equivalent combustion vehicle would emit, which is what a
/// FastMob ride avoids.
enum RideCategory {
  eco(
    apiValue: 'eco',
    label: 'Eco',
    description: 'Compacto elétrico',
    sampleVehicle: 'BYD Dolphin Mini',
    avoidedCo2GramsPerKm: 120,
    etaSeconds: 240,
    baseCents: 400,
    perKmCents: 160,
    perMinuteCents: 20,
    minimumCents: 800,
  ),
  comfort(
    apiValue: 'comfort',
    label: 'Eco Conforto',
    description: 'Sedã elétrico espaçoso',
    sampleVehicle: 'BYD Seal',
    avoidedCo2GramsPerKm: 150,
    etaSeconds: 360,
    baseCents: 540,
    perKmCents: 216,
    perMinuteCents: 27,
    minimumCents: 1080,
  ),
  moto(
    apiValue: 'moto',
    label: 'Moto Elétrica',
    description: 'Mais ágil no trânsito',
    sampleVehicle: 'Voltz EVS',
    avoidedCo2GramsPerKm: 60,
    etaSeconds: 180,
    baseCents: 280,
    perKmCents: 112,
    perMinuteCents: 14,
    minimumCents: 560,
  );

  const RideCategory({
    required this.apiValue,
    required this.label,
    required this.description,
    required this.sampleVehicle,
    required this.avoidedCo2GramsPerKm,
    required this.etaSeconds,
    required this.baseCents,
    required this.perKmCents,
    required this.perMinuteCents,
    required this.minimumCents,
  });

  /// Value used by the API (`docs/api/rides.md`).
  final String apiValue;
  final String label;
  final String description;
  final String sampleVehicle;

  /// Illustrative estimate of a combustion vehicle of the same class.
  final int avoidedCo2GramsPerKm;

  /// Typical time for a driver to arrive.
  final int etaSeconds;

  final int baseCents;
  final int perKmCents;
  final int perMinuteCents;
  final int minimumCents;
}
