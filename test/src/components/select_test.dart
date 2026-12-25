import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  // Helper method to create a test widget wrapped in ShadApp and Scaffold
  Widget createTestWidget(Widget child) {
    return ShadApp(home: Scaffold(body: child));
  }

  group('ShadSelect', () {
    testWidgets('ShadSelect matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadSelect<String>(
            placeholder: const Text('Select a fruit'),
            options: [
              const Padding(
                padding: EdgeInsets.fromLTRB(32, 6, 6, 6),
                child: Text(
                  'Fruits',
                ),
              ),
              ...['apple', 'banana', 'watermelon'].map(
                (fruit) => ShadOption(
                  value: fruit,
                  child: Text(fruit),
                ),
              ),
            ],
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ),
      );

      expect(
        find.byType(ShadSelect<String>),
        matchesGoldenFile('goldens/select.png'),
      );
    });

    // Regression: the scroll-to-top/bottom buttons start animateToTop/
    // animateToBottom on hover, but each opens with a 200ms delay and then
    // awaits a scroll step per loop iteration. If the overlay (and its scroll
    // view) is torn down in between — the popover closing mid-animation — the
    // ScrollController has no attached position, so reading `.offset` /
    // `.position` threw `StateError('Bad state: No element')` out of the async
    // loop, unguarded (unlike the scroll listener, which checks `hasClients`).
    // https://github.com/nank1ro/flutter-shadcn-ui/issues/686
    Future<void> pumpSelect(WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadSelect<String>(
            placeholder: const Text('Select a fruit'),
            options: [
              'apple',
              'banana',
              'watermelon',
            ].map((f) => ShadOption(value: f, child: Text(f))).toList(),
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ),
      );
    }

    testWidgets(
      'animateToTop is safe when the scroll view is detached (#686)',
      (tester) async {
        await pumpSelect(tester);
        final state = tester.state<ShadSelectState<String>>(
          find.byType(ShadSelect<String>),
        );
        // Popover never opened -> controller has no attached position, exactly
        // like the state left behind when the popover closes mid-animation.
        expect(state.scrollController.hasClients, isFalse);

        state.shouldAnimateToTop = true;
        unawaited(state.animateToTop());
        await tester.pump(const Duration(milliseconds: 250));

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'animateToBottom is safe when the scroll view is detached (#686)',
      (tester) async {
        await pumpSelect(tester);
        final state = tester.state<ShadSelectState<String>>(
          find.byType(ShadSelect<String>),
        );
        expect(state.scrollController.hasClients, isFalse);

        state.shouldAnimateToBottom = true;
        unawaited(state.animateToBottom());
        await tester.pump(const Duration(milliseconds: 250));

        expect(tester.takeException(), isNull);
      },
    );
  });

  group('ShadSelectMultipleFormField', () {
    /// Returns an iterable of [ShadOption] widgets for the given [fruits].
    Iterable<Widget> fruitOptions(List<String> fruits) {
      return fruits.map((f) => ShadOption<String>(value: f, child: Text(f)));
    }

    testWidgets('onChanged fires on the first selection', (tester) async {
      final changes = <Set<String>?>[];

      await tester.pumpWidget(
        createTestWidget(
          ShadSelectMultipleFormField<String>(
            onChanged: changes.add,
            placeholder: const Text('Select fruits'),
            selectedOptionsBuilder: (context, values) =>
                Text(values.join(', ')),
            options: fruitOptions(['apple', 'banana', 'cherry']),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final selectState = tester.state<ShadSelectState<String>>(
        find.byType(ShadSelect<String>),
      );

      selectState.select('apple');
      await tester.pumpAndSettle();

      expect(changes, hasLength(1));
      expect(changes.last, {'apple'});
    });

    testWidgets(
      'onChanged fires on every subsequent selection (regression)',
      (tester) async {
        final changes = <Set<String>?>[];

        await tester.pumpWidget(
          createTestWidget(
            ShadSelectMultipleFormField<String>(
              onChanged: changes.add,
              placeholder: const Text('Select fruits'),
              selectedOptionsBuilder: (context, values) =>
                  Text(values.join(', ')),
              options: fruitOptions(['apple', 'banana', 'cherry']),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final selectState = tester.state<ShadSelectState<String>>(
          find.byType(ShadSelect<String>),
        );

        selectState.select('apple');
        await tester.pumpAndSettle();
        expect(changes, hasLength(1));
        expect(changes.last, {'apple'});

        // Before the fix this second call was silently ignored because
        // controller.value and form-field value pointed to the same Set.
        selectState.select('banana');
        await tester.pumpAndSettle();
        expect(changes, hasLength(2));
        expect(changes.last, {'apple', 'banana'});

        selectState.select('cherry');
        await tester.pumpAndSettle();
        expect(changes, hasLength(3));
        expect(changes.last, {'apple', 'banana', 'cherry'});
      },
    );

    testWidgets('onChanged fires correctly when deselecting', (tester) async {
      final changes = <Set<String>?>[];

      await tester.pumpWidget(
        createTestWidget(
          ShadSelectMultipleFormField<String>(
            onChanged: changes.add,
            placeholder: const Text('Select fruits'),
            selectedOptionsBuilder: (context, values) =>
                Text(values.join(', ')),
            options: fruitOptions(['apple', 'banana']),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final selectState = tester.state<ShadSelectState<String>>(
        find.byType(ShadSelect<String>),
      );

      selectState.select('apple');
      await tester.pumpAndSettle();
      expect(changes.last, {'apple'});

      selectState.select('banana');
      await tester.pumpAndSettle();
      expect(changes.last, {'apple', 'banana'});

      // Deselect apple.
      selectState.select('apple');
      await tester.pumpAndSettle();
      expect(changes, hasLength(3));
      expect(changes.last, {'banana'});
    });

    testWidgets(
      'form value reflects every selection',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();

        await tester.pumpWidget(
          createTestWidget(
            ShadForm(
              key: formKey,
              child: ShadSelectMultipleFormField<String>(
                id: 'fruits',
                placeholder: const Text('Select fruits'),
                selectedOptionsBuilder: (context, values) =>
                    Text(values.join(', ')),
                options: fruitOptions(['apple', 'banana', 'cherry']),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final selectState = tester.state<ShadSelectState<String>>(
          find.byType(ShadSelect<String>),
        );

        selectState.select('apple');
        await tester.pumpAndSettle();
        expect(formKey.currentState!.value['fruits'], {'apple'});

        selectState.select('banana');
        await tester.pumpAndSettle();
        expect(formKey.currentState!.value['fruits'], {'apple', 'banana'});
      },
    );
  });

  // https://github.com/nank1ro/flutter-shadcn-ui/issues/734
  group('ShadSelect initialValue and controller', () {
    const options = <Widget>[
      ShadOption(value: 'a', child: Text('a')),
      ShadOption(value: 'b', child: Text('b')),
      ShadOption(value: 'c', child: Text('c')),
    ];

    Widget single({
      required String? initialValue,
      ShadSelectController<String>? controller,
    }) {
      return createTestWidget(
        ShadSelect<String>(
          controller: controller,
          initialValue: initialValue,
          placeholder: const Text('Select'),
          selectedOptionBuilder: (context, value) => Text(value),
          options: options,
        ),
      );
    }

    Widget multiple({
      required Set<String> initialValues,
      ShadSelectController<String>? controller,
    }) {
      return createTestWidget(
        ShadSelect<String>.multiple(
          controller: controller,
          initialValues: initialValues,
          placeholder: const Text('Select'),
          selectedOptionsBuilder: (context, values) => Text(values.join(',')),
          options: options,
        ),
      );
    }

    ShadSelectController<String> internalSelect(WidgetTester tester) {
      return tester
          .state<ShadSelectState<String>>(find.byType(ShadSelect<String>))
          .controller;
    }

    testWidgets(
      'external controller is not overwritten when initialValue changes',
      (tester) async {
        final controller = ShadSelectController<String>(initialValue: {'b'});

        await tester.pumpWidget(
          single(initialValue: 'a', controller: controller),
        );
        expect(controller.value, {'b'});

        await tester.pumpWidget(
          single(initialValue: 'c', controller: controller),
        );
        expect(controller.value, {'b'});

        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      },
    );

    testWidgets('initialValue updates the internal controller', (tester) async {
      await tester.pumpWidget(single(initialValue: 'a'));
      expect(internalSelect(tester).value, {'a'});

      await tester.pumpWidget(single(initialValue: 'c'));
      expect(internalSelect(tester).value, {'c'});
    });

    testWidgets(
      'external controller is not overwritten when initialValues changes',
      (tester) async {
        final controller = ShadSelectController<String>(initialValue: {'b'});

        await tester.pumpWidget(
          multiple(initialValues: {'a'}, controller: controller),
        );
        expect(controller.value, {'b'});

        await tester.pumpWidget(
          multiple(initialValues: {'c'}, controller: controller),
        );
        expect(controller.value, {'b'});

        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      },
    );

    testWidgets('initialValues updates the internal controller', (
      tester,
    ) async {
      await tester.pumpWidget(multiple(initialValues: {'a'}));
      expect(internalSelect(tester).value, {'a'});

      await tester.pumpWidget(multiple(initialValues: {'c'}));
      expect(internalSelect(tester).value, {'c'});
    });

    testWidgets(
      'form field external controller is not overwritten by initialValue',
      (tester) async {
        final controller = ShadSelectController<String>(initialValue: {'b'});

        Widget field(String? initialValue) {
          return createTestWidget(
            ShadSelectFormField<String>(
              controller: controller,
              initialValue: initialValue,
              placeholder: const Text('Select'),
              selectedOptionBuilder: (context, value) => Text(value),
              options: options,
            ),
          );
        }

        await tester.pumpWidget(field('a'));
        expect(controller.value, {'b'});

        await tester.pumpWidget(field('c'));
        expect(controller.value, {'b'});

        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      },
    );

    testWidgets('form field initialValue updates the internal controller', (
      tester,
    ) async {
      Widget field(String? initialValue) {
        return createTestWidget(
          ShadSelectFormField<String>(
            initialValue: initialValue,
            placeholder: const Text('Select'),
            selectedOptionBuilder: (context, value) => Text(value),
            options: options,
          ),
        );
      }

      await tester.pumpWidget(field('a'));

      ShadSelectController<String> internal() {
        return tester
            .state<ShadFormBuilderSelectState<String>>(
              find.byType(ShadSelectFormField<String>),
            )
            .controller;
      }

      expect(internal().value, {'a'});

      await tester.pumpWidget(field('c'));
      expect(internal().value, {'c'});
    });

    testWidgets(
      'form field initialValue on rebuild updates the form value',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();

        Widget field(String? initialValue) {
          return createTestWidget(
            ShadForm(
              key: formKey,
              child: ShadSelectFormField<String>(
                id: 'fruit',
                initialValue: initialValue,
                placeholder: const Text('Select'),
                selectedOptionBuilder: (context, value) => Text(value),
                options: options,
              ),
            ),
          );
        }

        await tester.pumpWidget(field('a'));
        expect(formKey.currentState!.value['fruit'], 'a');
        expect(find.text('a'), findsOneWidget);

        await tester.pumpWidget(field('c'));
        expect(formKey.currentState!.value['fruit'], 'c');
        expect(find.text('c'), findsOneWidget);
        expect(find.text('a'), findsNothing);
      },
    );

    testWidgets('form field ignores a null initialValue on update', (
      tester,
    ) async {
      final formKey = GlobalKey<ShadFormState>();

      // No placeholder: clearing the selection would throw
      // "placeholder must not be null when value is null".
      Widget field(String? initial) {
        return createTestWidget(
          ShadForm(
            key: formKey,
            initialValue: const {'s': 'b'},
            child: ShadSelectFormField<String>(
              id: 's',
              initialValue: initial,
              options: options,
              selectedOptionBuilder: (context, value) =>
                  Text('selected:$value'),
            ),
          ),
        );
      }

      await tester.pumpWidget(field('a'));
      expect(tester.takeException(), isNull);
      expect(formKey.currentState!.value['s'], 'a');
      expect(find.text('selected:a'), findsOneWidget);

      await tester.pumpWidget(field(null));
      expect(tester.takeException(), isNull);

      final state = tester.state<ShadFormBuilderSelectState<String>>(
        find.byType(ShadSelectFormField<String>),
      );
      expect(state.controller.value, {'a'});
      expect(state.value, 'a');
      expect(formKey.currentState!.value['s'], 'a');
      expect(find.text('selected:a'), findsOneWidget);
    });

    testWidgets('form field shows the form value after its id changes', (
      tester,
    ) async {
      final formKey = GlobalKey<ShadFormState>();
      var id = 'first';

      Widget field() {
        return createTestWidget(
          ShadForm(
            key: formKey,
            initialValue: const {'first': 'a', 'second': 'b'},
            child: ShadSelectFormField<String>(
              id: id,
              options: options,
              selectedOptionBuilder: (context, value) =>
                  Text('selected:$value'),
            ),
          ),
        );
      }

      await tester.pumpWidget(field());
      expect(tester.takeException(), isNull);
      expect(formKey.currentState!.value['first'], 'a');
      expect(find.text('selected:a'), findsOneWidget);

      id = 'second';
      await tester.pumpWidget(field());
      expect(tester.takeException(), isNull);

      final state = tester.state<ShadFormBuilderSelectState<String>>(
        find.byType(ShadSelectFormField<String>),
      );
      expect(state.value, 'b');
      expect(state.controller.value, {'b'});
      expect(formKey.currentState!.value['second'], 'b');
      expect(find.text('selected:b'), findsOneWidget);
      expect(find.text('selected:a'), findsNothing);
    });

    testWidgets(
      'form field id change keeps an external controller selection',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();
        final controller = ShadSelectController<String>(initialValue: {'a'});
        addTearDown(controller.dispose);
        var id = 'first';
        final changes = <String?>[];

        Widget field() {
          return createTestWidget(
            ShadForm(
              key: formKey,
              initialValue: const {'first': 'a', 'second': 'b'},
              child: ShadSelectFormField<String>(
                id: id,
                controller: controller,
                options: options,
                selectedOptionBuilder: (context, value) =>
                    Text('selected:$value'),
                onChanged: changes.add,
              ),
            ),
          );
        }

        await tester.pumpWidget(field());
        expect(tester.takeException(), isNull);
        expect(controller.value, {'a'});
        expect(formKey.currentState!.value['first'], 'a');
        expect(find.text('selected:a'), findsOneWidget);

        id = 'second';
        await tester.pumpWidget(field());
        expect(tester.takeException(), isNull);
        expect(changes, isEmpty);
        expect(controller.value, {'a'});
        expect(formKey.currentState!.value['second'], 'a');
        expect(find.text('selected:a'), findsOneWidget);
        expect(find.text('selected:b'), findsNothing);

        final state = tester.state<ShadFormBuilderSelectState<String>>(
          find.byType(ShadSelectFormField<String>),
        );
        expect(state.value, 'a');
        expect(state.controller, same(controller));
      },
    );

    testWidgets(
      'parent setState inside onChanged does not throw when initialValue '
      'changes',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();
        final fieldKey = GlobalKey();
        late StateSetter parentSetState;
        var initialValue = 'a';
        final changes = <String?>[];

        Widget field() {
          return createTestWidget(
            StatefulBuilder(
              builder: (context, setState) {
                parentSetState = setState;
                return ShadForm(
                  key: formKey,
                  child: ShadSelectFormField<String>(
                    key: fieldKey,
                    id: 'fruit',
                    initialValue: initialValue,
                    placeholder: const Text('Select'),
                    selectedOptionBuilder: (context, value) => Text(value),
                    options: options,
                    onChanged: (value) {
                      changes.add(value);
                      // Would throw "setState() called during build" if
                      // didUpdateWidget invoked onChanged synchronously.
                      parentSetState(() {});
                    },
                  ),
                );
              },
            ),
          );
        }

        await tester.pumpWidget(field());
        expect(tester.takeException(), isNull);
        expect(changes, isEmpty);
        expect(formKey.currentState!.value['fruit'], 'a');

        final stateBefore = tester.state<ShadFormBuilderSelectState<String>>(
          find.byKey(fieldKey),
        );

        initialValue = 'c';
        await tester.pumpWidget(field());

        expect(tester.takeException(), isNull);
        expect(changes, isEmpty);
        expect(formKey.currentState!.value['fruit'], 'c');
        expect(
          tester.state<ShadFormBuilderSelectState<String>>(
            find.byKey(fieldKey),
          ),
          same(stateBefore),
        );
        expect(stateBefore.value, 'c');
        expect(find.text('c'), findsOneWidget);
        expect(find.text('a'), findsNothing);
      },
    );

    testWidgets(
      'form field external controller is not overwritten when initialValue '
      'changes',
      (tester) async {
        final controller = ShadSelectController<String>(initialValue: {'b'});
        final formKey = GlobalKey<ShadFormState>();

        Widget field(String? initialValue) {
          return createTestWidget(
            ShadForm(
              key: formKey,
              child: ShadSelectFormField<String>(
                id: 'fruit',
                controller: controller,
                initialValue: initialValue,
                placeholder: const Text('Select'),
                selectedOptionBuilder: (context, value) => Text(value),
                options: options,
              ),
            ),
          );
        }

        await tester.pumpWidget(field('a'));
        expect(controller.value, {'b'});
        expect(find.text('b'), findsOneWidget);
        expect(formKey.currentState!.value['fruit'], 'b');

        await tester.pumpWidget(field('c'));
        expect(controller.value, {'b'});
        expect(find.text('b'), findsOneWidget);
        expect(find.text('c'), findsNothing);
        expect(formKey.currentState!.value['fruit'], 'b');

        await tester.pumpWidget(field(null));
        expect(controller.value, {'b'});
        expect(find.text('b'), findsOneWidget);
        expect(find.text('Select'), findsNothing);
        expect(formKey.currentState!.value['fruit'], 'b');

        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      },
    );

    // https://github.com/nank1ro/flutter-shadcn-ui/issues/741
    testWidgets(
      'form value comes from the external controller instead of initialValue',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();
        final controller = ShadSelectController<String>(initialValue: {'b'});
        addTearDown(controller.dispose);
        final changes = <String?>[];
        String? saved;

        await tester.pumpWidget(
          createTestWidget(
            ShadForm(
              key: formKey,
              child: ShadSelectFormField<String>(
                id: 's',
                initialValue: 'a',
                controller: controller,
                options: options,
                selectedOptionBuilder: (context, value) =>
                    Text('selected:$value'),
                onChanged: changes.add,
                onSaved: (value) => saved = value,
              ),
            ),
          ),
        );

        expect(find.text('selected:b'), findsOneWidget);
        expect(formKey.currentState!.saveAndValidate(), isTrue);
        expect(formKey.currentState!.value['s'], 'b');
        expect(saved, 'b');
        expect(changes, isEmpty);

        // Selecting the ignored initialValue is a real change.
        controller.value = {'a'};
        await tester.pump();
        expect(find.text('selected:a'), findsOneWidget);
        expect(formKey.currentState!.value['s'], 'a');
        expect(changes, ['a']);
      },
    );

    testWidgets(
      'form value is null when the external controller has no selection',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();
        final controller = ShadSelectController<String>();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          createTestWidget(
            ShadForm(
              key: formKey,
              initialValue: const {'s': 'c'},
              child: ShadSelectFormField<String>(
                id: 's',
                initialValue: 'a',
                controller: controller,
                options: options,
                placeholder: const Text('Select'),
                selectedOptionBuilder: (context, value) =>
                    Text('selected:$value'),
              ),
            ),
          ),
        );

        expect(find.text('Select'), findsOneWidget);
        expect(formKey.currentState!.value['s'], isNull);
      },
    );

    // {null} is "the null option is selected"; {} is "nothing is selected".
    testWidgets(
      'form field id change keeps a valid null selection when T is nullable',
      (tester) async {
        Widget field(String id) {
          return createTestWidget(
            ShadForm(
              initialValue: const {'first': 'a', 'second': null},
              child: ShadSelectFormField<String?>(
                id: id,
                options: const [
                  ShadOption<String?>(value: null, child: Text('None')),
                  ShadOption<String?>(value: 'a', child: Text('A')),
                ],
                selectedOptionBuilder: (_, v) => Text(v ?? 'None'),
              ),
            ),
          );
        }

        await tester.pumpWidget(field('first'));
        await tester.pumpWidget(field('second'));
        // Without a placeholder, dropping the null option throws
        // "placeholder must not be null when value is null".
        expect(tester.takeException(), isNull);
        expect(find.text('None'), findsOneWidget);
      },
    );

    testWidgets(
      'form field applies a null initialValue when T is nullable',
      (tester) async {
        Widget field(String? initial) {
          return createTestWidget(
            ShadSelectFormField<String?>(
              initialValue: initial,
              options: const [
                ShadOption<String?>(value: null, child: Text('None')),
                ShadOption<String?>(value: 'a', child: Text('A')),
              ],
              selectedOptionBuilder: (_, v) => Text(v ?? 'None'),
            ),
          );
        }

        await tester.pumpWidget(field('a'));
        await tester.pumpWidget(field(null));
        expect(find.text('None'), findsOneWidget);
      },
    );

    // Inside a ShadForm, a null initialValue means "use the form value".
    testWidgets(
      'form field in a ShadForm keeps its value when initialValue becomes '
      'null and T is nullable',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();
        Widget field(String? initial) {
          return createTestWidget(
            ShadForm(
              key: formKey,
              initialValue: const {'s': 'b'},
              child: ShadSelectFormField<String?>(
                id: 's',
                initialValue: initial,
                options: const [
                  ShadOption<String?>(value: null, child: Text('None')),
                  ShadOption<String?>(value: 'a', child: Text('A')),
                  ShadOption<String?>(value: 'b', child: Text('B')),
                ],
                selectedOptionBuilder: (_, v) => Text('selected:$v'),
              ),
            ),
          );
        }

        await tester.pumpWidget(field('a'));
        await tester.pumpWidget(field(null));
        expect(find.text('selected:a'), findsOneWidget);
        expect(formKey.currentState!.value['s'], 'a');
      },
    );

    testWidgets(
      'form field keeps the new id form value when id and initialValue '
      'change together and T is nullable',
      (tester) async {
        final formKey = GlobalKey<ShadFormState>();
        Widget field(String id, String? initial) {
          return createTestWidget(
            ShadForm(
              key: formKey,
              initialValue: const {'second': 'b'},
              child: ShadSelectFormField<String?>(
                id: id,
                initialValue: initial,
                options: const [
                  ShadOption<String?>(value: null, child: Text('None')),
                  ShadOption<String?>(value: 'a', child: Text('A')),
                  ShadOption<String?>(value: 'b', child: Text('B')),
                ],
                selectedOptionBuilder: (_, v) => Text('selected:$v'),
              ),
            ),
          );
        }

        await tester.pumpWidget(field('first', 'a'));
        await tester.pumpWidget(field('second', null));
        expect(find.text('selected:b'), findsOneWidget);
        expect(formKey.currentState!.value['second'], 'b');
      },
    );

    testWidgets(
      'form field id change outside a ShadForm keeps a cleared selection '
      'when T is nullable',
      (tester) async {
        final fieldKey = GlobalKey<ShadFormBuilderSelectState<String?>>();
        Widget field(String id) {
          return createTestWidget(
            ShadSelectFormField<String?>(
              key: fieldKey,
              id: id,
              allowDeselection: true,
              placeholder: const Text('Empty'),
              options: const [
                ShadOption<String?>(value: null, child: Text('Null option')),
              ],
              selectedOptionBuilder: (_, v) => Text(v ?? 'None'),
            ),
          );
        }

        await tester.pumpWidget(field('first'));
        // Deselect the null option: {} is "nothing is selected".
        await tester.tap(find.text('None'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Null option'));
        await tester.pumpAndSettle();
        expect(fieldKey.currentState!.controller.value, isEmpty);

        await tester.pumpWidget(field('second'));
        expect(fieldKey.currentState!.controller.value, isEmpty);
        expect(find.text('Empty'), findsOneWidget);
      },
    );
  });
}
