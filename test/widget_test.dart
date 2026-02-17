import 'package:flutter_test/flutter_test.dart';
import 'package:mubassat_law/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MubassatLawApp());
    await tester.pump();
    expect(find.text('مبسط'), findsWidgets);
  });
}
