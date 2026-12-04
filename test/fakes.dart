import 'dart:async';

import 'package:fastmob/shared/app_services.dart';
import 'package:fastmob/shared/driver/driver_service.dart';
import 'package:fastmob/shared/map/city_map.dart';
import 'package:fastmob/shared/places/place.dart';
import 'package:fastmob/shared/places/place_search.dart';
import 'package:fastmob/shared/rides/ride.dart';
import 'package:fastmob/shared/rides/ride_estimate.dart';
import 'package:fastmob/shared/rides/ride_estimator.dart';
import 'package:fastmob/shared/rides/ride_service.dart';
import 'package:fastmob/shared/session/user_session.dart';
import 'package:fastmob/scenes/login/login_coordinator.dart';
import 'package:fastmob/scenes/login/login_result.dart';
import 'package:fastmob/scenes/login/server_login.dart';
import 'package:fastmob/scenes/sign_up/server_sign_up.dart';
import 'package:fastmob/scenes/sign_up/sign_up_coordinator.dart';
import 'package:fastmob/scenes/sign_up/sign_up_result.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const testSession = UserSession(token: 't', name: 'Ana Ribeiro');

/// Offline services without delays.
AppServices testServices({
  RideService? rideService,
  DriverService? driverService,
}) => AppServices(
  serverLogin: const DefaultServerLogin(delay: Duration.zero),
  serverSignUp: const DefaultServerSignUp(delay: Duration.zero),
  placeSearch: const DefaultPlaceSearch(),
  rideEstimator: const DefaultRideEstimator(),
  rideService:
      rideService ??
      DefaultRideService(delay: Duration.zero, assignAfterPolls: 1),
  driverService: driverService ?? DefaultDriverService(delay: Duration.zero),
);

/// No network tiles in tests.
void disableMapTiles() => CityMap.debugDisableTiles = true;

/// Resizes the test screen, MediaQuery included (unlike
/// `binding.setSurfaceSize`, which leaves MediaQuery at 800x600 and so breaks
/// layouts that size themselves from the screen height).
void useScreenSize(WidgetTester tester, [Size size = const Size(800, 1400)]) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

/// For widgets that need a Material ancestor but no scaffold of their own.
Widget appWithScaffold(Widget child) =>
    app(Scaffold(body: SingleChildScrollView(child: child)));

Future<RideDraft> draftTo(Place destination) async {
  final estimate = await const DefaultRideEstimator().estimate(
    origin: Palmas.myLocation,
    destination: destination,
  );
  return RideDraft(
    origin: Palmas.myLocation,
    destination: destination,
    estimate: estimate,
    quote: estimate.quotes.first,
  );
}

class FakeServerLogin implements ServerLogin {
  FakeServerLogin(this.result);

  final LoginResult result;
  int calls = 0;

  @override
  Future<LoginResult> fetchLogin({
    required String email,
    required String password,
  }) async {
    calls++;
    return result;
  }
}

class FakeLoginCoordinator implements LoginCoordinator {
  UserSession? shownHomeWith;
  int forgotCalls = 0;

  @override
  void showHome(BuildContext context, UserSession session) {
    shownHomeWith = session;
  }

  @override
  void showForgotPassword(BuildContext context) => forgotCalls++;
}

class FakeServerSignUp implements ServerSignUp {
  FakeServerSignUp(this.result);

  final SignUpResult result;
  SignUpRequest? lastRequest;

  @override
  Future<SignUpResult> register(SignUpRequest request) async {
    lastRequest = request;
    return result;
  }
}

class FakeSignUpCoordinator implements SignUpCoordinator {
  UserSession? shownHomeWith;
  int termsCalls = 0;

  @override
  void showHome(BuildContext context, UserSession session) {
    shownHomeWith = session;
  }

  @override
  void showTerms(BuildContext context) => termsCalls++;
}

/// Ride service whose answers the test sets one by one.
class ScriptedRideService implements RideService {
  RideResult? requestAnswer;
  final List<RideResult> fetchAnswers = [];
  RideResult? cancelAnswer;
  int fetchCalls = 0;

  @override
  Future<RideResult> requestRide(
    RideDraft draft,
    PaymentMethod payment,
  ) async => requestAnswer ?? const RideFailure('sem resposta');

  @override
  Future<RideResult> fetchRide(String id) async {
    fetchCalls++;
    return fetchAnswers.isEmpty
        ? const RideFailure('sem resposta')
        : fetchAnswers.removeAt(0);
  }

  @override
  Future<RideResult> cancelRide(String id) async =>
      cancelAnswer ?? const RideFailure('sem resposta');

  RatingResult? rateAnswer;
  final List<RideRating> ratings = [];

  /// When set, [rateRide] waits for it, so a test can tap twice mid-request.
  Completer<void>? rateGate;

  @override
  Future<RatingResult> rateRide(String id, RideRating rating) async {
    ratings.add(rating);
    await rateGate?.future;
    return rateAnswer ?? const RatingFailure('sem resposta');
  }
}
