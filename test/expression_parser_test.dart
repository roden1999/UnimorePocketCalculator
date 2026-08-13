import 'package:flutter_test/flutter_test.dart';
import 'package:unimore_pocket_calculator/src/services/expression_parser.dart';

void main() {
  final parser = ExpressionParser();

  test('uses multiplication precedence', () {
    expect(parser.evaluate('2+3×4'), 14);
  });

  test('supports decimals and unary negatives', () {
    expect(parser.evaluate('-2.5+1'), -1.5);
  });

  test('rejects division by zero and malformed expressions', () {
    expect(() => parser.evaluate('8÷0'), throwsFormatException);
    expect(() => parser.evaluate('2+'), throwsFormatException);
  });
}
