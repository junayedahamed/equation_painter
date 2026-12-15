import 'package:equation_painter/equation_painter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('EquationVisualizerPage renders and accepts an equation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Equation Visualizer'), findsOneWidget);
    expect(find.byType(EquationPainter), findsOneWidget);
    expect(find.text('Show'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'x^2 - y');
    await tester.tap(find.text('Show'));
    await tester.pump();

    expect(find.byType(EquationPainter), findsOneWidget);
  });
}
