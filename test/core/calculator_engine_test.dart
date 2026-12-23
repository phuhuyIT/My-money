import 'package:flutter_test/flutter_test.dart';
import 'package:my_money/core/utils/calculator_engine.dart';

void main() {
  group('CalculatorEngine', () {
    test('append handles digits, leading zero, and 000 shortcut', () {
      var expr = '';
      expect(CalculatorEngine.append(expr, '000'), '');
      expect(CalculatorEngine.append(expr, '+'), '');

      expr = CalculatorEngine.append(expr, '0');
      expect(expr, '0');
      expr = CalculatorEngine.append(expr, '0');
      expect(expr, '0');
      expr = CalculatorEngine.append(expr, '000');
      expect(expr, '0');

      expr = CalculatorEngine.append(expr, '5');
      expect(expr, '5');
      expr = CalculatorEngine.append(expr, '000');
      expect(expr, '5000');
    });

    test('append replaces consecutive operators and enforces 13-digit limit', () {
      var expr = '120+';
      expr = CalculatorEngine.append(expr, '×');
      expect(expr, '120×');
      expect(CalculatorEngine.append(expr, '000'), '120×');

      var big = '1234567890123';
      expect(CalculatorEngine.append(big, '4'), big);
      expect(CalculatorEngine.append('12345678901', '000'), '12345678901');
      expect(CalculatorEngine.append('1234567890', '000'), '1234567890000');
    });

    test('evaluate respects operator precedence and unicode operators', () {
      expect(CalculatorEngine.evaluate(''), 0);
      expect(CalculatorEngine.evaluate('50000'), 50000);
      expect(CalculatorEngine.evaluate('10000+25000×2'), 60000);
      expect(CalculatorEngine.evaluate('100000-15000×3+5000÷2'), 57500);
      expect(CalculatorEngine.evaluate('50000+'), 50000);
    });

    test('evaluate handles negative start, division by zero, and invalid inputs', () {
      expect(CalculatorEngine.evaluate('-5000+12000'), 7000);
      expect(CalculatorEngine.evaluate('10000÷0'), isNull);
      expect(CalculatorEngine.evaluate('100/0'), isNull);
      expect(CalculatorEngine.evaluate('12a+3'), isNull);
      expect(CalculatorEngine.evaluate('+100'), isNull);
    });

    test('evaluate supports multi-billion VND integer amounts', () {
      expect(
        CalculatorEngine.evaluate('1500000000+2500000000'),
        4000000000,
      );
    });

    test('backspace and hasOperator behave accurately', () {
      expect(CalculatorEngine.backspace(''), '');
      expect(CalculatorEngine.backspace('12+3'), '12+');
      expect(CalculatorEngine.hasOperator('12345'), isFalse);
      expect(CalculatorEngine.hasOperator('12+34'), isTrue);
      expect(CalculatorEngine.hasOperator('12×34'), isTrue);
    });
  });
}
