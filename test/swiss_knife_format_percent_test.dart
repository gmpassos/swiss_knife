import 'package:swiss_knife/swiss_knife.dart';
import 'package:test/test.dart';

void main() {
  test('formatPercent keeps the exponent', () {
    expect(formatPercent(1.2e-7), equals('1.2e-7%'));
    expect(formatPercent(1.5e22), equals('1.5e+22%'));
    expect(formatPercent(1e-7), equals('1e-7%'));
  });
}
