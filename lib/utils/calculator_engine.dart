import 'dart:math' as math;

enum _TokenType {
  number,
  plus,
  minus,
  multiply,
  divide,
  sqrt,
  square,
  cube,
  percent,
  leftParen,
  rightParen,
}

class _Token {
  const _Token(this.type, [this.numberValue]);

  final _TokenType type;
  final double? numberValue;
}

/// Motor puro en Dart para tokenizar, analizar y evaluar expresiones
/// matemáticas respetando precedencia de operadores:
/// 1. Paréntesis `(...)`
/// 2. Operadores postfijos `²`, `³`, `%`
/// 3. Raíz cuadrada `√`
/// 4. Signo unario `+`, `-`
/// 5. Multiplicación `×` (incluyendo implícita) y división `÷`
/// 6. Suma `+` y resta `-`
class CalculatorEngine {
  const CalculatorEngine._();

  /// Evalúa [expression] y devuelve el resultado numérico, o `null` si existe
  /// un error de sintaxis, división por cero o raíz de número negativo.
  static double? evaluate(String expression) {
    final tokens = _tokenize(expression);
    if (tokens == null || tokens.isEmpty) return null;

    final parser = _ExpressionParser(tokens);
    final result = parser.parse();

    if (result == null || result.isNaN || result.isInfinite) {
      return null;
    }
    return result;
  }

  /// Formatea un número evitando ceros decimales innecesarios y errores de
  /// precisión de punto flotante (por ejemplo, `0.1 + 0.2 = 0.3`).
  static String formatNumber(double value) {
    if (value == 0) return '0';

    if (value.abs() >= 1e12 || value.abs() < 1e-6) {
      return value.toStringAsExponential(4);
    }

    final fixed = value.toStringAsFixed(10);
    return fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static List<_Token>? _tokenize(String input) {
    final tokens = <_Token>[];
    var i = 0;

    while (i < input.length) {
      final char = input[i];

      if (char == ' ') {
        i++;
        continue;
      }

      if (_isDigit(char) || char == '.') {
        final start = i;
        var hasDot = false;

        while (i < input.length && (_isDigit(input[i]) || input[i] == '.')) {
          if (input[i] == '.') {
            if (hasDot) return null;
            hasDot = true;
          }
          i++;
        }

        final raw = input.substring(start, i);
        if (raw == '.') return null;

        final parsed = double.tryParse(raw);
        if (parsed == null) return null;

        tokens.add(_Token(_TokenType.number, parsed));
        continue;
      }

      switch (char) {
        case '+':
          tokens.add(const _Token(_TokenType.plus));
        case '-':
          tokens.add(const _Token(_TokenType.minus));
        case '×':
        case '*':
          tokens.add(const _Token(_TokenType.multiply));
        case '÷':
        case '/':
          tokens.add(const _Token(_TokenType.divide));
        case '√':
          tokens.add(const _Token(_TokenType.sqrt));
        case '²':
          tokens.add(const _Token(_TokenType.square));
        case '³':
          tokens.add(const _Token(_TokenType.cube));
        case '%':
          tokens.add(const _Token(_TokenType.percent));
        case '(':
          tokens.add(const _Token(_TokenType.leftParen));
        case ')':
          tokens.add(const _Token(_TokenType.rightParen));
        default:
          return null;
      }
      i++;
    }

    return tokens;
  }

  static bool _isDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }
}

class _ExpressionParser {
  _ExpressionParser(this._tokens);

  final List<_Token> _tokens;
  int _pos = 0;

  bool get _isAtEnd => _pos >= _tokens.length;
  _Token get _current => _tokens[_pos];

  double? parse() {
    final value = _parseExpression();
    if (value == null || !_isAtEnd) return null;
    return value;
  }

  // expression := term ( ('+' | '-') term )*
  double? _parseExpression() {
    final first = _parseTerm();
    if (first == null) return null;
    var left = first;

    while (!_isAtEnd &&
        (_current.type == _TokenType.plus ||
            _current.type == _TokenType.minus)) {
      final op = _current.type;
      _pos++;

      final right = _parseTerm();
      if (right == null) return null;

      left = op == _TokenType.plus ? left + right : left - right;
    }

    return left;
  }

  // term := unary ( ('×' | '÷' | multiplicación implícita) unary )*
  double? _parseTerm() {
    final first = _parseUnary();
    if (first == null) return null;
    var left = first;

    while (!_isAtEnd) {
      if (_current.type == _TokenType.multiply ||
          _current.type == _TokenType.divide) {
        final op = _current.type;
        _pos++;

        final right = _parseUnary();
        if (right == null) return null;

        if (op == _TokenType.multiply) {
          left *= right;
        } else {
          if (right == 0) return null;
          left /= right;
        }
      } else if (_startsImplicitMultiplication(_current.type)) {
        // Soporta expresiones como 2(3+4), (2)(3), 2√9 o 2²(3).
        final right = _parseUnary();
        if (right == null) return null;
        left *= right;
      } else {
        break;
      }
    }

    return left;
  }

  bool _startsImplicitMultiplication(_TokenType type) {
    return type == _TokenType.leftParen ||
        type == _TokenType.sqrt ||
        type == _TokenType.number;
  }

  // unary := ('+' | '-') unary | radical
  double? _parseUnary() {
    if (_isAtEnd) return null;

    if (_current.type == _TokenType.plus) {
      _pos++;
      return _parseUnary();
    }

    if (_current.type == _TokenType.minus) {
      _pos++;
      final operand = _parseUnary();
      return operand == null ? null : -operand;
    }

    return _parseRadical();
  }

  // radical := '√' radical | postfix
  double? _parseRadical() {
    if (_isAtEnd) return null;

    if (_current.type == _TokenType.sqrt) {
      _pos++;
      final operand = _parseRadical();
      if (operand == null || operand < 0) return null;
      return math.sqrt(operand);
    }

    return _parsePostfix();
  }

  // postfix := primary ( '²' | '³' | '%' )*
  double? _parsePostfix() {
    final first = _parsePrimary();
    if (first == null) return null;
    var value = first;

    while (!_isAtEnd) {
      switch (_current.type) {
        case _TokenType.square:
          _pos++;
          value = value * value;
        case _TokenType.cube:
          _pos++;
          value = value * value * value;
        case _TokenType.percent:
          _pos++;
          value = value / 100;
        default:
          return value;
      }
    }

    return value;
  }

  // primary := NUMBER | '(' expression ')'
  double? _parsePrimary() {
    if (_isAtEnd) return null;

    if (_current.type == _TokenType.number) {
      final value = _current.numberValue!;
      _pos++;
      return value;
    }

    if (_current.type == _TokenType.leftParen) {
      _pos++;
      final inner = _parseExpression();
      if (inner == null) return null;
      if (_isAtEnd || _current.type != _TokenType.rightParen) return null;
      _pos++;
      return inner;
    }

    return null;
  }
}
