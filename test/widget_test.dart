import 'package:flutter_test/flutter_test.dart';

import 'package:sensor_explorer/main.dart';

void main() {
  testWidgets('App builds without error', (WidgetTester tester) async {
    await tester.pumpWidget(const SensorExplorerApp());
    expect(find.text('Sensor Explorer'), findsOneWidget);
  });
}
