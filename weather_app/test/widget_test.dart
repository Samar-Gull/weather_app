
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_ai_app/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const WeatherApp());
    expect(find.text('AI Weather Advisor'), findsOneWidget);
  });
}
