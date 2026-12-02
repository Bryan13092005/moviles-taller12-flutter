import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Visor digital de instrumento de precisión enmarcado en Forest Green.
///
/// Muestra telemetría técnica superior (`CALC // 01`, estado de error/operador,
/// acceso discreto al historial), la expresión secundaria y el resultado
/// principal con tipografía tabular (`FontFeature.tabularFigures()`),
/// auto-escalado ([FittedBox]) y animación dinámica al pulsar `=`.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.displayValue,
    this.hasError = false,
    this.activeOperator,
    this.resultEpoch = 0,
    this.historyCount = 0,
    this.onOpenHistory,
    this.compact = false,
  });

  final String expression;
  final String displayValue;
  final bool hasError;
  final String? activeOperator;

  /// Se incrementa en cada evaluación `=` para disparar la transición dinámica
  /// desde la línea de expresión hacia el resultado protagonista.
  final int resultEpoch;
  final int historyCount;
  final VoidCallback? onOpenHistory;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final horizontalPad = compact ? 14.0 : 18.0;
    final verticalPad = compact ? 10.0 : 14.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.forestGreen,
        borderRadius: BorderRadius.circular(AppTokens.displayRadius),
        border: Border.all(
          color: AppColors.forestGreenDeep,
          width: AppTokens.borderPrecision,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x240F4D3C),
            offset: Offset(0, 6),
            blurRadius: 16,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.displayRadius - 1.5),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.12, 1.0],
              colors: [
                AppColors.forestGreenDeep,
                AppColors.forestGreen,
                AppColors.forestGreen,
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: verticalPad,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DisplayTelemetryBar(
                  hasError: hasError,
                  activeOperator: activeOperator,
                  historyCount: historyCount,
                  onOpenHistory: onOpenHistory,
                  compact: compact,
                ),
                SizedBox(height: compact ? 6 : 10),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.forestGreenMuted,
                ),
                SizedBox(height: compact ? 6 : 10),
                // Línea de expresión secundaria
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.2),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: FittedBox(
                        key: ValueKey<String>(expression),
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          expression.isEmpty ? ' ' : expression,
                          maxLines: 1,
                          softWrap: false,
                          style: AppTextStyles.displayExpression.copyWith(
                            color: hasError
                                ? AppColors.sunYellow.withValues(alpha: 0.85)
                                : AppColors.displaySecondaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: compact ? 2 : 6),
                // Resultado principal con transición dinámica al evaluar `=`
                Expanded(
                  flex: 5,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey<int>(resultEpoch),
                        tween: Tween<double>(
                          begin: resultEpoch == 0 ? 1.0 : 0.0,
                          end: 1.0,
                        ),
                        duration: const Duration(milliseconds: 230),
                        curve: Curves.easeOutCubic,
                        builder: (context, progress, child) {
                          final translateY = -16.0 * (1.0 - progress);
                          final scale = 0.82 + (0.18 * progress);
                          final opacity =
                              (0.35 + (0.65 * progress)).clamp(0.0, 1.0);

                          return Opacity(
                            opacity: opacity,
                            child: Transform.translate(
                              offset: Offset(0, translateY),
                              child: Transform.scale(
                                scale: scale,
                                alignment: Alignment.centerRight,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          displayValue,
                          key: const Key('calculator_display_value'),
                          maxLines: 1,
                          softWrap: false,
                          style: hasError
                              ? AppTextStyles.displayError
                              : AppTextStyles.displayValue,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DisplayTelemetryBar extends StatelessWidget {
  const _DisplayTelemetryBar({
    required this.hasError,
    required this.activeOperator,
    required this.historyCount,
    required this.onOpenHistory,
    required this.compact,
  });

  final bool hasError;
  final String? activeOperator;
  final int historyCount;
  final VoidCallback? onOpenHistory;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bool ledLit = hasError || activeOperator != null || historyCount > 0;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Row(
        children: [
          // Micro-LED de estado técnico
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ledLit ? AppColors.sunYellow : AppColors.forestGreenMuted,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'CALC // 01',
                    maxLines: 1,
                    style: AppTextStyles.telemetryLabel,
                  ),
                  if (hasError) ...[
                    const SizedBox(width: 8),
                    const _StatusPill(
                      label: 'MATH ERR',
                      highlighted: true,
                    ),
                  ] else if (activeOperator != null) ...[
                    const SizedBox(width: 8),
                    _StatusPill(
                      label: 'OP $activeOperator',
                      highlighted: false,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (onOpenHistory != null)
            _HistoryTriggerPill(
              historyCount: historyCount,
              compact: compact,
              onPressed: () {
                HapticFeedback.lightImpact();
                onOpenHistory!();
              },
            ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.highlighted,
  });

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.sunYellow : AppColors.forestGreenDeep,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: highlighted ? AppColors.sunYellow : AppColors.forestGreenMuted,
          width: 1,
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: AppTextStyles.telemetryLabel.copyWith(
          fontSize: 10,
          letterSpacing: 0.9,
          fontWeight: FontWeight.w700,
          color: highlighted ? AppColors.forestGreen : AppColors.sunYellow,
        ),
      ),
    );
  }
}

class _HistoryTriggerPill extends StatelessWidget {
  const _HistoryTriggerPill({
    required this.historyCount,
    required this.compact,
    required this.onPressed,
  });

  final int historyCount;
  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final hasHistory = historyCount > 0;

    return Semantics(
      button: true,
      label: 'Abrir historial de operaciones',
      child: Material(
        color: hasHistory ? AppColors.sunYellow : AppColors.forestGreenDeep,
        borderRadius: BorderRadius.circular(AppTokens.pillRadius),
        child: InkWell(
          key: const Key('history_button'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppTokens.pillRadius),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 7 : 9,
              vertical: compact ? 4 : 5,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.pillRadius),
              border: Border.all(
                color: hasHistory
                    ? AppColors.sunYellow
                    : AppColors.forestGreenMuted,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 13,
                  color: hasHistory
                      ? AppColors.forestGreen
                      : AppColors.displaySecondaryText,
                ),
                const SizedBox(width: 4),
                Text(
                  hasHistory
                      ? 'HIST ${historyCount.toString().padLeft(2, '0')}'
                      : 'HIST',
                  maxLines: 1,
                  style: AppTextStyles.telemetryLabel.copyWith(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: hasHistory
                        ? AppColors.forestGreen
                        : AppColors.displaySecondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
