import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unimore_pocket_calculator/src/screens/roof_length_screen.dart';
import 'package:unimore_pocket_calculator/src/state/app_controller.dart';

void main() {
  testWidgets(
    'roof calculator restores original mode and keeps estimator optional',
    (tester) async {
      await tester.pumpWidget(
        AppScope(
          controller: AppController(persistence: false),
          child: const MaterialApp(home: RoofLengthScreen()),
        ),
      );

      expect(find.text('Original roof length calculator'), findsOneWidget);
      expect(find.text('Single Aguas'), findsOneWidget);
      expect(find.text('Dos Aguas'), findsOneWidget);
      expect(find.text('C · Hypotenuse'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.textContaining('Original note:'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Original note:'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).at(0), '3');
      await tester.enterText(find.byType(EditableText).at(1), '4');
      await tester.pump();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
      await tester.pumpAndSettle();
      expect(find.text('5.00'), findsOneWidget);

      await tester.tap(find.text('Material estimator'));
      await tester.pumpAndSettle();
      expect(find.text('Roof material estimator'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Panel planning'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Panel planning'), findsOneWidget);
    },
  );
}
