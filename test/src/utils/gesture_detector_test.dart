import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  group('ShadGestureDetector hover', () {
    const hover = Color(0xFFFF0000);

    Future<void> pumpButton(WidgetTester tester) {
      return tester.pumpWidget(
        ShadApp(
          home: Center(
            child: ShadButton.ghost(
              hoverBackgroundColor: hover,
              onPressed: () {},
              onLongPress: () {},
              child: const Text('Button'),
            ),
          ),
        ),
      );
    }

    Iterable<Color?> colors(WidgetTester tester) => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(ShadButton),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((d) => (d.decoration as BoxDecoration?)?.color);

    testWidgets('a mouse click keeps the hover state', (tester) async {
      await pumpButton(tester);
      final center = tester.getCenter(find.byType(ShadButton));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(center);
      await tester.pumpAndSettle();
      expect(colors(tester), contains(hover), reason: 'hovered before click');

      await mouse.down(center);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(colors(tester), contains(hover), reason: 'hovered after click');
    });

    testWidgets('a mouse long press keeps the hover state', (tester) async {
      await pumpButton(tester);
      final center = tester.getCenter(find.byType(ShadButton));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(center);
      await tester.pumpAndSettle();

      await mouse.down(center);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(
        colors(tester),
        contains(hover),
        reason: 'hovered after long press',
      );
    });

    testWidgets('the mouse leaving still clears the hover state', (
      tester,
    ) async {
      await pumpButton(tester);
      final center = tester.getCenter(find.byType(ShadButton));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(center);
      await mouse.down(center);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(colors(tester), contains(hover));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(colors(tester), isNot(contains(hover)));
    });

    testWidgets('a touch press shows hover and releasing clears it', (
      tester,
    ) async {
      await pumpButton(tester);
      final center = tester.getCenter(find.byType(ShadButton));

      final touch = await tester.startGesture(center);
      await tester.pumpAndSettle();
      expect(colors(tester), contains(hover), reason: 'hovered while pressed');

      await touch.up();
      await tester.pumpAndSettle();
      expect(
        colors(tester),
        isNot(contains(hover)),
        reason: 'not hovered after release',
      );
    });

    testWidgets('a mouse press outside does not stop a touch from unhovering', (
      tester,
    ) async {
      await pumpButton(tester);
      final center = tester.getCenter(find.byType(ShadButton));

      final touch = await tester.startGesture(center);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      expect(colors(tester), contains(hover), reason: 'hovered while pressed');

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.down(const Offset(5, 5));
      await mouse.up();

      await touch.up();
      await tester.pumpAndSettle();
      expect(
        colors(tester),
        isNot(contains(hover)),
        reason: 'not hovered after the touch release',
      );
    });

    testWidgets('an outside mouse click closes a tooltip opened by touch', (
      tester,
    ) async {
      await tester.pumpWidget(
        ShadApp(
          home: Center(
            child: ShadTooltip(
              builder: (context) => const Text('Tooltip'),
              child: ShadButton(
                onPressed: () {},
                child: const Text('trigger'),
              ),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(5, 5));
      addTearDown(mouse.removePointer);

      await tester.tap(find.text('trigger'));
      await tester.pumpAndSettle();
      expect(find.text('Tooltip'), findsOneWidget, reason: 'opened by touch');

      await mouse.down(const Offset(5, 5));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('Tooltip'), findsNothing, reason: 'closed by the click');
    });

    testWidgets('a touch on a widget the mouse is over keeps its hover', (
      tester,
    ) async {
      await pumpButton(tester);
      final center = tester.getCenter(find.byType(ShadButton));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(center);
      await tester.pumpAndSettle();
      expect(colors(tester), contains(hover), reason: 'hovered by the mouse');

      final touch = await tester.startGesture(center);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await touch.up();
      await tester.pumpAndSettle();
      expect(
        colors(tester),
        contains(hover),
        reason: 'the mouse is still over the widget',
      );
    });
  });
}
