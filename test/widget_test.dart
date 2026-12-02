import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  String getDisplayValue(WidgetTester tester) {
    final textWidget = tester.widget<Text>(
      find.byKey(const Key('calculator_display_value')),
    );
    return textWidget.data ?? '';
  }

  Future<void> tapButtons(WidgetTester tester, List<String> labels) async {
    for (final label in labels) {
      await tester.tap(find.text(label).last);
      await tester.pump();
    }
  }

  testWidgets('Inicia mostrando 0 y realiza operaciones básicas con precedencia',
      (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    expect(getDisplayValue(tester), '0');

    await tapButtons(tester, ['1', '2', '+', '8', '=']);
    expect(getDisplayValue(tester), '20');

    // Precedencia: 5 + 3 × 2 = 11
    await tapButtons(tester, ['C', '5', '+', '3', '×', '2', '=']);
    expect(getDisplayValue(tester), '11');

    // Decimales sin error de punto flotante: 0.1 + 0.2 = 0.3
    await tapButtons(tester, ['C', '0', '.', '1', '+', '0', '.', '2', '=']);
    expect(getDisplayValue(tester), '0.3');
  });

  testWidgets('Soporta paréntesis y multiplicación implícita', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    // (5 + 3) × 2 = 16
    await tapButtons(tester, ['(', '5', '+', '3', ')', '×', '2', '=']);
    expect(getDisplayValue(tester), '16');

    // Multiplicación implícita: 2(3 + 4) = 14
    await tapButtons(tester, ['C', '2', '(', '3', '+', '4', ')', '=']);
    expect(getDisplayValue(tester), '14');
  });

  testWidgets('Soporta raíz cuadrada, elevar al cuadrado y elevar al cubo',
      (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    // √9 = 3
    await tapButtons(tester, ['√', '9', '=']);
    expect(getDisplayValue(tester), '3');

    // 5² = 25
    await tapButtons(tester, ['C', '5', 'x²', '=']);
    expect(getDisplayValue(tester), '25');

    // 2³ = 8
    await tapButtons(tester, ['C', '2', 'x³', '=']);
    expect(getDisplayValue(tester), '8');

    // Combinado: √(3² + 4²) = 5
    await tapButtons(
      tester,
      ['C', '√', '(', '3', 'x²', '+', '4', 'x²', ')', '='],
    );
    expect(getDisplayValue(tester), '5');

    // Potencia de expresión con paréntesis: (1 + 2)³ = 27
    await tapButtons(tester, ['C', '(', '1', '+', '2', ')', 'x³', '=']);
    expect(getDisplayValue(tester), '27');
  });

  testWidgets('Maneja borrado, porcentaje, división por cero y raíz negativa',
      (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapButtons(tester, ['5', '0', '⌫']);
    expect(getDisplayValue(tester), '5');

    await tapButtons(tester, ['0', '%', '=']);
    expect(getDisplayValue(tester), '0.5');

    // División por cero
    await tapButtons(tester, ['C', '8', '÷', '0', '=']);
    expect(getDisplayValue(tester), 'Error');

    // Raíz cuadrada de número negativo
    await tapButtons(tester, ['√', '(', '-', '4', ')', '=']);
    expect(getDisplayValue(tester), 'Error');

    // Recuperación tras error
    await tapButtons(tester, ['9']);
    expect(getDisplayValue(tester), '9');
  });

  testWidgets('Historial desplegable registra, reutiliza y limpia operaciones',
      (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapButtons(tester, ['√', '(', '3', 'x²', '+', '4', 'x²', ')', '=']);
    await tester.pumpAndSettle();
    expect(getDisplayValue(tester), '5');
    expect(find.text('HIST 01'), findsOneWidget);

    await tapButtons(tester, ['C']);
    expect(getDisplayValue(tester), '0');

    await tester.tap(find.byKey(const Key('history_button')));
    await tester.pumpAndSettle();

    expect(find.text('HISTORIAL // REG'), findsOneWidget);
    expect(find.text('√(3²+4²) ='), findsOneWidget);

    await tester.tap(find.text('√(3²+4²) ='));
    await tester.pumpAndSettle();
    expect(getDisplayValue(tester), '5');

    // Reabrir y limpiar historial
    await tester.tap(find.byKey(const Key('history_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_clear_button')));
    await tester.pumpAndSettle();
    expect(find.text('HIST'), findsOneWidget);
  });

  testWidgets(
      'Estrés UI (6 filas científicas + historial) en pantallas compactas, paisaje y escala 2x',
      (tester) async {
    final viewports = <Size>[
      const Size(320, 480),
      const Size(667, 375),
      const Size(390, 844),
    ];

    for (final size in viewports) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const CalculatorApp());
      await tester.pumpAndSettle();

      await tapButtons(tester, List<String>.filled(15, '9'));
      await tapButtons(tester, ['×', '9', '=']);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('history_button')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Cerrar historial'));
      await tester.pumpAndSettle();
    }
  });
}
