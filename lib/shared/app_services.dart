import '../scenes/login/server_login.dart';
import '../scenes/sign_up/server_sign_up.dart';
import 'driver/driver_service.dart';
import 'places/place_search.dart';
import 'rides/ride_estimator.dart';
import 'rides/ride_service.dart';

/// The services the app runs on, created once in `main` and passed to every
/// factory. Swapping a mock for a real implementation happens only here.
class AppServices {
  const AppServices({
    required this.serverLogin,
    required this.serverSignUp,
    required this.placeSearch,
    required this.rideEstimator,
    required this.rideService,
    required this.driverService,
  });

  /// Everything offline: the app runs without a backend.
  factory AppServices.mock() => AppServices(
    serverLogin: const DefaultServerLogin(),
    serverSignUp: const DefaultServerSignUp(),
    placeSearch: const DefaultPlaceSearch(),
    rideEstimator: const DefaultRideEstimator(),
    rideService: DefaultRideService(),
    driverService: DefaultDriverService(),
  );

  /// Login and sign up against the real API (`docs/api/auth.md`); rides stay
  /// simulated until the backend implements `docs/api/rides.md`.
  factory AppServices.realAuth() => AppServices(
    serverLogin: ServerLoginReal(),
    serverSignUp: ServerSignUpReal(),
    placeSearch: const DefaultPlaceSearch(),
    rideEstimator: const DefaultRideEstimator(),
    rideService: DefaultRideService(),
    driverService: DefaultDriverService(),
  );

  final ServerLogin serverLogin;
  final ServerSignUp serverSignUp;
  final PlaceSearch placeSearch;
  final RideEstimator rideEstimator;
  final RideService rideService;

  /// Driver area: profile, offers, charging stations (always simulated).
  final DriverService driverService;
}
