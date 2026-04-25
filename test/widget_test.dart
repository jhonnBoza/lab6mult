import 'package:flutter_test/flutter_test.dart';
import 'package:lab6/main.dart';

void main() {
  testWidgets('La calculadora carga correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const FuturisticCalculatorApp());
    expect(find.text('Neo Calculator'), findsOneWidget);
    expect(find.text('='), findsOneWidget);
  });
}
