import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:equation_painter/equation_painter.dart';

void main() {
  group('EquationParser - Basic Arithmetic & Precedence', () {
    test('Basic addition and subtraction', () {
      final fn = EquationParser.parseOrNull('x + y - 1');
      expect(fn, isNotNull);
      expect(fn!(3, 4), equals(6));
    });

    test('Multiplication, division, and modulo', () {
      final fn = EquationParser.parseOrNull('2 * x / y');
      expect(fn, isNotNull);
      expect(fn!(6, 3), equals(4));

      final modFn = EquationParser.parseOrNull('x % y');
      expect(modFn, isNotNull);
      expect(modFn!(10, 3), equals(1));
    });

    test('Power operator and right-associativity', () {
      final fn = EquationParser.parseOrNull('x^2');
      expect(fn, isNotNull);
      expect(fn!(3, 0), equals(9));

      final rightAssoc = EquationParser.parseOrNull('2^3^2');
      expect(rightAssoc, isNotNull);
      expect(rightAssoc!(0, 0), equals(512)); // 2^(3^2) = 512
    });

    test('Unary minus and plus', () {
      final fn = EquationParser.parseOrNull('-x^2 + +y');
      expect(fn, isNotNull);
      expect(fn!(3, 1), equals(-8)); // -(3^2) + 1 = -8
    });

    test('Division by zero returns NaN', () {
      final fn = EquationParser.parseOrNull('x / 0');
      expect(fn, isNotNull);
      expect(fn!(5, 0).isNaN, isTrue);
    });
  });

  group('EquationParser - Implicit Multiplication & Grouping', () {
    test('Number followed by variable or parenthesis (with or without space)', () {
      expect(EquationParser.parseOrNull('2x')!(5, 0), equals(10));
      expect(EquationParser.parseOrNull('2 x')!(5, 0), equals(10));
      expect(EquationParser.parseOrNull('3(x + 1)')!(2, 0), equals(9));
      expect(EquationParser.parseOrNull('3 (x + 1)')!(2, 0), equals(9));
    });

    test('Variable followed by parenthesis or function', () {
      final fn1 = EquationParser.parseOrNull('x(y + 1)');
      expect(fn1, isNotNull);
      expect(fn1!(3, 4), equals(15));

      final fn2 = EquationParser.parseOrNull('x sin(y)');
      expect(fn2, isNotNull);
      expect(fn2!(2, math.pi / 2), closeTo(2, 1e-9));
    });

    test('Adjacent parentheses', () {
      final fn = EquationParser.parseOrNull('(x + 1)(y - 1)');
      expect(fn, isNotNull);
      expect(fn!(2, 5), equals(12));

      final fnSpaced = EquationParser.parseOrNull('(x + 1) (y - 1)');
      expect(fnSpaced, isNotNull);
      expect(fnSpaced!(2, 5), equals(12));
    });
  });

  group('EquationParser - Constants & Scientific Notation', () {
    test('pi, e, and tau constants', () {
      final piFn = EquationParser.parseOrNull('2pi');
      expect(piFn, isNotNull);
      expect(piFn!(0, 0), closeTo(2 * math.pi, 1e-9));

      final eFn = EquationParser.parseOrNull('e^2');
      expect(eFn, isNotNull);
      expect(eFn!(0, 0), closeTo(math.e * math.e, 1e-9));

      final tauFn = EquationParser.parseOrNull('tau');
      expect(tauFn, isNotNull);
      expect(tauFn!(0, 0), closeTo(2 * math.pi, 1e-9));
    });

    test('Scientific notation', () {
      final fn = EquationParser.parseOrNull('1e3 + 2.5e-2');
      expect(fn, isNotNull);
      expect(fn!(0, 0), closeTo(1000.025, 1e-9));
    });
  });

  group('EquationParser - Trigonometric & Reciprocal Trig Functions', () {
    test('sin, cos, tan', () {
      expect(EquationParser.parseOrNull('sin(x)')!(0, 0), closeTo(0, 1e-9));
      expect(EquationParser.parseOrNull('sin(pi / 2)')!(0, 0), closeTo(1, 1e-9));
      expect(EquationParser.parseOrNull('cos(0)')!(0, 0), closeTo(1, 1e-9));
      expect(EquationParser.parseOrNull('tan(pi / 4)')!(0, 0), closeTo(1, 1e-9));
    });

    test('csc, cosec, sec, cot', () {
      final cscFn = EquationParser.parseOrNull('csc(pi / 6)');
      expect(cscFn, isNotNull);
      expect(cscFn!(0, 0), closeTo(2, 1e-9));

      final cosecFn = EquationParser.parseOrNull('cosec(pi / 6)');
      expect(cosecFn, isNotNull);
      expect(cosecFn!(0, 0), closeTo(2, 1e-9));

      final secFn = EquationParser.parseOrNull('sec(pi / 3)');
      expect(secFn, isNotNull);
      expect(secFn!(0, 0), closeTo(2, 1e-9));

      final cotFn = EquationParser.parseOrNull('cot(pi / 4)');
      expect(cotFn, isNotNull);
      expect(cotFn!(0, 0), closeTo(1, 1e-9));
    });
  });

  group('EquationParser - Inverse Trigonometric Functions', () {
    test('asin, acos, atan and arc* aliases', () {
      expect(
        EquationParser.parseOrNull('asin(1)')!(0, 0),
        closeTo(math.pi / 2, 1e-9),
      );
      expect(
        EquationParser.parseOrNull('arcsin(1)')!(0, 0),
        closeTo(math.pi / 2, 1e-9),
      );
      expect(EquationParser.parseOrNull('acos(1)')!(0, 0), closeTo(0, 1e-9));
      expect(EquationParser.parseOrNull('arccos(1)')!(0, 0), closeTo(0, 1e-9));
      expect(
        EquationParser.parseOrNull('atan(1)')!(0, 0),
        closeTo(math.pi / 4, 1e-9),
      );
      expect(
        EquationParser.parseOrNull('arctan(1)')!(0, 0),
        closeTo(math.pi / 4, 1e-9),
      );
    });

    test('acsc, acosec, asec, acot, atan2', () {
      final acscFn = EquationParser.parseOrNull('acsc(2)');
      expect(acscFn, isNotNull);
      expect(acscFn!(0, 0), closeTo(math.pi / 6, 1e-9));

      final acosecFn = EquationParser.parseOrNull('acosec(2)');
      expect(acosecFn, isNotNull);
      expect(acosecFn!(0, 0), closeTo(math.pi / 6, 1e-9));

      final asecFn = EquationParser.parseOrNull('asec(2)');
      expect(asecFn, isNotNull);
      expect(asecFn!(0, 0), closeTo(math.pi / 3, 1e-9));

      final acotFn = EquationParser.parseOrNull('acot(1)');
      expect(acotFn, isNotNull);
      expect(acotFn!(0, 0), closeTo(math.pi / 4, 1e-9));

      final atan2Fn = EquationParser.parseOrNull('atan2(1, 1)');
      expect(atan2Fn, isNotNull);
      expect(atan2Fn!(0, 0), closeTo(math.pi / 4, 1e-9));
    });
  });

  group('EquationParser - Hyperbolic Functions', () {
    test('sinh, cosh, tanh, csch, cosech, sech, coth', () {
      expect(EquationParser.parseOrNull('sinh(0)')!(0, 0), closeTo(0, 1e-9));
      expect(EquationParser.parseOrNull('cosh(0)')!(0, 0), closeTo(1, 1e-9));
      expect(EquationParser.parseOrNull('tanh(0)')!(0, 0), closeTo(0, 1e-9));
      expect(
        EquationParser.parseOrNull('csch(1)')!(0, 0),
        closeTo(1 / ((math.exp(1) - math.exp(-1)) / 2), 1e-9),
      );
      expect(
        EquationParser.parseOrNull('cosech(1)')!(0, 0),
        closeTo(1 / ((math.exp(1) - math.exp(-1)) / 2), 1e-9),
      );
      expect(EquationParser.parseOrNull('sech(0)')!(0, 0), closeTo(1, 1e-9));
      expect(
        EquationParser.parseOrNull('coth(1)')!(0, 0),
        closeTo(
          (math.exp(1) + math.exp(-1)) / (math.exp(1) - math.exp(-1)),
          1e-9,
        ),
      );
    });

    test('asinh, acosh, atanh', () {
      expect(EquationParser.parseOrNull('asinh(0)')!(0, 0), closeTo(0, 1e-9));
      expect(EquationParser.parseOrNull('acosh(1)')!(0, 0), closeTo(0, 1e-9));
      expect(EquationParser.parseOrNull('atanh(0)')!(0, 0), closeTo(0, 1e-9));
    });
  });

  group('EquationParser - Logs, Roots, Rounding & Multi-Arg Functions', () {
    test('log, ln, log2, log10, exp', () {
      expect(EquationParser.parseOrNull('log(e)')!(0, 0), closeTo(1, 1e-9));
      expect(EquationParser.parseOrNull('ln(e)')!(0, 0), closeTo(1, 1e-9));
      expect(EquationParser.parseOrNull('log2(8)')!(0, 0), closeTo(3, 1e-9));
      expect(EquationParser.parseOrNull('log10(100)')!(0, 0), closeTo(2, 1e-9));
      expect(EquationParser.parseOrNull('exp(0)')!(0, 0), closeTo(1, 1e-9));
    });

    test('sqrt, cbrt, abs, ceil, floor, round, sign', () {
      expect(EquationParser.parseOrNull('sqrt(16)')!(0, 0), equals(4));
      expect(EquationParser.parseOrNull('cbrt(-8)')!(0, 0), closeTo(-2, 1e-9));
      expect(EquationParser.parseOrNull('abs(-5)')!(0, 0), equals(5));
      expect(EquationParser.parseOrNull('ceil(2.3)')!(0, 0), equals(3));
      expect(EquationParser.parseOrNull('floor(2.9)')!(0, 0), equals(2));
      expect(EquationParser.parseOrNull('round(2.5)')!(0, 0), equals(3));
      expect(EquationParser.parseOrNull('sign(-4)')!(0, 0), equals(-1));
    });

    test('pow, min, max, hypot, mod', () {
      expect(EquationParser.parseOrNull('pow(2, 5)')!(0, 0), equals(32));
      expect(EquationParser.parseOrNull('min(3, 7)')!(0, 0), equals(3));
      expect(EquationParser.parseOrNull('max(3, 7)')!(0, 0), equals(7));
      expect(EquationParser.parseOrNull('hypot(3, 4)')!(0, 0), equals(5));
      expect(EquationParser.parseOrNull('mod(10, 3)')!(0, 0), equals(1));
    });
  });

  group('EquationParser - Invalid Equations', () {
    test('Empty, whitespace, unknown tokens, and syntax errors return null', () {
      expect(EquationParser.parseOrNull(''), isNull);
      expect(EquationParser.parseOrNull('   '), isNull);
      expect(EquationParser.parseOrNull('invalid + @'), isNull);
      expect(EquationParser.parseOrNull('unknownFunc(x)'), isNull);
      expect(EquationParser.parseOrNull('(x + 1'), isNull);
      expect(EquationParser.parseOrNull('pow(2)'), isNull);
      expect(EquationParser.parseOrNull('2 * * 3'), isNull);
    });
  });
}
