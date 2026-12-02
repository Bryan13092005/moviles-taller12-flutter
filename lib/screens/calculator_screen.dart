import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/calculator_engine.dart';
import '../widgets/calculator_display.dart';
import '../widgets/calculator_keypad.dart';
import '../widgets/history_bottom_sheet.dart';

/// Componente CON ESTADO (StatefulWidget) que representa la pantalla
/// principal de la calculadora.
///
/// Es Stateful porque mantiene datos que cambian dinámicamente con cada
/// interacción del usuario (expresión en curso, expresión previa evaluada y
/// banderas de estado) y usa [setState] para actualizar la interfaz.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const int _maxExpressionLength = 40;
  static const int _maxHistoryEntries = 50;
  static const _binaryOperators = {'+', '-', '×', '÷'};

  String _input = '0';
  String _previousExpression = '';
  bool _justEvaluated = false;
  bool _hasError = false;

  // Estado visual auxiliar para historial y animación dinámica de `=`.
  final List<CalculationHistoryEntry> _history = <CalculationHistoryEntry>[];
  int _resultEpoch = 0;

  String get _lastChar => _input.isEmpty ? '' : _input[_input.length - 1];

  String? get _activeTrailingOperator =>
      !_hasError && !_justEvaluated && _binaryOperators.contains(_lastChar)
          ? _lastChar
          : null;

  void _onButtonPressed(String value) {
    setState(() {
      if (_hasError) {
        _clearAll();
        if (value == 'C' || value == '⌫' || value == '=') {
          return;
        }
      }

      switch (value) {
        case 'C':
          _clearAll();
        case '⌫':
          _deleteLastCharacter();
        case '(':
          _appendOpenParen();
        case ')':
          _appendCloseParen();
        case '√':
          _appendSqrt();
        case 'x²':
          _appendPostfix('²');
        case 'x³':
          _appendPostfix('³');
        case '%':
          _appendPostfix('%');
        case '.':
          _appendDecimal();
        case '+':
        case '-':
        case '×':
        case '÷':
          _appendBinaryOperator(value);
        case '=':
          _evaluateExpression();
        default:
          _appendDigit(value);
      }
    });
  }

  void _clearAll() {
    _input = '0';
    _previousExpression = '';
    _justEvaluated = false;
    _hasError = false;
  }

  void _deleteLastCharacter() {
    if (_justEvaluated) {
      _clearAll();
      return;
    }

    if (_input.length <= 1) {
      _input = '0';
    } else {
      _input = _input.substring(0, _input.length - 1);
    }
  }

  void _appendDigit(String digit) {
    if (_justEvaluated) {
      _input = digit;
      _previousExpression = '';
      _justEvaluated = false;
      return;
    }

    if (_input == '0') {
      _input = digit;
    } else if (_input.length < _maxExpressionLength) {
      _input += digit;
    }
  }

  void _appendDecimal() {
    if (_justEvaluated) {
      _input = '0.';
      _previousExpression = '';
      _justEvaluated = false;
      return;
    }

    if (_input.length >= _maxExpressionLength) return;

    final currentNumber = _trailingNumberSegment();
    if (currentNumber.contains('.')) return;

    if (currentNumber.isEmpty) {
      _input += '0.';
    } else {
      _input += '.';
    }
  }

  void _appendOpenParen() {
    if (_justEvaluated || _input == '0') {
      _input = '(';
      _previousExpression = '';
      _justEvaluated = false;
      return;
    }

    if (_input.length < _maxExpressionLength) {
      _input += '(';
    }
  }

  void _appendCloseParen() {
    if (_justEvaluated) return;

    if (_unclosedParenthesesCount() > 0 &&
        _canAppendPostfix(_lastChar) &&
        _input.length < _maxExpressionLength) {
      _input += ')';
    }
  }

  void _appendSqrt() {
    if (_justEvaluated || _input == '0') {
      _input = '√';
      _previousExpression = '';
      _justEvaluated = false;
      return;
    }

    if (_input.length < _maxExpressionLength) {
      _input += '√';
    }
  }

  void _appendPostfix(String symbol) {
    if (_input.length >= _maxExpressionLength) return;

    if (_justEvaluated) {
      _justEvaluated = false;
      _previousExpression = '';
      if (_input.startsWith('-') && (symbol == '²' || symbol == '³')) {
        _input = '($_input)$symbol';
      } else {
        _input += symbol;
      }
      return;
    }

    if (_canAppendPostfix(_lastChar)) {
      _input += symbol;
    }
  }

  void _appendBinaryOperator(String operator) {
    if (_input.length >= _maxExpressionLength) return;

    if (_justEvaluated) {
      _justEvaluated = false;
      _previousExpression = '';
      _input += operator;
      return;
    }

    if (_input == '0' && operator == '-') {
      _input = '-';
      return;
    }

    if (_lastChar == '(' || _lastChar == '√') {
      if (operator == '-') {
        _input += '-';
      }
      return;
    }

    if (_binaryOperators.contains(_lastChar)) {
      if (operator == '-' && (_lastChar == '×' || _lastChar == '÷')) {
        _input += '-';
      } else if (_input.length > 1) {
        final prevChar = _input[_input.length - 2];
        if (!_binaryOperators.contains(prevChar) && prevChar != '(') {
          _input = '${_input.substring(0, _input.length - 1)}$operator';
        }
      }
      return;
    }

    if (_lastChar == '.') return;

    _input += operator;
  }

  void _evaluateExpression() {
    var expressionToEval = _input;

    final unclosed = _unclosedParenthesesCount();
    if (unclosed > 0 && _canAppendPostfix(_lastChar)) {
      expressionToEval += ')' * unclosed;
    }

    final result = CalculatorEngine.evaluate(expressionToEval);
    if (result == null) {
      _previousExpression = expressionToEval;
      _input = 'Error';
      _hasError = true;
      _justEvaluated = true;
      _resultEpoch++;
      return;
    }

    _previousExpression = '$expressionToEval =';
    _input = CalculatorEngine.formatNumber(result);
    _justEvaluated = true;
    _resultEpoch++;

    _history.insert(
      0,
      CalculationHistoryEntry(
        expression: _previousExpression,
        result: _input,
      ),
    );
    if (_history.length > _maxHistoryEntries) {
      _history.removeLast();
    }
  }

  int _unclosedParenthesesCount() {
    var count = 0;
    for (var i = 0; i < _input.length; i++) {
      if (_input[i] == '(') count++;
      if (_input[i] == ')') count--;
    }
    return count;
  }

  bool _canAppendPostfix(String char) {
    if (char.isEmpty) return false;
    final code = char.codeUnitAt(0);
    final isDigit = code >= 48 && code <= 57;
    return isDigit ||
        char == ')' ||
        char == '²' ||
        char == '³' ||
        char == '%';
  }

  String _trailingNumberSegment() {
    var i = _input.length - 1;
    while (i >= 0) {
      final code = _input.codeUnitAt(i);
      final isDigit = code >= 48 && code <= 57;
      if (!isDigit && _input[i] != '.') break;
      i--;
    }
    return _input.substring(i + 1);
  }

  void _reuseHistoryResult(String value) {
    setState(() {
      _hasError = false;
      if (_justEvaluated || _input == '0') {
        _input = value;
        _previousExpression = '';
        _justEvaluated = false;
      } else if (_input.length + value.length <= _maxExpressionLength) {
        _input += value;
      }
      _resultEpoch++;
    });
  }

  void _clearHistory() {
    setState(() {
      _history.clear();
    });
  }

  void _openHistorySheet() {
    HistoryBottomSheet.show(
      context,
      entries: List<CalculationHistoryEntry>.unmodifiable(_history),
      onSelectResult: _reuseHistoryResult,
      onClearHistory: _clearHistory,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.offWhite,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.offWhite,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape =
                  constraints.maxWidth > constraints.maxHeight &&
                  constraints.maxHeight < 560;
              final isCompact =
                  constraints.maxHeight < 620 || constraints.maxWidth < 360;
              final outerPadding = isCompact ? 10.0 : 16.0;
              final sectionGap = isCompact ? 10.0 : 14.0;

              final display = CalculatorDisplay(
                expression: _previousExpression,
                displayValue: _input,
                hasError: _hasError,
                activeOperator: _activeTrailingOperator,
                resultEpoch: _resultEpoch,
                historyCount: _history.length,
                onOpenHistory: _openHistorySheet,
                compact: isCompact || isLandscape,
              );

              final keypad = CalculatorKeypad(
                onButtonPressed: _onButtonPressed,
                activeOperator: _activeTrailingOperator,
                compact: isCompact || isLandscape,
              );

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isLandscape ? 920 : 480,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(outerPadding),
                    child: isLandscape
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 4, child: display),
                              SizedBox(width: sectionGap),
                              Expanded(flex: 6, child: keypad),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!isCompact) ...[
                                const _InstrumentChassisBar(),
                                const SizedBox(height: 10),
                              ],
                              Expanded(
                                flex: isCompact ? 27 : 28,
                                child: display,
                              ),
                              SizedBox(height: sectionGap),
                              Expanded(
                                flex: isCompact ? 73 : 72,
                                child: keypad,
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Micro-encabezado industrial integrado en la carcasa del instrumento.
class _InstrumentChassisBar extends StatelessWidget {
  const _InstrumentChassisBar();

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.35,
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.forestGreen,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'PRECISION INSTRUMENT',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.chassisHeader,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondaryKeySurface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppColors.borderSubtle,
                width: AppTokens.borderSubtle,
              ),
            ),
            child: const Text(
              'SCI // EXP',
              maxLines: 1,
              style: AppTextStyles.chassisHeader,
            ),
          ),
        ],
      ),
    );
  }
}
