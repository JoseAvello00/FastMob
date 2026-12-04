import 'dart:math' as math;

import 'package:flutter/services.dart';

/// 240 -> "4 min". Never shows less than one minute.
String formatEta(int seconds) => '${math.max(1, (seconds / 60).round())} min';

/// 850 -> "850 g", 2140 -> "2,1 kg".
String formatCo2(int grams) {
  if (grams < 1000) return '$grams g';
  return '${(grams / 1000).toStringAsFixed(1).replaceAll('.', ',')} kg';
}

/// 650 -> "650 m", 14200 -> "14,2 km".
String formatDistance(int meters) {
  if (meters < 1000) return '$meters m';
  return '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
}

/// Keeps only the digits of a phone number: "(63) 99999-0000" -> "63999990000".
String phoneDigits(String value) => value.replaceAll(RegExp(r'\D'), '');

/// Masks a Brazilian mobile number while typing: "(63) 99999-0000".
class BrazilianPhoneFormatter extends TextInputFormatter {
  const BrazilianPhoneFormatter();

  static String format(String value) {
    final digits = phoneDigits(value);
    final d = digits.length > 11 ? digits.substring(0, 11) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 0) buffer.write('(');
      if (i == 2) buffer.write(') ');
      if (i == 7) buffer.write('-');
      buffer.write(d[i]);
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = phoneDigits(newValue.text);
    // Backspace over a mask character ("(", ")", " ", "-") removed no digit:
    // drop the digit before it, or the cursor would get stuck.
    final deleting = newValue.text.length < oldValue.text.length;
    if (deleting && digits == phoneDigits(oldValue.text) && digits.isNotEmpty) {
      digits = digits.substring(0, digits.length - 1);
    }
    final text = format(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Uppercases what is typed (vehicle plates).
class UpperCaseFormatter extends TextInputFormatter {
  const UpperCaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
