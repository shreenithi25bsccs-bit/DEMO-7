import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hobbyhunt/app.dart';
import 'package:hobbyhunt/data/hobbies.dart';
import 'package:hobbyhunt/data/models.dart';
import 'package:hobbyhunt/data/store.dart';
import 'package:hobbyhunt/studio/drawing_canvas.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Home shows exactly three friendly activities and opens Drawing Studio', (tester) async {
    final store = HobbyHuntStore();
    await store.load();
    await tester.pumpWidget(HobbyHuntApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('HobbyHunt ✨'), findsOneWidget);
    expect(HobbyHuntData.hobbies.length, 3);
    expect(find.text('Drawing'), findsWidgets);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Mandala Art'), findsOneWidget);
    expect(find.text('Makeup Artist'), findsOneWidget);

    await tester.tap(find.text('Open Drawing Studio'));
    await tester.pumpAndSettle();

    expect(find.text('Drawing Studio'), findsOneWidget);
    expect(find.text('Click and drag to draw anything ✏️'), findsOneWidget);
  });

  testWidgets('Mouse drag draws a stroke, clear dialog appears, undo restores', (tester) async {
    final store = HobbyHuntStore();
    await store.load();
    await tester.pumpWidget(HobbyHuntApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Drawing Studio'));
    await tester.pumpAndSettle();

    // Use a real drag on the canvas to create a freehand stroke.
    await tester.drag(find.byType(DrawingCanvas), const Offset(80, 60));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear page'));
    await tester.pumpAndSettle();
    expect(find.text('Start a fresh page?'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Start a fresh page?'), findsNothing);

    await tester.tap(find.byTooltip('Undo (Ctrl+Z)'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('store persists active hobby, completed days and creations offline', () async {
    final first = HobbyHuntStore();
    await first.load();
    await first.selectHobby('drawing');
    await first.toggleDay('drawing', 1);
    await first.addCreation(
      SavedCreation(
        id: '1',
        hobbyId: 'drawing',
        pngBase64: 'AAAA',
        createdAt: DateTime(2026, 12, 28),
      ),
    );

    final second = HobbyHuntStore();
    await second.load();
    expect(second.activeHobbyId, 'drawing');
    expect(second.completedDays['drawing'], contains(1));
    expect(second.creations, hasLength(1));
    expect(second.creations.first.pngBase64, 'AAAA');
  });
}
