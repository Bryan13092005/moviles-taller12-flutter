import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CalculatorApp());
}

/// Componente SIN ESTADO (StatelessWidget) raíz de la aplicación.
///
/// Configura el [MaterialApp] con el tema centralizado [AppTheme.lightTheme]
/// y la pantalla principal [CalculatorScreen].
class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const CalculatorScreen(),
    );
  }
}
