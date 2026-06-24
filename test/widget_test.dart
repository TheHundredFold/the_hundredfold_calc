import 'package:flutter_test/flutter_test.dart';
import 'package:the_hundredfold_calc/main.dart';

void main() {
  testWidgets('App loads with title and display', (WidgetTester tester) async {
    await tester.pumpWidget(const TheHundredFoldCalcApp());

    expect(find.text('TheHundredFold Calc'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Calculations appear here after you press ='), findsOneWidget);
  });
}
