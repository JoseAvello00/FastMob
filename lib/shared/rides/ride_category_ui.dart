import 'package:flutter/material.dart';

import 'ride.dart';
import 'ride_category.dart';

/// Icons belong to the UI layer, so they live apart from the domain enums.
extension RideCategoryUi on RideCategory {
  IconData get icon => switch (this) {
    RideCategory.eco => Icons.electric_car_outlined,
    RideCategory.comfort => Icons.directions_car_filled_outlined,
    RideCategory.moto => Icons.electric_moped_outlined,
  };
}

extension PaymentMethodUi on PaymentMethod {
  IconData get icon => switch (this) {
    PaymentMethod.pix => Icons.pix,
    PaymentMethod.card => Icons.credit_card,
    PaymentMethod.cash => Icons.payments_outlined,
  };
}
