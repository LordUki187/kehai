import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:couples_app/ui/core/strings/app_strings.dart';
import 'package:couples_app/ui/core/theme/app_theme.dart';
import 'package:couples_app/ui/features/doodle/doodle_canvas.dart';
import 'package:couples_app/ui/features/doodle/doodle_canvas_dialog.dart';
import 'package:couples_app/ui/features/doodle/doodle_canvas_state.dart';

void main() {
  testWidgets(
    'dragging across the canvas registers a stroke, and undo removes it',
    (tester) async {
      final state = DoodleCanvasState(color: Colors.black, brushWidth: 4);
      addTearDown(state.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(child: DoodleCanvas(state: state)),
          ),
        ),
      );

      expect(state.strokes, isEmpty);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(DoodleCanvas)),
      );
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveBy(const Offset(20, 0));
      await gesture.up();
      await tester.pump();

      expect(state.strokes, hasLength(1));
      expect(state.strokes.single.points.length, greaterThan(1));

      state.undo();
      await tester.pump();

      expect(state.strokes, isEmpty);
    },
  );

  testWidgets(
    'a plain tap (no drag) still registers as a single-point stroke',
    (tester) async {
      final state = DoodleCanvasState(color: Colors.black, brushWidth: 4);
      addTearDown(state.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(child: DoodleCanvas(state: state)),
          ),
        ),
      );

      await tester.tapAt(tester.getCenter(find.byType(DoodleCanvas)));
      await tester.pump();

      expect(state.strokes, hasLength(1));
      expect(state.strokes.single.points, hasLength(1));
    },
  );

  group('drawing tools', () {
    Future<DoodleCanvasState> openDialog(WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showDoodleCanvasDialog(context, onSend: (_) async {}),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      return tester.widget<DoodleCanvas>(find.byType(DoodleCanvas)).state;
    }

    testWidgets('offers twelve named colors and three brush sizes', (
      tester,
    ) async {
      await openDialog(tester);

      const labels = [
        'deep plum',
        'dusty rose',
        'dark rose',
        'lavender',
        'warm red',
        'mint',
        'forest',
        'sky',
        'ocean',
        'peach',
        'golden yellow',
        'paper white',
      ];
      for (final label in labels) {
        expect(find.byKey(Key('doodle-color-$label')), findsOneWidget);
      }
      final firstRowY = tester
          .getTopLeft(find.byKey(const Key('doodle-color-deep plum')))
          .dy;
      final secondRowY = tester
          .getTopLeft(find.byKey(const Key('doodle-color-forest')))
          .dy;
      for (final label in labels.take(6)) {
        expect(
          tester.getTopLeft(find.byKey(Key('doodle-color-$label'))).dy,
          firstRowY,
        );
      }
      expect(secondRowY, greaterThan(firstRowY));
      for (final label in labels.skip(6)) {
        expect(
          tester.getTopLeft(find.byKey(Key('doodle-color-$label'))).dy,
          secondRowY,
        );
      }
      for (final size in const [4, 8, 16]) {
        expect(find.byKey(Key('doodle-brush-$size')), findsOneWidget);
      }
      expect(find.text(AppStrings.doodleBrushSizeLabel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('selected tools apply only to subsequent strokes', (
      tester,
    ) async {
      final state = await openDialog(tester);
      final canvas = find.byType(DoodleCanvas);

      await tester.tapAt(tester.getCenter(canvas));
      await tester.pump();
      expect(state.strokes.single.color, const Color(0xFF362D3B));
      expect(state.strokes.single.width, 4);

      await tester.tap(find.byKey(const Key('doodle-color-ocean')));
      await tester.tap(find.byKey(const Key('doodle-brush-8')));
      await tester.pump();
      await tester.tapAt(tester.getCenter(canvas) + const Offset(40, 40));
      await tester.pump();

      expect(state.strokes, hasLength(2));
      expect(state.strokes.first.color, const Color(0xFF362D3B));
      expect(state.strokes.first.width, 4);
      expect(state.strokes.last.color, const Color(0xFF46749C));
      expect(state.strokes.last.width, 8);

      await tester.tap(find.byKey(const Key('doodle-brush-4')));
      await tester.pump();
      expect(state.brushWidth, 4);
      await tester.tap(find.byKey(const Key('doodle-brush-16')));
      await tester.pump();
      expect(state.brushWidth, 16);
      expect(tester.takeException(), isNull);
    });
  });
}
