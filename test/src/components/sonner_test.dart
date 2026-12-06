import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/src/app.dart';
import 'package:shadcn_ui/src/components/sonner.dart';
import 'package:shadcn_ui/src/components/toast.dart';

void main() {
  group('ShadSonner', () {
    testWidgets('toast grows to fit text that wraps onto several lines', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      const description =
          'This description is long enough to wrap onto several lines '
          'on a phone-width screen, so the toast should grow to fit it.';

      await tester.pumpWidget(
        ShadApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => ShadSonner.of(context).show(
                  const ShadToast(
                    title: Text('Authentication error'),
                    description: Text(description),
                  ),
                ),
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      // The toast is clipped to the height the sonner gives it.
      final visibleRect = tester.getRect(
        find
            .ancestor(
              of: find.byType(ShadToast),
              matching: find.byType(ClipRect),
            )
            .first,
      );
      final descriptionRect = tester.getRect(find.text(description));

      expect(descriptionRect.bottom, lessThanOrEqualTo(visibleRect.bottom));
    });
  });
}
