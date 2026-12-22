import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/hourly_forecaste_item.dart';

void main() {
  test('loads the environment asset', () async {
    await dotenv.load(fileName: 'assets/weather.env');
  });

  testWidgets('renders an hourly forecast item', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HourlyForecastItem(
          time: '09:00',
          icon: Icons.sunny,
          temperature: '293.15 K',
        ),
      ),
    );

    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('293.15 K'), findsOneWidget);
  });
}
