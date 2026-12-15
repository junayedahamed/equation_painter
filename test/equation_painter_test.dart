import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:equation_painter/equation_painter.dart';

void main() {
  group('EquationPainter Widget Tests', () {
    testWidgets('Renders Cartesian equation without animation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 300,
            child: EquationPainter(
              animate: false,
              equations: [
                EquationConfig(function: (x, y) => y - x),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(EquationPainter), findsOneWidget);
    });

    testWidgets('Renders Polar and Inequality equations', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 300,
            height: 300,
            child: EquationPainter(
              animate: false,
              equations: [
                EquationConfig(
                  type: EquationType.polar,
                  function: (r, theta) => r - 2,
                ),
                EquationConfig(
                  inequality: InequalityType.lessThanOrEqual,
                  function: (x, y) => x * x + y * y - 4,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(EquationPainter), findsOneWidget);
    });
  });
}
