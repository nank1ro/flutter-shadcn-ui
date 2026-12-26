import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/src/app.dart';
import 'package:shadcn_ui/src/components/accordion.dart';

void main() {
  /// Wraps a widget with necessary providers and material app structure for
  /// testing.
  Widget createTestWidget(Widget child) {
    return ShadApp(
      home: Scaffold(
        body: child,
      ),
    );
  }

  group('ShadAccordion', () {
    testWidgets('renders single variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            initialValue: 'item1',
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                child: Text('Content 1'),
              ),
              ShadAccordionItem(
                value: 'item2',
                title: Text('Item 2'),
                child: Text('Content 2'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check initial state
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsNothing);

      // Tap to collapse
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);

      // Tap second item
      await tester.tap(find.text('Item 2'));
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);
    });

    testWidgets('renders multiple variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion.multiple(
            initialValue: const ['item1'],
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                child: Text('Content 1'),
              ),
              ShadAccordionItem(
                value: 'item2',
                title: Text('Item 2'),
                child: Text('Content 2'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check initial state
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsNothing);

      // Expand second item
      await tester.tap(find.text('Item 2'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsOneWidget);

      // Collapse first item
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(find.text('Content 2'), findsOneWidget);
    });

    /// Tests that custom styles are applied correctly to the accordion item.
    testWidgets('applies custom styles correctly', (WidgetTester tester) async {
      const customPadding = EdgeInsets.all(20);
      const customColor = Colors.red;

      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                padding: customPadding,
                icon: Icon(Icons.star, color: customColor),
                titleStyle: TextStyle(fontSize: 20),
                child: Text('Content 1'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find the ShadAccordionItem
      final itemFinder = find.byType(ShadAccordionItem<String>);
      expect(itemFinder, findsOneWidget);

      // Check padding - look for the Padding widget that wraps the Row
      final paddingFinder = find.descendant(
        of: itemFinder,
        matching: find.byWidgetPredicate(
          (widget) => widget is Padding && widget.padding == customPadding,
        ),
      );
      expect(
        paddingFinder,
        findsOneWidget,
        reason: 'Should find Padding with custom padding',
      );
      final padding = tester.widget<Padding>(paddingFinder);
      expect(padding.padding, customPadding);

      // Check icon color
      final iconFinder = find.descendant(
        of: itemFinder,
        matching: find.byType(Icon),
      );
      expect(iconFinder, findsOneWidget, reason: 'Should find the custom Icon');
      final icon = tester.widget<Icon>(iconFinder);
      expect(icon.color, customColor);

      // Check title style
      final defaultTextStyleFinder = find.descendant(
        of: itemFinder,
        matching: find.byWidgetPredicate(
          (widget) => widget is DefaultTextStyle && widget.style.fontSize == 20,
        ),
      );
      expect(
        defaultTextStyleFinder,
        findsOneWidget,
        reason: 'Should find DefaultTextStyle with fontSize 20',
      );
    });

    /// Tests the hover effect on the title, ensuring underline appears when
    /// hovered.
    testWidgets('handles hover effect correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                underlineTitleOnHover: true,
                child: Text('Content 1'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find the ShadAccordionItem
      final itemFinder = find.byType(ShadAccordionItem<String>);
      expect(itemFinder, findsOneWidget);

      // Initial state - no underline
      final textStyleFinder = find.descendant(
        of: itemFinder,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DefaultTextStyle &&
              widget.child is Text &&
              (widget.child as Text).data == 'Item 1',
        ),
      );
      expect(
        textStyleFinder,
        findsOneWidget,
        reason: 'Should find DefaultTextStyle wrapping title',
      );
      final initialTextStyle = tester.widget<DefaultTextStyle>(textStyleFinder);
      expect(
        initialTextStyle.style.decoration,
        TextDecoration.none,
        reason: 'No underline initially',
      );

      // Simulate hover by entering pointer
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.text('Item 1')));
      await tester.pumpAndSettle();

      final hoverTextStyle = tester.widget<DefaultTextStyle>(textStyleFinder);
      expect(
        hoverTextStyle.style.decoration,
        TextDecoration.underline,
        reason: 'Underline should appear on hover',
      );

      // Exit hover
      await gesture.moveTo(Offset.infinite);
      await tester.pumpAndSettle();
      final exitTextStyle = tester.widget<DefaultTextStyle>(textStyleFinder);
      expect(
        exitTextStyle.style.decoration,
        TextDecoration.none,
        reason: 'Underline should disappear after hover',
      );
    });

    // https://github.com/nank1ro/flutter-shadcn-ui/issues/731
    testWidgets('the title underline follows a swapped focusNode', (
      tester,
    ) async {
      final a = FocusNode();
      final b = FocusNode();
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      Widget build(FocusNode focusNode) => createTestWidget(
        ShadAccordion<String>(
          children: [
            ShadAccordionItem(
              value: 'item1',
              focusNode: focusNode,
              title: const Text('Item 1'),
              child: const Text('Content 1'),
            ),
          ],
        ),
      );

      TextDecoration? titleDecoration() => DefaultTextStyle.of(
        tester.element(find.text('Item 1')),
      ).style.decoration;

      await tester.pumpWidget(build(a));
      await tester.pumpWidget(build(b));
      // ignore: invalid_use_of_protected_member
      expect(a.hasListeners, isFalse);

      b.requestFocus();
      await tester.pumpAndSettle();
      expect(titleDecoration(), TextDecoration.underline);

      // The focused node is replaced by one without focus.
      await tester.pumpWidget(build(a));
      await tester.pumpAndSettle();
      expect(a.hasFocus, isFalse);
      expect(titleDecoration(), TextDecoration.none);

      // The focused node is disposed right before it is replaced.
      final c = FocusNode();
      await tester.pumpWidget(build(c));
      c.requestFocus();
      await tester.pumpAndSettle();
      expect(titleDecoration(), TextDecoration.underline);
      c.dispose();
      await tester.pumpWidget(build(a));
      await tester.pumpAndSettle();
      expect(titleDecoration(), TextDecoration.none);
    });

    for (final removed in [false, true]) {
      testWidgets('the title stays underlined on hover when a focused '
          'focusNode is ${removed ? 'removed' : 'replaced'}', (tester) async {
        final focusNode = FocusNode();
        final replacement = removed ? null : FocusNode();
        addTearDown(focusNode.dispose);
        addTearDown(() => replacement?.dispose());

        Widget build(FocusNode? focusNode) => createTestWidget(
          ShadAccordion<String>(
            children: [
              ShadAccordionItem(
                value: 'item1',
                focusNode: focusNode,
                title: const Text('Item 1'),
                child: const Text('Content 1'),
              ),
            ],
          ),
        );

        TextDecoration? titleDecoration() => DefaultTextStyle.of(
          tester.element(find.text('Item 1')),
        ).style.decoration;

        await tester.pumpWidget(build(focusNode));
        focusNode.requestFocus();
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(find.text('Item 1')));
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isTrue);
        expect(titleDecoration(), TextDecoration.underline);

        await tester.pumpWidget(build(replacement));
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isFalse);
        expect(titleDecoration(), TextDecoration.underline);

        await gesture.moveTo(Offset.infinite);
        await tester.pumpAndSettle();
        expect(titleDecoration(), TextDecoration.none);
      });
    }

    testWidgets('the title stays underlined until hover and focus are gone', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                child: Text('Content 1'),
              ),
              ShadAccordionItem(
                value: 'item2',
                title: Text('Item 2'),
                child: Text('Content 2'),
              ),
            ],
          ),
        ),
      );

      TextDecoration? decorationOf(String title) => DefaultTextStyle.of(
        tester.element(find.text(title)),
      ).style.decoration;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(decorationOf('Item 1'), TextDecoration.underline);
      expect(decorationOf('Item 2'), TextDecoration.none);

      // The pointer leaves while the header is still focused.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text('Item 1')));
      await tester.pumpAndSettle();
      await gesture.moveTo(Offset.infinite);
      await tester.pumpAndSettle();
      expect(decorationOf('Item 1'), TextDecoration.underline);

      // The focus leaves while the pointer is still over the header.
      await gesture.moveTo(tester.getCenter(find.text('Item 1')));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(decorationOf('Item 1'), TextDecoration.underline);
      expect(decorationOf('Item 2'), TextDecoration.underline);

      await gesture.moveTo(Offset.infinite);
      await tester.pumpAndSettle();
      expect(decorationOf('Item 1'), TextDecoration.none);
    });

    testWidgets('ShadAccordion matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            children: List.generate(2, (index) {
              return ShadAccordionItem(
                value: 'item$index',
                title: Text('Item $index'),
                child: Text('Content $index'),
              );
            }),
          ),
        ),
      );

      expect(
        find.byType(ShadAccordion<String>),
        matchesGoldenFile('goldens/accordion.png'),
      );
    });
  });
}
