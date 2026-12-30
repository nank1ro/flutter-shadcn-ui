import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  Widget createTestWidget(
    Widget child, {
    ShadThemeData? theme,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return ShadApp(
      theme: theme,
      home: Directionality(
        textDirection: textDirection,
        child: Scaffold(
          body: Center(child: SizedBox(width: 400, child: child)),
        ),
      ),
    );
  }

  ShadDecorator itemDecorator(WidgetTester tester) {
    return tester.widget<ShadDecorator>(
      find
          .descendant(
            of: find.byType(ShadItem),
            matching: find.byType(ShadDecorator),
          )
          .first,
    );
  }

  final buttonSemantics = find.descendant(
    of: find.byType(ShadItem),
    matching: find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.button == true,
    ),
  );

  ShadThemeData themeOf(WidgetTester tester) {
    return ShadTheme.of(tester.element(find.byType(ShadItem).first));
  }

  group('ShadItem', () {
    testWidgets('renders all the slots', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            header: Text('Header'),
            media: ShadItemMedia.icon(child: Icon(LucideIcons.user)),
            title: Text('Title'),
            description: Text('Description'),
            actions: Text('Action'),
            footer: Text('Footer'),
            child: Text('Child'),
          ),
        ),
      );

      for (final text in [
        'Header',
        'Title',
        'Description',
        'Child',
        'Action',
        'Footer',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.byIcon(LucideIcons.user), findsOneWidget);
    });

    testWidgets('centers the media when there is no description', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            media: ShadItemMedia.icon(child: Icon(LucideIcons.user)),
            title: Text('Title'),
          ),
        ),
      );

      final media = tester.getCenter(find.byType(ShadItemMedia));
      final title = tester.getCenter(find.text('Title'));
      expect(media.dy, title.dy);
    });

    testWidgets(
      'aligns the media to the top with a 2px offset when there is a '
      'description',
      (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            const ShadItem(
              media: ShadItemMedia.icon(child: Icon(LucideIcons.user)),
              title: Text('Title'),
              description: Text('Description'),
              actions: SizedBox.square(
                dimension: 100,
                key: ValueKey('actions'),
              ),
            ),
          ),
        );

        // Like the web, the media sits at the top of the line, which is as
        // tall as the actions here, nudged down by 2px.
        final item = tester.getTopLeft(find.byType(ShadItem));
        final media = tester.getTopLeft(find.byType(ShadItemMedia));
        // 16 padding + 1 border
        expect(media.dy, item.dy + 17 + 2);

        // The actions are taller than the content and the content is
        // centered with them.
        final actions = tester.getCenter(find.byKey(const ValueKey('actions')));
        final contentCenter = tester.getCenter(find.byType(ShadItemContent));
        expect(contentCenter.dy, actions.dy);
      },
    );

    testWidgets('header and footer span the full width', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            header: SizedBox(height: 10, key: ValueKey('header')),
            title: Text('Title'),
            footer: SizedBox(height: 10, key: ValueKey('footer')),
          ),
        ),
      );

      // 400 - 2 * (16 padding + 1 border)
      expect(tester.getSize(find.byKey(const ValueKey('header'))).width, 366);
      expect(tester.getSize(find.byKey(const ValueKey('footer'))).width, 366);
    });

    testWidgets('clamps the description to two lines', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            title: Text('Title'),
            description: Text('Description'),
          ),
        ),
      );

      final style = DefaultTextStyle.of(
        tester.element(find.text('Description')),
      );
      expect(style.maxLines, 2);
      expect(style.overflow, TextOverflow.ellipsis);
    });

    testWidgets('uses the title and description text styles', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            title: Text('Title'),
            description: Text('Description'),
          ),
        ),
      );

      final theme = themeOf(tester);
      final title = DefaultTextStyle.of(
        tester.element(find.text('Title')),
      ).style;
      expect(title.fontSize, 14);
      expect(title.fontWeight, FontWeight.w500);
      expect(title.height, 1.375);
      expect(title.color, theme.colorScheme.foreground);

      final description = DefaultTextStyle.of(
        tester.element(find.text('Description')),
      ).style;
      expect(description.fontSize, 14);
      expect(description.height, 1.5);
      expect(description.color, theme.colorScheme.mutedForeground);
    });

    testWidgets('primary variant has a transparent border and no background', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(const ShadItem(title: Text('Title'))),
      );

      final decoration = itemDecorator(tester).decoration!;
      expect(decoration.color, isNull);
      expect(decoration.border?.top?.width, 1);
      expect(decoration.border?.top?.color, const Color(0x00000000));
    });

    testWidgets('outline variant uses the border color', (tester) async {
      await tester.pumpWidget(
        createTestWidget(const ShadItem.outline(title: Text('Title'))),
      );

      final decoration = itemDecorator(tester).decoration!;
      expect(decoration.color, isNull);
      expect(
        decoration.border?.top?.color,
        themeOf(tester).colorScheme.border,
      );
    });

    testWidgets('muted variant uses the muted background', (tester) async {
      await tester.pumpWidget(
        createTestWidget(const ShadItem.muted(title: Text('Title'))),
      );

      expect(
        itemDecorator(tester).decoration!.color,
        themeOf(tester).colorScheme.muted.withValues(alpha: .5),
      );
    });

    testWidgets('regular size uses 16px padding and gap', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            media: SizedBox.square(dimension: 20, key: ValueKey('media')),
            title: Text('Title'),
          ),
        ),
      );

      final item = tester.getTopLeft(find.byType(ShadItem));
      final media = tester.getRect(find.byKey(const ValueKey('media')));
      final title = tester.getTopLeft(find.byType(ShadItemContent));
      // 16 padding + 1 border
      expect(media.left - item.dx, 17);
      expect(title.dx - media.right, 16);
    });

    testWidgets('sm size uses 16x12 padding and a 10px gap', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            size: ShadItemSize.sm,
            media: SizedBox.square(dimension: 20, key: ValueKey('media')),
            title: Text('Title'),
          ),
        ),
      );

      final item = tester.getRect(find.byType(ShadItem));
      final media = tester.getRect(find.byKey(const ValueKey('media')));
      final title = tester.getTopLeft(find.byType(ShadItemContent));
      expect(media.left - item.left, 17);
      expect(media.top - item.top, 13);
      expect(title.dx - media.right, 10);
    });

    testWidgets('reads the defaults from the theme', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          theme: ShadThemeData(
            colorScheme: const ShadSlateColorScheme.light(),
            primaryItemTheme: const ShadItemTheme(
              backgroundColor: Colors.red,
              titleStyle: TextStyle(fontSize: 20),
              descriptionMaxLines: 3,
            ),
          ),
          const ShadItem(
            title: Text('Title'),
            description: Text('Description'),
          ),
        ),
      );

      expect(itemDecorator(tester).decoration!.color, Colors.red);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Title'))).style.fontSize,
        20,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('Description'))).maxLines,
        3,
      );
    });

    testWidgets('widget parameters override the theme', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          theme: ShadThemeData(
            colorScheme: const ShadSlateColorScheme.light(),
            primaryItemTheme: const ShadItemTheme(
              backgroundColor: Colors.red,
              titleStyle: TextStyle(fontSize: 20),
            ),
          ),
          const ShadItem(
            backgroundColor: Colors.blue,
            titleStyle: TextStyle(fontSize: 12),
            descriptionMaxLines: 1,
            title: Text('Title'),
            description: Text('Description'),
          ),
        ),
      );

      expect(itemDecorator(tester).decoration!.color, Colors.blue);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Title'))).style.fontSize,
        12,
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('Description'))).maxLines,
        1,
      );
    });

    testWidgets('building blocks use the theme of the parent variant', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          theme: ShadThemeData(
            colorScheme: const ShadSlateColorScheme.light(),
            mutedItemTheme: const ShadItemTheme(
              mediaIconContainerSize: 48,
              titleStyle: TextStyle(fontSize: 20),
            ),
          ),
          const ShadItem.muted(
            media: ShadItemMedia.icon(child: Icon(LucideIcons.user)),
            child: ShadItemTitle(child: Text('Custom title')),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ShadItemMedia)), const Size(48, 48));
      expect(
        DefaultTextStyle.of(
          tester.element(find.text('Custom title')),
        ).style.fontSize,
        20,
      );
    });

    testWidgets('raw picks the theme of the given variant', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem.raw(
            variant: ShadItemVariant.muted,
            title: Text('Title'),
          ),
        ),
      );

      expect(
        itemDecorator(tester).decoration!.color,
        themeOf(tester).colorScheme.muted.withValues(alpha: .5),
      );
    });

    testWidgets('theme padding and gap override the size defaults', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          theme: ShadThemeData(
            colorScheme: const ShadSlateColorScheme.light(),
            primaryItemTheme: const ShadItemTheme(
              padding: EdgeInsets.all(4),
              gap: 2,
            ),
          ),
          const ShadItem(
            media: SizedBox.square(dimension: 20, key: ValueKey('media')),
            title: Text('Title'),
          ),
        ),
      );

      final item = tester.getTopLeft(find.byType(ShadItem));
      final media = tester.getRect(find.byKey(const ValueKey('media')));
      final title = tester.getTopLeft(find.byType(ShadItemContent));
      expect(media.left - item.dx, 5);
      expect(title.dx - media.right, 2);
    });

    testWidgets('building blocks rebuild when the item theme changes', (
      tester,
    ) async {
      late StateSetter setState;
      var fontSize = 12.0;
      await tester.pumpWidget(
        createTestWidget(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return ShadItem(
                titleStyle: TextStyle(fontSize: fontSize),
                child: const ShadItemTitle(child: Text('Custom title')),
              );
            },
          ),
        ),
      );

      double titleFontSize() => DefaultTextStyle.of(
        tester.element(find.text('Custom title')),
      ).style.fontSize!;

      expect(titleFontSize(), 12);

      setState(() => fontSize = 20);
      await tester.pump();
      expect(titleFontSize(), 20);
    });

    testWidgets('is not interactive without onPressed', (tester) async {
      await tester.pumpWidget(
        createTestWidget(const ShadItem(title: Text('Title'))),
      );

      expect(
        find.descendant(
          of: find.byType(ShadItem),
          matching: find.byType(ShadGestureDetector),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(ShadItem),
          matching: find.byType(Focus),
        ),
        findsNothing,
      );
      expect(buttonSemantics, findsNothing);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            onPressed: () => pressed++,
            title: const Text('Title'),
          ),
        ),
      );

      await tester.tap(find.byType(ShadItem));
      await tester.pump();
      expect(pressed, 1);
    });

    testWidgets('uses the hover background when hovered', (tester) async {
      final hovers = <bool>[];
      final statesController = ShadStatesController();
      addTearDown(statesController.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            onPressed: () {},
            onHoverChange: hovers.add,
            statesController: statesController,
            title: const Text('Title'),
          ),
        ),
      );

      expect(itemDecorator(tester).decoration!.color, isNull);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.byType(ShadItem)));
      await tester.pumpAndSettle();

      expect(
        itemDecorator(tester).decoration!.color,
        themeOf(tester).colorScheme.accent.withValues(alpha: .5),
      );
      expect(statesController.value, contains(ShadState.hovered));
      expect(hovers, [true]);

      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(itemDecorator(tester).decoration!.color, isNull);
      expect(hovers, [true, false]);
    });

    testWidgets('activates with Enter and Space when focused', (tester) async {
      var pressed = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            focusNode: focusNode,
            onPressed: () => pressed++,
            title: const Text('Title'),
          ),
        ),
      );

      focusNode.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, 2);
    });

    testWidgets('reports focus changes to the decorator and onFocusChange', (
      tester,
    ) async {
      final focusChanges = <bool>[];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            focusNode: focusNode,
            onFocusChange: focusChanges.add,
            onPressed: () {},
            title: const Text('Title'),
          ),
        ),
      );

      expect(itemDecorator(tester).focused, isFalse);

      focusNode.requestFocus();
      await tester.pump();

      expect(itemDecorator(tester).focused, isTrue);
      expect(focusChanges, [true]);
    });

    for (final disableSecondaryBorder in [false, true]) {
      testWidgets(
        'paints a ring colored border without layout shift when focused '
        '(disableSecondaryBorder: $disableSecondaryBorder)',
        (tester) async {
          final focusNode = FocusNode();
          addTearDown(focusNode.dispose);
          await tester.pumpWidget(
            createTestWidget(
              theme: ShadThemeData(
                colorScheme: const ShadSlateColorScheme.light(),
                disableSecondaryBorder: disableSecondaryBorder,
              ),
              ShadItem.outline(
                focusNode: focusNode,
                onPressed: () {},
                title: const Text('Title'),
              ),
            ),
          );

          Border paintedBorder() {
            final container = tester.widget<Container>(
              find
                  .descendant(
                    of: find.byType(ShadDecorator),
                    matching: find.byType(Container),
                  )
                  .first,
            );
            return (container.decoration! as BoxDecoration).border! as Border;
          }

          final titleBefore = tester.getTopLeft(find.text('Title'));
          final colorScheme = themeOf(tester).colorScheme;
          expect(paintedBorder().top.color, colorScheme.border);

          focusNode.requestFocus();
          await tester.pump();

          expect(paintedBorder().top.color, colorScheme.ring);
          expect(paintedBorder().top.width, disableSecondaryBorder ? 2 : 1);
          expect(tester.getTopLeft(find.text('Title')), titleBefore);
        },
      );
    }

    testWidgets('clears the hover state when it stops being pressable', (
      tester,
    ) async {
      final statesController = ShadStatesController();
      addTearDown(statesController.dispose);

      Widget build({required bool pressable}) => createTestWidget(
        ShadItem(
          statesController: statesController,
          onPressed: pressable ? () {} : null,
          title: const Text('Title'),
        ),
      );

      await tester.pumpWidget(build(pressable: true));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.byType(ShadItem)));
      await tester.pumpAndSettle();
      expect(statesController.value, contains(ShadState.hovered));

      await tester.pumpWidget(build(pressable: false));
      expect(statesController.value, isNot(contains(ShadState.hovered)));

      await gesture.moveTo(Offset.zero);
      await tester.pumpWidget(build(pressable: true));
      expect(itemDecorator(tester).decoration!.color, isNull);
    });

    testWidgets('uses the click cursor when pressable', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(onPressed: () {}, title: const Text('Title')),
        ),
      );

      expect(
        tester
            .widget<ShadGestureDetector>(
              find.descendant(
                of: find.byType(ShadItem),
                matching: find.byType(ShadGestureDetector),
              ),
            )
            .cursor,
        SystemMouseCursors.click,
      );
    });

    testWidgets(
      'paints the focus ring only for its own focus, not a focused action',
      (tester) async {
        final itemNode = FocusNode();
        final buttonNode = FocusNode();
        addTearDown(itemNode.dispose);
        addTearDown(buttonNode.dispose);
        final focusChanges = <bool>[];
        await tester.pumpWidget(
          createTestWidget(
            ShadItem(
              focusNode: itemNode,
              onFocusChange: focusChanges.add,
              onPressed: () {},
              title: const Text('Title'),
              actions: ShadButton(
                focusNode: buttonNode,
                onPressed: () {},
                child: const Text('Action'),
              ),
            ),
          ),
        );

        buttonNode.requestFocus();
        await tester.pump();
        expect(itemDecorator(tester).focused, isFalse);
        expect(focusChanges, isEmpty);

        itemNode.requestFocus();
        await tester.pump();
        expect(itemDecorator(tester).focused, isTrue);
        expect(focusChanges, [true]);

        buttonNode.requestFocus();
        await tester.pump();
        expect(itemDecorator(tester).focused, isFalse);
        expect(focusChanges, [true, false]);
      },
    );

    testWidgets('paints the focus ring when it already has the focus', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        createTestWidget(Focus(focusNode: focusNode, child: const SizedBox())),
      );
      focusNode.requestFocus();
      await tester.pump();

      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            focusNode: focusNode,
            onPressed: () {},
            title: const Text('Title'),
          ),
        ),
      );
      expect(focusNode.hasPrimaryFocus, isTrue);
      expect(itemDecorator(tester).focused, isTrue);
    });

    // https://github.com/nank1ro/flutter-shadcn-ui/issues/731
    testWidgets('removing the external statesController does not throw', (
      tester,
    ) async {
      final controller = ShadStatesController();
      addTearDown(controller.dispose);

      Widget build(ShadStatesController? statesController) => createTestWidget(
        ShadItem(
          statesController: statesController,
          onPressed: () {},
          title: const Text('Title'),
        ),
      );

      await tester.pumpWidget(build(controller));
      await tester.pumpWidget(build(null));
      expect(tester.takeException(), isNull);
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

      Widget build(
        ShadStatesController? statesController, {
        bool enabled = true,
      }) => createTestWidget(
        ShadItem(
          statesController: statesController,
          focusNode: focusNode,
          enabled: enabled,
          onPressed: () {},
          title: const Text('Title'),
        ),
      );

      await tester.pumpWidget(build(null));
      focusNode.requestFocus();
      await tester.pump();

      await tester.pumpWidget(build(a));
      expect(a.value, {ShadState.focused});

      await tester.pumpWidget(build(b));
      expect(b.value, {ShadState.focused});
      expect(itemDecorator(tester).focused, isTrue);

      await tester.pumpWidget(build(a, enabled: false));
      expect(a.value, contains(ShadState.disabled));
    });

    testWidgets('the focused state follows a swapped focusNode', (
      tester,
    ) async {
      final focusChanges = <bool>[];
      final a = FocusNode();
      final b = FocusNode();
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      Widget build(FocusNode? focusNode) => createTestWidget(
        ShadItem(
          focusNode: focusNode,
          onFocusChange: focusChanges.add,
          onPressed: () {},
          title: const Text('Title'),
        ),
      );

      // Internal to external.
      await tester.pumpWidget(build(null));
      await tester.pumpWidget(build(a));
      a.requestFocus();
      await tester.pump();
      expect(itemDecorator(tester).focused, isTrue);
      expect(focusChanges, [true]);

      // External to another external: the new node is not focused.
      await tester.pumpWidget(build(b));
      await tester.pump();
      expect(b.hasFocus, isFalse);
      expect(itemDecorator(tester).focused, isFalse);
      // ignore: invalid_use_of_protected_member
      expect(a.hasListeners, isFalse);

      b.requestFocus();
      await tester.pump();
      expect(itemDecorator(tester).focused, isTrue);

      // External to internal.
      await tester.pumpWidget(build(null));
      await tester.pump();
      expect(itemDecorator(tester).focused, isFalse);
      // ignore: invalid_use_of_protected_member
      expect(b.hasListeners, isFalse);
    });

    testWidgets('does not notify a listener above the item during build', (
      tester,
    ) async {
      final states = ShadStatesController();
      final a = FocusNode();
      final b = FocusNode();
      addTearDown(states.dispose);
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      ShadStatesController? statesController;
      var focusNode = a;
      var enabled = false;
      VoidCallback? onPressed = () {};
      late StateSetter rebuildItem;

      await tester.pumpWidget(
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
                rebuildItem = setState;
                return ShadItem(
                  statesController: statesController,
                  focusNode: focusNode,
                  enabled: enabled,
                  onPressed: onPressed,
                  title: const Text('Title'),
                );
              },
            ),
          ),
        ),
      );

      // Swapped statesController.
      rebuildItem(() => statesController = states);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(states.value, {ShadState.disabled});
      await tester.pump();
      expect(find.text('disabled'), findsOneWidget);

      // Toggled enabled.
      rebuildItem(() => enabled = true);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(find.text('disabled'), findsNothing);

      // Swapped focusNode.
      a.requestFocus();
      await tester.pump();
      await tester.pump();
      expect(find.text('focused'), findsOneWidget);
      rebuildItem(() => focusNode = b);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(itemDecorator(tester).focused, isFalse);
      await tester.pump();
      expect(find.text('focused'), findsNothing);

      // Removed onPressed.
      states.update(ShadState.hovered, true);
      await tester.pump();
      expect(find.text('hovered'), findsOneWidget);
      rebuildItem(() => onPressed = null);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(find.text('hovered'), findsNothing);
    });

    testWidgets('places actions without media and content at the start', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            actions: SizedBox(width: 50, height: 20, key: ValueKey('actions')),
          ),
        ),
      );

      final item = tester.getRect(find.byType(ShadItem));
      final actions = tester.getRect(find.byKey(const ValueKey('actions')));
      // 16 padding + 1 border
      expect(actions.left, item.left + 17);
      expect(item.height, 20 + 2 * 17);
    });

    testWidgets('ignores Enter and Space bubbling from a focused action', (
      tester,
    ) async {
      var pressed = 0;
      final actionNode = FocusNode();
      addTearDown(actionNode.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            onPressed: () => pressed++,
            title: const Text('Title'),
            actions: Focus(focusNode: actionNode, child: const Text('Action')),
          ),
        ),
      );

      actionNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, 0);
    });

    testWidgets('lets ancestors handle keys that a focused action ignores', (
      tester,
    ) async {
      var ancestor = 0;
      var pressed = 0;
      final actionNode = FocusNode();
      addTearDown(actionNode.dispose);
      await tester.pumpWidget(
        createTestWidget(
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter): () => ancestor++,
            },
            child: ShadItem(
              onPressed: () => pressed++,
              title: const Text('Title'),
              actions: Focus(
                focusNode: actionNode,
                child: const Text('Action'),
              ),
            ),
          ),
        ),
      );

      actionNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, 0);
      expect(ancestor, 1);
    });

    testWidgets('excludes its actions from focus when disabled', (
      tester,
    ) async {
      final buttonNode = FocusNode();
      addTearDown(buttonNode.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            enabled: false,
            onPressed: () {},
            title: const Text('Title'),
            actions: ShadButton(
              focusNode: buttonNode,
              onPressed: () {},
              child: const Text('Action'),
            ),
          ),
        ),
      );

      buttonNode.requestFocus();
      await tester.pump();
      expect(buttonNode.hasFocus, isFalse);
    });

    testWidgets('has link semantics and activates with Enter only', (
      tester,
    ) async {
      var pressed = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            link: true,
            focusNode: focusNode,
            onPressed: () => pressed++,
            title: const Text('Title'),
          ),
        ),
      );

      expect(buttonSemantics, findsNothing);
      expect(
        find.descendant(
          of: find.byType(ShadItem),
          matching: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.link == true,
          ),
        ),
        findsOneWidget,
      );

      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, 1);
    });

    testWidgets('moves the actions below the content when they do not fit', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 160,
              child: ShadItem.outline(
                title: Text('Title'),
                description: Text('Short text'),
                actions: ShadButton(child: Text('Action')),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final item = tester.getRect(find.byType(ShadItem));
      final content = tester.getRect(find.byType(ShadItemContent));
      final actions = tester.getRect(find.byType(ShadButton));
      expect(item.width, 160);
      expect(actions.top, content.bottom + 16);
      expect(actions.left, content.left);
    });

    testWidgets(
      'keeps the actions at the end and vertically centered when they fit',
      (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            const ShadItem(
              title: Text('Title'),
              actions: SizedBox.square(
                dimension: 50,
                key: ValueKey('actions'),
              ),
            ),
          ),
        );

        final item = tester.getRect(find.byType(ShadItem));
        final content = tester.getRect(find.byType(ShadItemContent));
        final actions = tester.getRect(find.byKey(const ValueKey('actions')));
        // 16 padding + 1 border
        expect(actions.right, item.right - 17);
        expect(actions.center.dy, content.center.dy);
        expect(content.right, actions.left - 16);
      },
    );

    testWidgets('supports intrinsic sizing', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ShadItem(
                    title: Text('Title'),
                    description: Text('Description'),
                    actions: ShadButton(child: Text('Action')),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(ShadItem)).height,
        tester.getSize(find.byType(IntrinsicHeight)).height,
      );
    });

    testWidgets('supports content without intrinsics next to actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            actions: const SizedBox(
              width: 50,
              height: 20,
              key: ValueKey('actions'),
            ),
            child: LayoutBuilder(builder: (context, _) => const Text('Title')),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final item = tester.getRect(find.byType(ShadItem));
      final actions = tester.getRect(find.byKey(const ValueKey('actions')));
      // The actions stay at the end of the line.
      expect(actions.right, item.right - 17);
      expect(tester.getCenter(find.text('Title')).dy, actions.center.dy);
    });

    testWidgets(
      'keeps the title min-content width next to content without intrinsics',
      (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 140,
                child: ShadItem(
                  title: const Text('Title'),
                  actions: const SizedBox(
                    width: 50,
                    height: 20,
                    key: ValueKey('actions'),
                  ),
                  child: LayoutBuilder(builder: (context, _) => const Text('')),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final title = tester.getRect(find.text('Title'));
        final actions = tester.getRect(find.byKey(const ValueKey('actions')));
        // "Title" doesn't fit next to the actions, so they wrap below it.
        expect(title.width, greaterThan(0));
        expect(actions.top, greaterThan(title.bottom));
      },
    );

    testWidgets('wraps the lines from the right in RTL', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          textDirection: TextDirection.rtl,
          const Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              width: 100,
              child: ShadItem(
                media: SizedBox.square(dimension: 32, key: ValueKey('media')),
                title: Text('Title'),
                actions: SizedBox(
                  width: 50,
                  height: 20,
                  key: ValueKey('actions'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final item = tester.getRect(find.byType(ShadItem));
      final media = tester.getRect(find.byKey(const ValueKey('media')));
      final content = tester.getRect(find.byType(ShadItemContent));
      final actions = tester.getRect(find.byKey(const ValueKey('actions')));
      // 16 padding + 1 border
      expect(media.right, item.right - 17);
      expect(content.top, media.bottom + 16);
      expect(content.width, 100 - 2 * 17);
      expect(actions.top, content.bottom + 16);
      expect(actions.right, item.right - 17);
    });

    testWidgets('reports the height of wrapping actions in intrinsic sizing', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 160,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ShadItem(
                        title: Text('Title'),
                        actions: Text(
                          'An action label long enough to wrap',
                          key: ValueKey('actions'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final item = tester.getRect(find.byType(ShadItem));
      final actions = tester.getRect(find.byKey(const ValueKey('actions')));
      expect(actions.width, lessThanOrEqualTo(126));
      // 16 padding + 1 border
      expect(item.bottom, actions.bottom + 17);
    });

    testWidgets('supports dry baseline in an intrinsic baseline row', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [Expanded(child: ShadItem(title: Text('Title')))],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('matches layout in intrinsic height with expanding actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: IntrinsicHeight(
                child: ShadItem(
                  title: Text('Title'),
                  actions: Row(children: [Text('Action')]),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final item = tester.getRect(find.byType(ShadItem));
      final action = tester.getRect(find.text('Action'));
      // The expanding actions take a line of their own below the title.
      expect(
        action.top,
        greaterThan(tester.getRect(find.text('Title')).bottom),
      );
      // 16 padding + 1 border
      expect(item.bottom, action.bottom + 17);
    });

    testWidgets('dry layout and dry baseline match the real layout', (
      tester,
    ) async {
      // Makes the framework assert that every render object's dry layout and
      // dry baseline match its real size and baseline.
      // The flag must be reset before the test ends, not in a tear down.
      debugCheckIntrinsicSizes = true;
      try {
        for (final textDirection in TextDirection.values) {
          for (final width in [400.0, 200.0]) {
            await tester.pumpWidget(
              createTestWidget(
                textDirection: textDirection,
                Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: const IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('L'),
                          Expanded(
                            child: ShadItem(
                              media: ShadItemMedia.icon(
                                child: Icon(LucideIcons.user),
                              ),
                              title: Text('Title'),
                              description: Text('Description'),
                              actions: ShadButton(child: Text('Action')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull);
          }
        }
      } finally {
        debugCheckIntrinsicSizes = false;
      }
    });

    testWidgets('places the actions right after the media without content', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            media: SizedBox.square(dimension: 20, key: ValueKey('media')),
            actions: SizedBox.square(dimension: 20, key: ValueKey('actions')),
          ),
        ),
      );

      final media = tester.getRect(find.byKey(const ValueKey('media')));
      final actions = tester.getRect(find.byKey(const ValueKey('actions')));
      expect(actions.left, media.right + 16);
      expect(actions.top, media.top);
    });

    testWidgets('moves the content below the media when it does not fit', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              child: ShadItem(
                media: SizedBox.square(dimension: 32, key: ValueKey('media')),
                title: Text('Title'),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final item = tester.getRect(find.byType(ShadItem));
      final media = tester.getRect(find.byKey(const ValueKey('media')));
      final content = tester.getRect(find.byType(ShadItemContent));
      expect(content.left, item.left + 17);
      expect(content.width, 100 - 2 * 17);
      expect(content.top, media.bottom + 16);
    });

    testWidgets('aligns its baseline with neighbouring text', (tester) async {
      // Same metrics as the title, so equal baselines mean equal tops.
      const style = TextStyle(fontSize: 14, height: 1.375);
      await tester.pumpWidget(
        createTestWidget(
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Label', style: style),
              Expanded(
                child: ShadItem(
                  titleStyle: style,
                  title: Text('Title'),
                  actions: SizedBox.square(dimension: 60),
                ),
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.text('Title')).dy,
        tester.getTopLeft(find.text('Label')).dy,
      );
    });

    testWidgets('does not add a gap for an empty middle row', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(
            header: SizedBox(height: 10, key: ValueKey('header')),
            footer: SizedBox(height: 10, key: ValueKey('footer')),
          ),
        ),
      );

      final header = tester.getRect(find.byKey(const ValueKey('header')));
      final footer = tester.getRect(find.byKey(const ValueKey('footer')));
      expect(footer.top - header.bottom, 16);

      await tester.pumpWidget(
        createTestWidget(
          const ShadItem(header: SizedBox(height: 10)),
        ),
      );
      // 10 header + 2 * (16 padding + 1 border)
      expect(tester.getSize(find.byType(ShadItem)).height, 44);
    });

    testWidgets('does not call onPressed when disabled', (tester) async {
      var pressed = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(
            enabled: false,
            focusNode: focusNode,
            onPressed: () => pressed++,
            title: const Text('Title'),
          ),
        ),
      );

      await tester.tap(find.byType(ShadItem), warnIfMissed: false);
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(pressed, 0);
      expect(focusNode.hasFocus, isFalse);
      expect(
        tester
            .widget<Opacity>(
              find.descendant(
                of: find.byType(ShadItem),
                matching: find.byType(Opacity),
              ),
            )
            .opacity,
        .5,
      );
    });

    testWidgets('has button semantics when pressable', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadItem(onPressed: () {}, title: const Text('Title')),
        ),
      );

      expect(buttonSemantics, findsOneWidget);
      expect(
        tester.getSemantics(find.text('Title')),
        isSemantics(
          label: 'Title',
          hasTapAction: true,
          isFocusable: true,
        ),
      );
    });

    testWidgets('places the media at the end in RTL', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          textDirection: TextDirection.rtl,
          const ShadItem(
            media: ShadItemMedia.icon(child: Icon(LucideIcons.user)),
            title: Text('Title'),
            actions: Text('Action'),
          ),
        ),
      );

      final media = tester.getCenter(find.byType(ShadItemMedia));
      final title = tester.getCenter(find.text('Title'));
      final action = tester.getCenter(find.text('Action'));
      expect(media.dx, greaterThan(title.dx));
      expect(title.dx, greaterThan(action.dx));
    });

    testWidgets('ShadItem matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem.outline(
            media: ShadItemMedia.icon(
              child: Icon(LucideIcons.badgeCheck),
            ),
            title: Text('Basic Item'),
            description: Text(
              'A simple item with title and description.',
            ),
            actions: ShadButton.outline(
              size: ShadButtonSize.sm,
              child: Text('Action'),
            ),
          ),
        ),
      );

      expect(
        find.byType(ShadItem),
        matchesGoldenFile('goldens/item.png'),
      );
    });

    testWidgets('ShadItem.muted sm matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItem.muted(
            size: ShadItemSize.sm,
            media: Icon(LucideIcons.badgeCheck, size: 20),
            title: Text('Your profile has been verified.'),
            actions: Icon(LucideIcons.chevronRight, size: 16),
          ),
        ),
      );

      expect(
        find.byType(ShadItem),
        matchesGoldenFile('goldens/item_muted_sm.png'),
      );
    });
  });

  group('ShadItemMedia', () {
    testWidgets('icon variant is a 32px muted square with a 16px icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const Align(
            child: ShadItemMedia.icon(child: Icon(LucideIcons.user)),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ShadItemMedia)), const Size(32, 32));
      expect(tester.getSize(find.byIcon(LucideIcons.user)), const Size(16, 16));

      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(ShadItemMedia),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      final colorScheme = ShadTheme.of(
        tester.element(find.byType(ShadItemMedia)),
      ).colorScheme;
      expect(decoration.color, colorScheme.muted);
      expect((decoration.border! as Border).top.color, colorScheme.border);
      expect(
        decoration.borderRadius,
        const BorderRadius.all(Radius.circular(4)),
      );
    });

    testWidgets('image variant is a clipped 40px square covered by the image', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const Align(
            child: ShadItemMedia.image(src: 'assets/test_image.png'),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ShadItemMedia)), const Size(40, 40));
      final image = tester.widget<UniversalImage>(find.byType(UniversalImage));
      expect(image.width, 40);
      expect(image.height, 40);
      expect(image.fit, BoxFit.cover);
      expect(
        find.descendant(
          of: find.byType(ShadItemMedia),
          matching: find.byType(ClipRRect),
        ),
        findsOneWidget,
      );
    });
  });

  group('ShadItemGroup', () {
    testWidgets('stacks full width items with a separator without margin', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadItemGroup(
            children: [
              ShadItem(title: Text('First')),
              ShadItemSeparator(),
              ShadItem(title: Text('Second')),
            ],
          ),
        ),
      );

      final first = tester.getRect(find.byType(ShadItem).first);
      final separator = tester.getRect(find.byType(ShadItemSeparator));
      final second = tester.getRect(find.byType(ShadItem).last);
      expect(first.width, 400);
      expect(second.width, 400);
      expect(separator.height, 1);
      expect(separator.top, first.bottom);
      expect(second.top, separator.bottom);
    });
    testWidgets('reads groupSpacing and textDirection from the theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          theme: ShadThemeData(
            colorScheme: const ShadSlateColorScheme.light(),
            primaryItemTheme: const ShadItemTheme(
              groupSpacing: 8,
              textDirection: TextDirection.rtl,
            ),
          ),
          const ShadItemGroup(
            children: [
              ShadItem(
                media: SizedBox.square(dimension: 20, key: ValueKey('media')),
                title: Text('First'),
              ),
              ShadItem(title: Text('Second')),
            ],
          ),
        ),
      );

      final first = tester.getRect(find.byType(ShadItem).first);
      final second = tester.getRect(find.byType(ShadItem).last);
      expect(second.top - first.bottom, 8);

      final media = tester.getRect(find.byKey(const ValueKey('media')));
      final title = tester.getRect(find.text('First'));
      expect(media.left, greaterThan(title.right));
    });
  });
}
