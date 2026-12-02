import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'tactile_calc_button.dart';

class _KeySpec {
  const _KeySpec({
    required this.label,
    required this.semanticLabel,
    this.variant = CalcKeyVariant.numeric,
    this.flex = 1,
  });

  final String label;
  final String semanticLabel;
  final CalcKeyVariant variant;
  final int flex;
}

class _RowSpec {
  const _RowSpec({
    required this.keys,
    this.rowFlex = 5,
  });

  final List<_KeySpec> keys;
  final int rowFlex;
}

/// Teclado matricial ergonómico con fila científica superior (`(`, `)`, `√`,
/// `x²`, `x³`) y bloque principal de 5×4 con diferenciación jerárquica por
/// color y pulsación mecánica táctil ([TactileCalcButton]).
class CalculatorKeypad extends StatelessWidget {
  const CalculatorKeypad({
    super.key,
    required this.onButtonPressed,
    this.activeOperator,
    this.compact = false,
  });

  final ValueChanged<String> onButtonPressed;
  final String? activeOperator;
  final bool compact;

  static const List<_RowSpec> _rows = [
    _RowSpec(
      rowFlex: 4,
      keys: [
        _KeySpec(
          label: '(',
          semanticLabel: 'Abrir paréntesis',
          variant: CalcKeyVariant.scientific,
        ),
        _KeySpec(
          label: ')',
          semanticLabel: 'Cerrar paréntesis',
          variant: CalcKeyVariant.scientific,
        ),
        _KeySpec(
          label: '√',
          semanticLabel: 'Raíz cuadrada',
          variant: CalcKeyVariant.scientific,
        ),
        _KeySpec(
          label: 'x²',
          semanticLabel: 'Elevar al cuadrado',
          variant: CalcKeyVariant.scientific,
        ),
        _KeySpec(
          label: 'x³',
          semanticLabel: 'Elevar al cubo',
          variant: CalcKeyVariant.scientific,
        ),
      ],
    ),
    _RowSpec(
      keys: [
        _KeySpec(
          label: 'C',
          semanticLabel: 'Limpiar todo',
          variant: CalcKeyVariant.secondary,
        ),
        _KeySpec(
          label: '⌫',
          semanticLabel: 'Borrar último carácter',
          variant: CalcKeyVariant.secondary,
        ),
        _KeySpec(
          label: '%',
          semanticLabel: 'Porcentaje',
          variant: CalcKeyVariant.secondary,
        ),
        _KeySpec(
          label: '÷',
          semanticLabel: 'Dividir',
          variant: CalcKeyVariant.operator,
        ),
      ],
    ),
    _RowSpec(
      keys: [
        _KeySpec(label: '7', semanticLabel: '7'),
        _KeySpec(label: '8', semanticLabel: '8'),
        _KeySpec(label: '9', semanticLabel: '9'),
        _KeySpec(
          label: '×',
          semanticLabel: 'Multiplicar',
          variant: CalcKeyVariant.operator,
        ),
      ],
    ),
    _RowSpec(
      keys: [
        _KeySpec(label: '4', semanticLabel: '4'),
        _KeySpec(label: '5', semanticLabel: '5'),
        _KeySpec(label: '6', semanticLabel: '6'),
        _KeySpec(
          label: '-',
          semanticLabel: 'Restar',
          variant: CalcKeyVariant.operator,
        ),
      ],
    ),
    _RowSpec(
      keys: [
        _KeySpec(label: '1', semanticLabel: '1'),
        _KeySpec(label: '2', semanticLabel: '2'),
        _KeySpec(label: '3', semanticLabel: '3'),
        _KeySpec(
          label: '+',
          semanticLabel: 'Sumar',
          variant: CalcKeyVariant.operator,
        ),
      ],
    ),
    _RowSpec(
      keys: [
        _KeySpec(label: '0', semanticLabel: '0', flex: 2),
        _KeySpec(label: '.', semanticLabel: 'Punto decimal'),
        _KeySpec(
          label: '=',
          semanticLabel: 'Igual',
          variant: CalcKeyVariant.equals,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final trayPadding = compact ? 5.0 : 8.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.chassisWell,
        borderRadius: BorderRadius.circular(AppTokens.displayRadius),
        border: Border.all(
          color: AppColors.borderSubtle,
          width: AppTokens.borderSubtle,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(trayPadding),
        child: Column(
          children: _rows.map((row) {
            return Expanded(
              flex: row.rowFlex,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: row.keys.map((spec) {
                  final isOperatorActive =
                      spec.variant == CalcKeyVariant.operator &&
                      activeOperator == spec.label;

                  return Expanded(
                    flex: spec.flex,
                    child: TactileCalcButton(
                      label: spec.label,
                      semanticLabel: spec.semanticLabel,
                      variant: spec.variant,
                      isActive: isOperatorActive,
                      compact: compact,
                      onPressed: () => onButtonPressed(spec.label),
                    ),
                  );
                }).toList(growable: false),
              ),
            );
          }).toList(growable: false),
        ),
      ),
    );
  }
}
