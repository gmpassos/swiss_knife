import 'package:swiss_knife/swiss_knife.dart';
import 'package:test/test.dart';

void main() {
  test('parseInt returns the default for non finite numbers', () {
    for (final value in ['NaN', 'Infinity', '1e999', double.nan]) {
      expect(parseInt(value, 7), equals(7), reason: '$value');
    }
  });

  test('inline lists skip invalid entries, like the List input', () {
    expect(parseIntsFromInlineList('1,a,2'), equals([1, 2]));
    expect(parseIntList('1,2,', [9]), equals([1, 2]));
    expect(parseIntList('x', [9]), equals([9]));
    expect(parseNumsFromInlineList('1.5,x'), equals([1.5]));
    expect(parseDoublesFromInlineList('x,2'), equals([2.0]));
    expect(parseBoolsFromInlineList('yes,,no', ','), equals([true, false]));
  });
}
