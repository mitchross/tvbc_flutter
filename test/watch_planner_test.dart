import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_flutter/details/calculator_utils.dart';

void main() {
  test('Viewing days round up from adjusted minutes', () {
    expect(CalculatorUtils.viewingDaysForMinutes(2995, 60), 50);
    expect(CalculatorUtils.viewingDaysForMinutes(2933, 60), 49);
    expect(CalculatorUtils.viewingDaysForMinutes(352, 60), 6);
  });
}
