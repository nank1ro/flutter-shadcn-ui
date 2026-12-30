import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/src/app.dart';
import 'package:shadcn_ui/src/components/button.dart'; // Adjust import path based on your project structure
import 'package:shadcn_ui/src/theme/components/decorator.dart';
import 'package:shadcn_ui/src/theme/theme.dart';
import 'package:shadcn_ui/src/utils/states_controller.dart';

void main() {
  // Helper method to create a test widget wrapped in ShadApp and Scaffold
  Widget createTestWidget(Widget child) {
    return ShadApp(
      home: Scaffold(
        body: child,
      ),
    );
  }

  group('ShadButton', () {
    testWidgets('renders primary variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton(
            child: Text('Primary Button'),
          ),
        ),
      );

      // Check if the child content renders
      expect(find.text('Primary Button'), findsOneWidget);

      // Check basic layout (Row should contain the child)
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);

      // Verify the button is enabled by default
      expect(find.byType(ShadButton), findsOneWidget);
      final button = tester.widget<ShadButton>(find.byType(ShadButton));
      expect(button.enabled, true);
    });

    testWidgets('renders destructive variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.destructive(
            child: Text('Destructive Button'),
          ),
        ),
      );

      // Check if the child content renders
      expect(find.text('Destructive Button'), findsOneWidget);

      // Check basic layout
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);
    });

    testWidgets('renders outline variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.outline(
            child: Text('Outline Button'),
          ),
        ),
      );

      // Check if the child content renders
      expect(find.text('Outline Button'), findsOneWidget);

      // Check basic layout
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);
    });

    testWidgets('renders secondary variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.secondary(
            child: Text('Secondary Button'),
          ),
        ),
      );

      // Check if the child content renders
      expect(find.text('Secondary Button'), findsOneWidget);

      // Check basic layout
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);
    });

    testWidgets('renders ghost variant correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.ghost(
            child: Text('Ghost Button'),
          ),
        ),
      );

      // Check if the child content renders
      expect(find.text('Ghost Button'), findsOneWidget);

      // Check basic layout
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);
    });

    testWidgets('renders link variant correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.link(
            child: Text('Link Button'),
          ),
        ),
      );

      // Check if the child content renders
      expect(find.text('Link Button'), findsOneWidget);

      // Check basic layout (no leading/trailing, so just the child)
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);
    });

    testWidgets('renders with leading and trailing widgets', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton(
            leading: Icon(Icons.star),
            trailing: Icon(Icons.arrow_forward),
            child: Text('Button with Icons'),
          ),
        ),
      );

      // Check if all components render
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('Button with Icons'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);

      // Check layout includes all three widgets in a Row
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);
      expect(
        find.descendant(of: rowFinder, matching: find.byType(Icon)),
        findsNWidgets(2),
      );
      expect(
        find.descendant(
          of: rowFinder,
          matching: find.text('Button with Icons'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('applies custom styles correctly', (WidgetTester tester) async {
      const customBackgroundColor = Colors.blue;
      const customPadding = EdgeInsets.all(20);
      const customWidth = 200.0;

      await tester.pumpWidget(
        createTestWidget(
          const ShadButton(
            backgroundColor: customBackgroundColor,
            padding: customPadding,
            width: customWidth,
            child: Text('Styled Button'),
          ),
        ),
      );

      // Find the ShadButton widget
      final buttonFinder = find.byType(ShadButton);
      expect(buttonFinder, findsOneWidget);

      // Find the ConstrainedBox that applies width constraints
      final constrainedBoxFinder = find.descendant(
        of: buttonFinder,
        matching: find.byType(ConstrainedBox),
      );
      expect(constrainedBoxFinder, findsOneWidget);
      final constrainedBox = tester.widget<ConstrainedBox>(
        constrainedBoxFinder,
      );
      expect(constrainedBox.constraints.minWidth, customWidth);

      // Find the Padding widget
      final paddingFinder = find.descendant(
        of: constrainedBoxFinder,
        matching: find.byType(Padding),
      );
      expect(paddingFinder, findsOneWidget);
      final padding = tester.widget<Padding>(paddingFinder);
      expect(padding.padding, customPadding);

      // Find the ShadDecorator and check background color
      final decoratorFinder = find.descendant(
        of: buttonFinder,
        matching: find.byType(ShadDecorator),
      );
      expect(decoratorFinder, findsOneWidget);
      final decorator = tester.widget<ShadDecorator>(decoratorFinder);
      expect(decorator.decoration?.color, customBackgroundColor);
    });

    testWidgets('handles disabled state correctly', (
      WidgetTester tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        createTestWidget(
          ShadButton(
            enabled: false,
            onPressed: () => pressed = true,
            child: const Text('Disabled Button'),
          ),
        ),
      );

      // Verify the button renders
      expect(find.text('Disabled Button'), findsOneWidget);

      // Verify onPressed isn’t callable without tapping (since it’s disabled)
      expect(pressed, false);

      // Check opacity is reduced for disabled state
      final opacityFinder = find.descendant(
        of: find.byType(ShadButton),
        matching: find.byType(Opacity),
      );
      expect(opacityFinder, findsOneWidget);
      final opacity = tester.widget<Opacity>(opacityFinder);
      expect(opacity.opacity, 0.5);

      // Verify AbsorbPointer is present and absorbing events
      final absorbPointerFinder = find.descendant(
        of: find.byType(ShadButton),
        matching: find.byType(AbsorbPointer),
      );
      expect(absorbPointerFinder, findsOneWidget);
      final absorbPointer = tester.widget<AbsorbPointer>(absorbPointerFinder);
      expect(absorbPointer.absorbing, true);
    });

    testWidgets('handles focus correctly', (WidgetTester tester) async {
      final focusNode = FocusNode();
      await tester.pumpWidget(
        createTestWidget(
          ShadButton(
            focusNode: focusNode,
            child: const Text('Focusable Button'),
          ),
        ),
      );

      // Focus the button
      focusNode.requestFocus();
      await tester.pumpAndSettle();

      // Verify the button is focused
      expect(focusNode.hasFocus, true);

      // Check that ShadDecorator reflects the focused state
      final decoratorFinder = find.descendant(
        of: find.byType(ShadButton),
        matching: find.byType(ShadDecorator),
      );
      expect(decoratorFinder, findsOneWidget);
      final decorator = tester.widget<ShadDecorator>(decoratorFinder);
      expect(decorator.focused, true);
    });

    testWidgets('handles text direction correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton(
            textDirection: TextDirection.rtl,
            leading: Icon(Icons.arrow_back),
            trailing: Icon(Icons.arrow_forward),
            child: Text('RTL Button'),
          ),
        ),
      );

      // Check Row reflects RTL text direction
      final rowFinder = find.byType(Row);
      expect(rowFinder, findsOneWidget);
      final row = tester.widget<Row>(rowFinder);
      expect(row.textDirection, TextDirection.rtl);

      expect(row.children.elementAt(0), isA<Icon>()); // trailing
      expect(row.children.elementAt(1), isA<SizedBox>()); // space
      expect(row.children.elementAt(2), isA<Text>()); // child
      expect(row.children.elementAt(3), isA<SizedBox>()); // space
      expect(row.children.elementAt(4), isA<Icon>()); // leading
    });

    testWidgets('handles size variations correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton(
            size: ShadButtonSize.lg,
            child: Text('Large Button'),
          ),
        ),
      );

      // Verify the button renders with large size
      final constrainedBoxFinder = find.descendant(
        of: find.byType(ShadButton),
        matching: find.byType(ConstrainedBox),
      );
      expect(constrainedBoxFinder, findsOneWidget);
      final constrainedBox = tester.widget<ConstrainedBox>(
        constrainedBoxFinder,
      );
      final theme = ShadTheme.of(tester.element(find.byType(ShadButton)));
      expect(
        constrainedBox.constraints.minHeight,
        theme.buttonSizesTheme.lg?.height,
      );
    });

    testWidgets('executes onPressed callback on tap', (
      WidgetTester tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        createTestWidget(
          ShadButton(
            child: const Text('Press Me'),
            onPressed: () => pressed = true,
          ),
        ),
      );

      // Tap the button
      await tester.tap(find.text('Press Me'));
      await tester.pumpAndSettle();

      // Verify onPressed was called
      expect(pressed, true);
    });

    testWidgets('ShadButton matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton(
            leading: Icon(Icons.star),
            trailing: Icon(Icons.arrow_forward),
            child: Text('Button'),
          ),
        ),
      );

      expect(
        find.byType(ShadButton),
        matchesGoldenFile('goldens/button.png'),
      );
    });

    testWidgets('ShadButton.destructive matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.destructive(
            leading: Icon(Icons.star),
            trailing: Icon(Icons.arrow_forward),
            child: Text('Button'),
          ),
        ),
      );

      expect(
        find.byType(ShadButton),
        matchesGoldenFile('goldens/button_destructive.png'),
      );
    });

    testWidgets('ShadButton.outline matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.outline(
            leading: Icon(Icons.star),
            trailing: Icon(Icons.arrow_forward),
            child: Text('Button'),
          ),
        ),
      );

      expect(
        find.byType(ShadButton),
        matchesGoldenFile('goldens/button_outline.png'),
      );
    });

    testWidgets('ShadButton.secondary matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.secondary(
            leading: Icon(Icons.star),
            trailing: Icon(Icons.arrow_forward),
            child: Text('Button'),
          ),
        ),
      );

      expect(
        find.byType(ShadButton),
        matchesGoldenFile('goldens/button_secondary.png'),
      );
    });

    testWidgets('ShadButton.ghost matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.ghost(
            leading: Icon(Icons.star),
            trailing: Icon(Icons.arrow_forward),
            child: Text('Button'),
          ),
        ),
      );

      expect(
        find.byType(ShadButton),
        matchesGoldenFile('goldens/button_ghost.png'),
      );
    });

    testWidgets('ShadButton.link matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadButton.link(
            leading: Icon(Icons.star),
            trailing: Icon(Icons.arrow_forward),
            child: Text('Button'),
          ),
        ),
      );

      expect(
        find.byType(ShadButton),
        matchesGoldenFile('goldens/button_link.png'),
      );
    });
  });

  // https://github.com/nank1ro/flutter-shadcn-ui/issues/731
  group('ShadButton focusNode and statesController swaps', () {
    Widget button({
      ShadStatesController? statesController,
      FocusNode? focusNode,
      bool enabled = true,
    }) {
      return createTestWidget(
        ShadButton(
          statesController: statesController,
          focusNode: focusNode,
          enabled: enabled,
          onPressed: () {},
          child: const Text('Button'),
        ),
      );
    }

    double opacity(WidgetTester tester) => tester
        .widget<Opacity>(
          find.descendant(
            of: find.byType(ShadButton),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;

    testWidgets('removing the external statesController does not throw', (
      tester,
    ) async {
      final controller = ShadStatesController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        button(statesController: controller, enabled: false),
      );
      expect(opacity(tester), .5);

      await tester.pumpWidget(button(enabled: false));
      expect(tester.takeException(), isNull);
      expect(opacity(tester), .5);

      await tester.pumpWidget(button());
      expect(opacity(tester), 1);
      // The removed controller is no longer updated.
      expect(controller.value, {ShadState.disabled});
    });

    testWidgets('a new statesController receives the current states', (
      tester,
    ) async {
      final a = ShadStatesController();
      final b = ShadStatesController({ShadState.disabled});
      final focusNode = FocusNode();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(button(focusNode: focusNode));
      focusNode.requestFocus();
      await tester.pump();

      // Internal to external.
      await tester.pumpWidget(
        button(focusNode: focusNode, statesController: a),
      );
      expect(a.value, {ShadState.focused});

      // External to another external.
      await tester.pumpWidget(
        button(focusNode: focusNode, statesController: b),
      );
      expect(b.value, {ShadState.focused});
      expect(opacity(tester), 1);

      await tester.pumpWidget(
        button(focusNode: focusNode, statesController: a, enabled: false),
      );
      expect(a.value, contains(ShadState.disabled));
      expect(opacity(tester), .5);
    });

    testWidgets('the focused state follows a swapped focusNode', (
      tester,
    ) async {
      final states = ShadStatesController();
      final a = FocusNode();
      final b = FocusNode();
      addTearDown(states.dispose);
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      Future<void> expectFollows(FocusNode node) async {
        node.requestFocus();
        await tester.pump();
        expect(states.value, contains(ShadState.focused));
        node.unfocus();
        await tester.pump();
        expect(states.value, isNot(contains(ShadState.focused)));
      }

      await tester.pumpWidget(button(statesController: states));

      // Internal to external.
      await tester.pumpWidget(button(statesController: states, focusNode: a));
      await expectFollows(a);

      // External to another external.
      await tester.pumpWidget(button(statesController: states, focusNode: b));
      await expectFollows(b);
      // ignore: invalid_use_of_protected_member
      expect(a.hasListeners, isFalse);

      // External to internal.
      await tester.pumpWidget(button(statesController: states));
      // ignore: invalid_use_of_protected_member
      expect(b.hasListeners, isFalse);
      await expectFollows(Focus.of(tester.element(find.text('Button'))));
    });

    testWidgets('swapping away a focused focusNode clears the focused state', (
      tester,
    ) async {
      final states = ShadStatesController();
      final a = FocusNode();
      final b = FocusNode();
      addTearDown(states.dispose);
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      await tester.pumpWidget(button(statesController: states, focusNode: a));
      a.requestFocus();
      await tester.pump();
      expect(states.value, contains(ShadState.focused));

      await tester.pumpWidget(button(statesController: states, focusNode: b));
      await tester.pump();
      expect(b.hasFocus, isFalse);
      expect(states.value, isNot(contains(ShadState.focused)));
    });

    testWidgets('the focus ring and onFocusChange follow a swapped focusNode', (
      tester,
    ) async {
      final a = FocusNode();
      final b = FocusNode();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      final focusChanges = <bool>[];

      Widget build(FocusNode focusNode) => createTestWidget(
        ShadButton(
          focusNode: focusNode,
          onFocusChange: focusChanges.add,
          onPressed: () {},
          child: const Text('Button'),
        ),
      );

      bool ring() =>
          tester.widget<ShadDecorator>(find.byType(ShadDecorator)).focused;

      await tester.pumpWidget(build(a));
      a.requestFocus();
      await tester.pump();
      expect(ring(), isTrue);
      expect(focusChanges, [true]);

      // The new node is not focused. The swap itself is not reported.
      await tester.pumpWidget(build(b));
      await tester.pump();
      expect(b.hasFocus, isFalse);
      expect(ring(), isFalse);
      expect(focusChanges, [true]);

      b.requestFocus();
      await tester.pump();
      expect(ring(), isTrue);
      expect(focusChanges, [true, true]);
    });

    group('with a listener above the button', () {
      late ShadStatesController states;
      late StateSetter rebuildButton;

      setUp(() => states = ShadStatesController());
      tearDown(() => states.dispose());

      // Only the button rebuilds with rebuildButton, not the listener above.
      Future<void> pumpBelowListener(
        WidgetTester tester,
        Widget Function() builder,
      ) => tester.pumpWidget(
        createTestWidget(
          ValueListenableBuilder(
            valueListenable: states,
            builder: (context, value, child) => Column(
              children: [
                Text(value.map((state) => state.name).join(',')),
                child!,
              ],
            ),
            child: StatefulBuilder(
              builder: (context, setState) {
                rebuildButton = setState;
                return builder();
              },
            ),
          ),
        ),
      );

      testWidgets('swapping the statesController does not throw', (
        tester,
      ) async {
        ShadStatesController? current;
        await pumpBelowListener(
          tester,
          () => ShadButton(
            statesController: current,
            enabled: false,
            child: const Text('Button'),
          ),
        );

        rebuildButton(() => current = states);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(states.value, {ShadState.disabled});
        expect(opacity(tester), .5);

        await tester.pump();
        expect(find.text('disabled'), findsOneWidget);
      });

      testWidgets('swapping the focusNode does not throw', (tester) async {
        final a = FocusNode();
        final b = FocusNode();
        addTearDown(a.dispose);
        addTearDown(b.dispose);
        var current = a;
        await pumpBelowListener(
          tester,
          () => ShadButton(
            statesController: states,
            focusNode: current,
            child: const Text('Button'),
          ),
        );
        a.requestFocus();
        await tester.pump();
        await tester.pump();
        expect(find.text('focused'), findsOneWidget);

        rebuildButton(() => current = b);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(states.value, isEmpty);

        await tester.pump();
        expect(find.text('focused'), findsNothing);
      });

      testWidgets('toggling enabled does not throw', (tester) async {
        var enabled = true;
        await pumpBelowListener(
          tester,
          () => ShadButton(
            statesController: states,
            enabled: enabled,
            child: const Text('Button'),
          ),
        );

        rebuildButton(() => enabled = false);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(opacity(tester), .5);

        await tester.pump();
        expect(find.text('disabled'), findsOneWidget);
      });

      testWidgets('swapping or unmounting before listeners are notified does '
          'not throw', (tester) async {
        final other = ShadStatesController();
        ShadStatesController? current;
        var visible = true;
        await pumpBelowListener(
          tester,
          () => visible
              ? ShadButton(
                  statesController: current,
                  enabled: false,
                  child: const Text('Button'),
                )
              : const SizedBox(),
        );

        // Runs after the build, but before the listeners are notified.
        void rebuildBeforeNotifying(VoidCallback fn) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            rebuildButton(fn);
            tester.binding.buildOwner!
              ..buildScope(tester.binding.rootElement!)
              ..finalizeTree();
          });
        }

        rebuildBeforeNotifying(() => current = null);
        WidgetsBinding.instance.addPostFrameCallback((_) => other.dispose());
        rebuildButton(() => current = other);
        await tester.pump();
        expect(tester.takeException(), isNull);

        rebuildBeforeNotifying(() => visible = false);
        rebuildButton(() => current = states);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(ShadButton), findsNothing);

        // The listener still receives the last value.
        await tester.pump();
        expect(find.text('disabled'), findsOneWidget);
      });
    });
  });
}
