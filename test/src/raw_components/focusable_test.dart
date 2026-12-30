import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/src/app.dart';
import 'package:shadcn_ui/src/raw_components/focusable.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return ShadApp(
      home: Scaffold(body: Center(child: child)),
    );
  }

  // https://github.com/nank1ro/flutter-shadcn-ui/issues/731
  group('ShadFocusable focusNode swaps', () {
    late List<bool> focusChanges;

    setUp(() => focusChanges = []);

    Widget focusable(FocusNode? focusNode) => createTestWidget(
      ShadFocusable(
        focusNode: focusNode,
        onFocusChange: focusChanges.add,
        builder: (context, focused, child) =>
            Text(focused ? 'focused' : 'not focused'),
      ),
    );

    FocusNode currentNode(WidgetTester tester) =>
        Focus.of(tester.element(find.textContaining('focused')));

    Future<void> expectFollows(WidgetTester tester, FocusNode node) async {
      focusChanges.clear();
      node.requestFocus();
      await tester.pump();
      expect(find.text('focused'), findsOneWidget);
      expect(focusChanges, [true]);
      node.unfocus();
      await tester.pump();
      expect(find.text('not focused'), findsOneWidget);
      expect(focusChanges, [true, false]);
    }

    testWidgets('removing the external focusNode does not throw', (
      tester,
    ) async {
      final a = FocusNode();
      addTearDown(a.dispose);

      await tester.pumpWidget(focusable(a));
      a.requestFocus();
      await tester.pump();
      expect(find.text('focused'), findsOneWidget);
      expect(focusChanges, [true]);

      // The internal node is not focused. The swap itself is not reported.
      await tester.pumpWidget(focusable(null));
      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(find.text('not focused'), findsOneWidget);
      expect(focusChanges, [true]);
      // ignore: invalid_use_of_protected_member
      expect(a.hasListeners, isFalse);

      final internal = currentNode(tester);
      expect(internal, isNot(a));
      await expectFollows(tester, internal);
    });

    testWidgets('adding an external focusNode, then removing it, works', (
      tester,
    ) async {
      final a = FocusNode();
      addTearDown(a.dispose);

      await tester.pumpWidget(focusable(null));
      currentNode(tester).requestFocus();
      await tester.pump();
      expect(find.text('focused'), findsOneWidget);

      // Internal to external.
      await tester.pumpWidget(focusable(a));
      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(find.text('not focused'), findsOneWidget);
      expect(currentNode(tester), a);
      await expectFollows(tester, a);

      // Back to internal, while the external node is focused.
      a.requestFocus();
      await tester.pump();
      expect(find.text('focused'), findsOneWidget);
      await tester.pumpWidget(focusable(null));
      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(find.text('not focused'), findsOneWidget);
      await expectFollows(tester, currentNode(tester));
    });
  });
}
