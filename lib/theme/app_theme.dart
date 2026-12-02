import 'package:material_ui/material_ui.dart';

/// Paleta cromática exclusiva del instrumento de precisión contemporáneo.
///
/// Todos los tonos secundarios derivan estrictamente de los tres colores base:
/// Off White (`#F8F6EF`), Forest Green (`#0F4D3C`) y Sun Yellow (`#FFD23F`).
abstract final class AppColors {
  // ── Colores base obligatorios ──────────────────────────────────────────────
  /// Lienzo principal de la carcasa, teclas numéricas y texto sobre visor oscuro.
  static const Color offWhite = Color(0xFFF8F6EF);

  /// Color dominante de precisión: visor digital, operadores, texto numérico
  /// principal sobre superficies claras y bordes geométricos.
  static const Color forestGreen = Color(0xFF0F4D3C);

  /// Acento energético de acción: tecla `=`, micro-LEDs e indicadores activos.
  /// Siempre acompañado de [forestGreen] encima para contraste WCAG AAA.
  static const Color sunYellow = Color(0xFFFFD23F);

  // ── Variantes tonales derivadas de Off White (#F8F6EF) ─────────────────────
  /// Teclas secundarias (`C`, `⌫`, `%`) y filas alternas del historial.
  static const Color secondaryKeySurface = Color(0xFFEFECE2);

  /// Fila superior de funciones científicas (`(`, `)`, `√`, `x²`, `x³`).
  static const Color scientificKeySurface = Color(0xFFEAE6DA);

  /// Hueco / bandeja rebajada del teclado matricial.
  static const Color chassisWell = Color(0xFFE7E3D6);

  /// Bisel superior especular muy sutil en teclas claras.
  static const Color keyBevelHighlight = Color(0xFFFCFBF7);

  /// Faldón inferior táctil para teclas numéricas Off White.
  static const Color numericKeyShadow = Color(0xFFDAD5C5);

  /// Faldón inferior táctil para teclas secundarias `#EFECE2`.
  static const Color secondaryKeyShadow = Color(0xFFD0CBB8);

  /// Faldón inferior táctil para teclas científicas `#EAE6DA`.
  static const Color scientificKeyShadow = Color(0xFFCAC4B0);

  // ── Variantes tonales derivadas de Forest Green (#0F4D3C) ──────────────────
  /// Profundidad interna del visor y faldón táctil de operadores.
  static const Color forestGreenDeep = Color(0xFF09362A);

  /// Línea divisoria interna y microdetalles sutiles sobre el visor.
  static const Color forestGreenMuted = Color(0xFF1A604D);

  /// Texto secundario sobre superficies claras (Forest Green al 68%).
  static const Color forestGreenSecondary = Color(0xAD0F4D3C);

  /// Borde sutil geométrico para teclas secundarias y divisores (Forest Green al 22%).
  static const Color borderSubtle = Color(0x380F4D3C);

  /// Borde de precisión técnico en teclas numéricas y controles (Forest Green al 45%).
  static const Color borderCrisp = Color(0x730F4D3C);

  // ── Variantes tonales derivadas de Off White sobre visor Forest Green ──────
  /// Expresión secundaria y telemetría legible sobre el visor oscuro.
  static const Color displaySecondaryText = Color(0xC2F8F6EF);

  /// Microetiquetas discretas en el visor (contraste > 4.5:1 sobre `#0F4D3C`).
  static const Color displayMicroLabel = Color(0xA6F8F6EF);

  // ── Variantes tonales derivadas de Sun Yellow (#FFD23F) ────────────────────
  /// Faldón inferior táctil de la tecla `=`.
  static const Color sunYellowDeep = Color(0xFFD9AA1B);

  /// Bisel superior luminoso de la tecla `=`.
  static const Color sunYellowHighlight = Color(0xFFFFDF75);
}

/// Tokens geométricos, tipográficos y de espaciado del instrumento.
abstract final class AppTokens {
  static const double borderPrecision = 1.5;
  static const double borderSubtle = 1.0;

  static const double displayRadius = 18.0;
  static const double keyRadius = 14.0;
  static const double pillRadius = 8.0;
  static const double sheetRadius = 22.0;

  static const double keyDepthRest = 3.5;
  static const double keyDepthPressed = 0.5;

  /// Pila tipográfica monoespaciada limpia para cifras y telemetría técnica.
  static const String monoFontFamily = 'JetBrains Mono';
  static const List<String> monoFontFallback = <String>[
    'Roboto Mono',
    'SF Mono',
    'Consolas',
    'Menlo',
    'monospace',
  ];

