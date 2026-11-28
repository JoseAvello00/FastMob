import 'package:fastmob/shared/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatters', () {
    test('eta in minutes, never below one', () {
      expect(formatEta(240), '4 min');
      expect(formatEta(10), '1 min');
    });

    test('CO₂ in grams or kilograms', () {
      expect(formatCo2(850), '850 g');
      expect(formatCo2(2140), '2,1 kg');
    });

    test('distance in meters or kilometers', () {
      expect(formatDistance(650), '650 m');
      expect(formatDistance(14200), '14,2 km');
    });

    test('phone mask', () {
      expect(BrazilianPhoneFormatter.format('63'), '(63');
      expect(BrazilianPhoneFormatter.format('639999'), '(63) 9999');
      expect(BrazilianPhoneFormatter.format('63999990000'), '(63) 99999-0000');
      expect(
        BrazilianPhoneFormatter.format('6399999000012'),
        '(63) 99999-0000',
      );
      final edited = const BrazilianPhoneFormatter().formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '63999990000'),
      );
      expect(edited.text, '(63) 99999-0000');
      expect(edited.selection.baseOffset, edited.text.length);

      // Deleting a mask character (the space) still removes a digit.
      final back = const BrazilianPhoneFormatter().formatEditUpdate(
        const TextEditingValue(text: '(63) 9999'),
        const TextEditingValue(text: '(63)9999'),
      );
      expect(back.text, '(63) 999');
    });
  });
}
