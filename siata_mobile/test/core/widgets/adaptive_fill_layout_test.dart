import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siata_mobile/core/widgets/adaptive_fill_layout.dart';

void main() {
  testWidgets(
    'header text field keeps focus when the keyboard makes the layout compact',
    (WidgetTester tester) async {
      // Landscape tablet: tall enough for the regular layout until the
      // keyboard takes the bottom half of the screen.
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveFillLayout(
              compactBelow: 560,
              header: TextField(focusNode: focus),
              body: const ColoredBox(color: Colors.grey),
              compactBody: const SizedBox(height: 280),
            ),
          ),
        ),
      );
      expect(find.byType(SliverFillRemaining), findsOneWidget);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      final editable = tester.state(find.byType(EditableText));

      tester.view.viewInsets = const FakeViewPadding(bottom: 400);
      await tester.pumpAndSettle();

      expect(find.byType(SliverFillRemaining), findsNothing);
      expect(focus.hasFocus, isTrue);
      expect(tester.state(find.byType(EditableText)), same(editable));
      expect(tester.testTextInput.isVisible, isTrue);
    },
  );
}
