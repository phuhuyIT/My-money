/// Safe integer-VND arithmetic expression evaluator for the fast-entry keypad.
///
/// Supports digits, `000` shortcut, `+`, `-`, `×` (or `*`), and `÷` (or `/`).
class CalculatorEngine {
  CalculatorEngine._();

  static const Set<String> _operators = {'+', '-', '×', '÷', '*', '/'};

  /// Appends a token (`0`..`9`, `000`, or operator) to [expression].
  static String append(String expression, String token) {
    if (_operators.contains(token)) {
      if (expression.isEmpty) {
        return '';
      }
      final last = expression[expression.length - 1];
      if (_operators.contains(last)) {
        return '${expression.substring(0, expression.length - 1)}$token';
      }
      return '$expression$token';
    }

    if (token == '000') {
      if (expression.isEmpty || _operators.contains(expression[expression.length - 1])) {
        return expression;
      }
      final currentNumber = _trailingNumber(expression);
      if (currentNumber == '0') {
        return expression;
      }
      if (currentNumber.length + 3 > 13) {
        return expression;
      }
      return '${expression}000';
    }

    // Single digit 0..9
    final currentNumber = _trailingNumber(expression);
    if (currentNumber == '0') {
      if (token == '0') return expression;
      return '${expression.substring(0, expression.length - 1)}$token';
    }
    if (currentNumber.length >= 13) {
      return expression;
    }
    return '$expression$token';
  }

  static String backspace(String expression) {
    if (expression.isEmpty) return '';
    return expression.substring(0, expression.length - 1);
  }

  static String _trailingNumber(String expression) {
    var idx = expression.length - 1;
    while (idx >= 0 && !_operators.contains(expression[idx])) {
      idx--;
    }
    return expression.substring(idx + 1);
  }

  static bool hasOperator(String expression) {
    for (var i = 0; i < expression.length; i++) {
      if (_operators.contains(expression[i])) return true;
    }
    return false;
  }

  /// Evaluates [expression] using standard operator precedence (`×`/`÷` before `+`/`-`).
  /// Returns `null` if invalid or division by zero occurs.
  static int? evaluate(String expression) {
    final trimmed = expression.trim();
    if (trimmed.isEmpty) return 0;

    final normalized = trimmed.replaceAll('×', '*').replaceAll('÷', '/');
    final tokens = <String>[];
    final buffer = StringBuffer();

    for (var i = 0; i < normalized.length; i++) {
      final ch = normalized[i];
      if (ch == '+' || ch == '-' || ch == '*' || ch == '/') {
        if (buffer.isEmpty) {
          if (ch == '-' && tokens.isEmpty) {
            buffer.write(ch);
            continue;
          }
          return null;
        }
        tokens.add(buffer.toString());
        buffer.clear();
        tokens.add(ch);
      } else if (ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57) {
        buffer.write(ch);
      } else {
        return null;
      }
    }

    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    } else if (tokens.isNotEmpty && _isAsciiOp(tokens.last)) {
      // Trailing operator: evaluate prefix cleanly for live preview
      tokens.removeLast();
    }

    if (tokens.isEmpty) return 0;

    // Pass 1: * and /
    final reduced = <dynamic>[];
    final first = double.tryParse(tokens[0]);
    if (first == null) return null;
    reduced.add(first);

    var i = 1;
    while (i < tokens.length) {
      final op = tokens[i];
      final rhs = double.tryParse(tokens[i + 1]);
      if (rhs == null) return null;
      if (op == '*' || op == '/') {
        final lhs = reduced.removeLast() as double;
        if (op == '*') {
          reduced.add(lhs * rhs);
        } else {
          if (rhs == 0) return null;
          reduced.add(lhs / rhs);
        }
      } else {
        reduced.add(op);
        reduced.add(rhs);
      }
      i += 2;
    }

    // Pass 2: + and -
    var acc = reduced[0] as double;
    var j = 1;
    while (j < reduced.length) {
      final op = reduced[j] as String;
      final rhs = reduced[j + 1] as double;
      acc = op == '+' ? acc + rhs : acc - rhs;
      j += 2;
    }

    if (!acc.isFinite) return null;
    return acc.round();
  }

  static bool _isAsciiOp(String s) => s == '+' || s == '-' || s == '*' || s == '/';
}
