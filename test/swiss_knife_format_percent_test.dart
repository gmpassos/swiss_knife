import 'package:swiss_knife/swiss_knife.dart';
import 'package:test/test.dart';

void main() {
  test('formatPercent keeps the exponent', () {
    expect(formatPercent(1.2e-7), equals('1.2e-7%'));
    expect(formatPercent(1.5e22), equals('1.5e+22%'));
    expect(formatPercent(1e-7), equals('1e-7%'));
  });

  test('formatPercent cuts the decimals before the exponent', () {
    expect(formatPercent(1.23456789e-7), equals('1.23e-7%'));
    expect(formatPercent(-1.23456789e-7), equals('-1.23e-7%'));
    expect(formatPercent(1.23456789e22), equals('1.23e+22%'));
    expect(formatPercent(1.23456789e-7, precision: 4), equals('1.2345e-7%'));
    expect(formatPercent(1.23456e-10, isRatio: true), equals('1.23e-8%'));
  });
}
