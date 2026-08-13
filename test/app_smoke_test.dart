import 'package:flutter_test/flutter_test.dart';
import 'package:unimore_pocket_calculator/src/app.dart';
import 'package:unimore_pocket_calculator/src/state/app_controller.dart';

void main() {
  testWidgets('home screen opens calculator menu', (tester) async {
    await tester.pumpWidget(
      UnimoreApp(controller: AppController(persistence: false)),
    );
    expect(find.text('Work smarter.\nMeasure faster.'), findsOneWidget);
    expect(find.textContaining('Copyright © 2021'), findsOneWidget);
    await tester.tap(find.text('Explore calculators'));
    await tester.pumpAndSettle();
    expect(find.text('Calculator Menu'), findsOneWidget);
    expect(find.text('Coil Weight'), findsOneWidget);
  });
}
