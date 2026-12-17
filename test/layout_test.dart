import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro/profile/traveler.dart';
import 'package:metro/widgets/metro_overview.dart';
import 'package:metro/widgets/station_callout.dart';

void main() {
  const visible = Rect.fromLTRB(8, 64, 394, 690);
  const bubble = Size(160, 58);
  test('Station popup follows the selected marker and points upward from its base', () {
    final p = placeStationCallout(visible: visible, anchor: const Offset(200, 350), bubble: bubble)!;
    expect(p.above, isTrue);
    expect(p.card.center.dx, 200);
    expect(p.tip, const Offset(200, 332));
  });
  test('Station popup flips below near the top and clamps horizontally', () {
    final p = placeStationCallout(visible: visible, anchor: const Offset(12, 70), bubble: bubble)!;
    expect(p.above, isFalse);
    expect(p.card.left, visible.left);
    expect(p.card.top, greaterThan(70));
    expect(p.tip.dx, 12);
    final right = placeStationCallout(visible: visible, anchor: const Offset(390, 680), bubble: bubble)!;
    expect(right.above, isTrue);
    expect(right.card.right, visible.right);
  });
  test('A marker beside the attribution can still show its popup above it', () {
    final p = placeStationCallout(visible: visible, anchor: const Offset(4, 704), bubble: bubble, anchorBounds: const Rect.fromLTRB(0, 56, 402, 720))!;
    expect(p.above, isTrue);
    expect(p.card.left, visible.left);
    expect(p.card.bottom, lessThanOrEqualTo(visible.bottom));
  });
  test('No popup when selected marker is outside the usable map', () {
    expect(placeStationCallout(visible: visible, anchor: const Offset(200, 730), bubble: bubble), isNull);
  });
  testWidgets('Compact overview fits on a narrow phone and refresh works', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    int refreshed = 0;
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: MetroOverview(
          counts: const [12, 3, 2], unavailable: false,
          onRefresh: () => refreshed++, text: turkish,
        ))),
      ));
      expect(find.text('Akıllı Metro Asistanı'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.byKey(const ValueKey('metro-statistics')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Bildirimleri yenile'));
      await tester.pump();
    }
    expect(refreshed, 2);
  });
}
