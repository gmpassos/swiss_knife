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

  test('formatPercent without preserveExponent uses plain notation', () {
    String plain(num n, {int precision = 2, bool isRatio = false}) =>
        formatPercent(
          n,
          precision: precision,
          isRatio: isRatio,
          preserveExponent: false,
        );

    expect(plain(1.2e-7), equals('0.00%'));
    expect(plain(1.2e-7, precision: 8), equals('0.00000012%'));
    expect(plain(-1.2e-7, precision: 8), equals('-0.00000012%'));
    expect(plain(1e-7, precision: 10), equals('0.0000001%'));
    expect(
      plain(1.2e-25, precision: 30),
      equals('0.00000000000000000000000012%'),
    );
    expect(plain(1.5e22), equals('15000000000000000000000%'));
    expect(plain(-1.5e22), equals('-15000000000000000000000%'));
    expect(plain(1.5e20, isRatio: true), equals('15000000000000000000000%'));

    // Values without an exponent are not affected:
    expect(plain(33), equals('33%'));
    expect(plain(100 / 3), equals('33.33%'));
  });

  test('formatPercent with precision 0 shows the whole integer part', () {
    expect(formatPercent(33.9, precision: 0), equals('33%'));
    expect(formatPercent(-33.9, precision: 0), equals('-33%'));
    expect(formatPercent(1.2e-7, precision: 0), equals('0%'));
    expect(
      formatPercent(1.5e22, precision: 0),
      equals('15000000000000000000000%'),
    );
  });
}
