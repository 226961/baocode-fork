import 'package:baocode/chat/widgets/bao_step_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('all step icons paint at their requested sizes', (tester) async {
    for (final size in [15.0, 30.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Wrap(
              children: [
                for (final kind in BaoStepIconKind.values)
                  BaoStepIcon(kind, size: size, color: Colors.black),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byType(BaoStepIcon),
        findsNWidgets(BaoStepIconKind.values.length),
      );
      for (final kind in BaoStepIconKind.values) {
        final icon = find.byWidgetPredicate(
          (widget) => widget is BaoStepIcon && widget.kind == kind,
        );
        expect(tester.getSize(icon), Size.square(size));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
