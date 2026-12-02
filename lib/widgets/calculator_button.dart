import 'package:material_ui/material_ui.dart';

import 'tactile_calc_button.dart';

export 'tactile_calc_button.dart';

/// Envoltorio de compatibilidad que delega en [TactileCalcButton].
class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CalcKeyVariant.numeric,
    this.isActive = false,
    this.semanticLabel,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final CalcKeyVariant variant;
  final bool isActive;
  final String? semanticLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return TactileCalcButton(
      label: label,
      onPressed: onPressed,
      variant: variant,
      isActive: isActive,
      semanticLabel: semanticLabel,
      compact: compact,
    );
  }
}
