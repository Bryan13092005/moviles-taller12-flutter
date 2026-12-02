import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Jerarquía visual y táctil de las teclas del instrumento.
enum CalcKeyVariant {
  /// Teclas científicas (`(`, `)`, `√`, `x²`, `x³`) en tono técnico derivado.
  scientific,

  /// Teclas numéricas (`0–9`, `.`) en Off White (`#F8F6EF`).
  numeric,

  /// Teclas de función (`C`, `⌫`, `%`) en superficie derivada (`#EFECE2`).
  secondary,

  /// Operadores matemáticos (`÷`, `×`, `-`, `+`) en Forest Green (`#0F4D3C`).
  operator,

  /// Tecla protagonista de resultado (`=`) en Sun Yellow (`#FFD23F`).
  equals,
}

/// Tecla mecánica reutilizable con física de pulsación real y respuesta háptica.
///
/// Anima la escala hasta `0.94` con [Curves.easeOutCubic] y comprime el bisel
/// inferior del keycap al presionar, regresando con un rebote táctil sutil al
/// soltar. Dispara [HapticFeedback.lightImpact] en teclas estándar y
/// [HapticFeedback.mediumImpact] en la tecla `=`.
class TactileCalcButton extends StatefulWidget {
  const TactileCalcButton({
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

  /// Muestra un micro-LED en Sun Yellow cuando un operador está activo.
  final bool isActive;
  final String? semanticLabel;
  final bool compact;

  @override
  State<TactileCalcButton> createState() => _TactileCalcButtonState();
}

class _TactileCalcButtonState extends State<TactileCalcButton>
    with SingleTickerProviderStateMixin {
  static const Duration _pressDuration = Duration(milliseconds: 65);
  static const Duration _releaseDuration = Duration(milliseconds: 210);
  static const double _pressedScale = 0.94;

  late final AnimationController _controller;
  late final Animation<double> _pressCurve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _pressDuration,
      reverseDuration: _releaseDuration,
    );
    _pressCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _triggerHaptic() {
    if (widget.variant == CalcKeyVariant.equals) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _handleTapDown(TapDownDetails _) {
    _triggerHaptic();
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  void _handleTap() {
    widget.onPressed();
  }

  _KeyPalette _resolvePalette() {
    return switch (widget.variant) {
      CalcKeyVariant.scientific => const _KeyPalette(
          face: AppColors.scientificKeySurface,
          skirt: AppColors.scientificKeyShadow,
          border: AppColors.borderCrisp,
          borderWidth: AppTokens.borderSubtle,
          topBevel: AppColors.offWhite,
          textStyle: AppTextStyles.keyScientific,
        ),
      CalcKeyVariant.numeric => const _KeyPalette(
          face: AppColors.offWhite,
          skirt: AppColors.numericKeyShadow,
          border: AppColors.borderCrisp,
          borderWidth: 1.25,
          topBevel: AppColors.keyBevelHighlight,
          textStyle: AppTextStyles.keyDigit,
        ),
      CalcKeyVariant.secondary => const _KeyPalette(
          face: AppColors.secondaryKeySurface,
          skirt: AppColors.secondaryKeyShadow,
          border: AppColors.borderSubtle,
          borderWidth: AppTokens.borderSubtle,
          topBevel: AppColors.offWhite,
          textStyle: AppTextStyles.keyAction,
        ),
      CalcKeyVariant.operator => const _KeyPalette(
          face: AppColors.forestGreen,
          skirt: AppColors.forestGreenDeep,
          border: AppColors.forestGreenDeep,
          borderWidth: 1.25,
          topBevel: AppColors.forestGreenMuted,
          textStyle: AppTextStyles.keyOperator,
        ),
      CalcKeyVariant.equals => const _KeyPalette(
          face: AppColors.sunYellow,
          skirt: AppColors.sunYellowDeep,
          border: AppColors.forestGreen,
          borderWidth: AppTokens.borderPrecision,
          topBevel: AppColors.sunYellowHighlight,
          textStyle: AppTextStyles.keyEquals,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = _resolvePalette();
    final radius = widget.compact ? 11.0 : AppTokens.keyRadius;
    final maxDepth = widget.compact ? 2.5 : AppTokens.keyDepthRest;
    final keyPadding = widget.compact ? 3.5 : 5.0;

    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
      child: Padding(
        padding: EdgeInsets.all(keyPadding),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          onTap: _handleTap,
          child: AnimatedBuilder(
            animation: _pressCurve,
            builder: (context, child) {
              final t = _pressCurve.value;
              final scale = lerpDouble(1.0, _pressedScale, t) ?? 1.0;
              final depth = (lerpDouble(maxDepth, AppTokens.keyDepthPressed, t) ??
                      maxDepth)
                  .clamp(AppTokens.keyDepthPressed, maxDepth + 0.5);
              final travelY = (maxDepth - depth).clamp(0.0, maxDepth);

              return Transform.scale(
                scale: scale,
                alignment: Alignment.center,
                child: Transform.translate(
                  offset: Offset(0, travelY),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.skirt,
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: palette.border,
                        width: palette.borderWidth,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(bottom: depth),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radius - 1.2),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: palette.face,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.14, 1.0],
                              colors: [
                                palette.topBevel,
                                palette.face,
                                palette.face,
                              ],
                            ),
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.compact ? 6.0 : 10.0,
                      vertical: widget.compact ? 2.0 : 4.0,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        softWrap: false,
                        style: palette.textStyle,
                      ),
                    ),
                  ),
                ),
                if (widget.variant == CalcKeyVariant.operator)
                  Positioned(
                    top: widget.compact ? 6 : 9,
                    right: widget.compact ? 6 : 9,
                    child: AnimatedOpacity(
                      opacity: widget.isActive ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOutCubic,
                      child: AnimatedScale(
                        scale: widget.isActive ? 1.0 : 0.4,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutBack,
                        child: const _ActiveOperatorLed(),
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

class _ActiveOperatorLed extends StatelessWidget {
  const _ActiveOperatorLed();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: AppColors.sunYellow,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _KeyPalette {
  const _KeyPalette({
    required this.face,
    required this.skirt,
    required this.border,
    required this.borderWidth,
    required this.topBevel,
    required this.textStyle,
  });

  final Color face;
  final Color skirt;
  final Color border;
  final double borderWidth;
  final Color topBevel;
  final TextStyle textStyle;
}