  /// Pila tipográfica geométrica limpia para controles e interfaz.
  static const String geometricFontFamily = 'Space Grotesk';
  static const List<String> geometricFontFallback = <String>[
    'Roboto',
    'SF Pro Display',
    'Segoe UI',
    'sans-serif',
  ];

  /// Feature obligatorio para evitar saltos horizontales de dígitos.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];
}

/// Estilos tipográficos reutilizables del tema del instrumento.
abstract final class AppTextStyles {
  static const TextStyle displayValue = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 54,
    height: 1.06,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.4,
    color: AppColors.offWhite,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle displayError = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 46,
    height: 1.06,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: AppColors.sunYellow,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle displayExpression = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 19,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: AppColors.displaySecondaryText,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle telemetryLabel = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 11,
    height: 1.1,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.3,
    color: AppColors.displayMicroLabel,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle keyDigit = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 27,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    color: AppColors.forestGreen,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle keyOperator = TextStyle(
    fontFamily: AppTokens.geometricFontFamily,
    fontFamilyFallback: AppTokens.geometricFontFallback,
    fontSize: 30,
    height: 1.0,
    fontWeight: FontWeight.w600,
    color: AppColors.offWhite,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle keyAction = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 22,
    height: 1.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: AppColors.forestGreen,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle keyScientific = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 18,
    height: 1.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
    color: AppColors.forestGreen,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle keyEquals = TextStyle(
    fontFamily: AppTokens.geometricFontFamily,
    fontFamilyFallback: AppTokens.geometricFontFallback,
    fontSize: 32,
    height: 1.0,
    fontWeight: FontWeight.w700,
    color: AppColors.forestGreen,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle chassisHeader = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 11,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: AppColors.forestGreenSecondary,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle historyExpression = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 13,
    height: 1.25,
    fontWeight: FontWeight.w500,
    color: AppColors.forestGreenSecondary,
    fontFeatures: AppTokens.tabularFigures,
  );

  static const TextStyle historyResult = TextStyle(
    fontFamily: AppTokens.monoFontFamily,
    fontFamilyFallback: AppTokens.monoFontFallback,
    fontSize: 22,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: AppColors.forestGreen,
    fontFeatures: AppTokens.tabularFigures,
  );
}

/// Tema centralizado de la aplicación Calculadora.
///
/// Configura [ThemeData] y [ColorScheme] exclusivamente con la paleta
/// Retro-Futurismo Táctil (Off White, Forest Green, Sun Yellow y derivados).
abstract final class AppTheme {
  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.forestGreen,
    onPrimary: AppColors.offWhite,
    primaryContainer: AppColors.forestGreen,
    onPrimaryContainer: AppColors.offWhite,
    secondary: AppColors.sunYellow,
    onSecondary: AppColors.forestGreen,
    secondaryContainer: AppColors.secondaryKeySurface,
    onSecondaryContainer: AppColors.forestGreen,
    tertiary: AppColors.sunYellow,
    onTertiary: AppColors.forestGreen,
    tertiaryContainer: AppColors.sunYellow,
    onTertiaryContainer: AppColors.forestGreen,
    error: AppColors.sunYellow,
    onError: AppColors.forestGreen,
    errorContainer: AppColors.forestGreenDeep,
    onErrorContainer: AppColors.sunYellow,
    surface: AppColors.offWhite,
    onSurface: AppColors.forestGreen,
    onSurfaceVariant: AppColors.forestGreenSecondary,
    surfaceContainerLowest: AppColors.forestGreen,
    surfaceContainerLow: AppColors.offWhite,
    surfaceContainer: AppColors.secondaryKeySurface,
    surfaceContainerHigh: AppColors.offWhite,
    surfaceContainerHighest: AppColors.chassisWell,
    outline: AppColors.forestGreen,
    outlineVariant: AppColors.borderSubtle,
    shadow: AppColors.forestGreenDeep,
    scrim: AppColors.forestGreenDeep,
    inverseSurface: AppColors.forestGreen,
    onInverseSurface: AppColors.offWhite,
    inversePrimary: AppColors.sunYellow,
  );

  static ThemeData get lightTheme {
    const baseTextTheme = TextTheme(
      displayLarge: AppTextStyles.displayValue,
      headlineMedium: AppTextStyles.historyResult,
      titleMedium: AppTextStyles.keyAction,
      bodyMedium: AppTextStyles.historyExpression,
      labelSmall: AppTextStyles.telemetryLabel,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.offWhite,
      fontFamily: AppTokens.geometricFontFamily,
      fontFamilyFallback: AppTokens.geometricFontFallback,
      textTheme: baseTextTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.offWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.sheetRadius),
          ),
          side: BorderSide(
            color: AppColors.forestGreen,
            width: AppTokens.borderPrecision,
          ),
        ),
      ),
      splashFactory: NoSplash.splashFactory,
    );
  }
}
