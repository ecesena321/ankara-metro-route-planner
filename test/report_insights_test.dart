import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro/core/metro_models.dart';
import 'package:metro/core/report_insights.dart';
import 'package:metro/profile/traveler.dart';
import 'package:metro/widgets/density_selector.dart';
import 'package:metro/widgets/live_crowding_panel.dart';

void main() {
  const a = Station(id: 'a', name: 'A', lines: [MetroLine.m1]);
  const b = Station(id: 'b', name: 'B', lines: [MetroLine.m1]);
  const c = Station(id: 'c', name: 'C', lines: [MetroLine.m2]);
  final now = DateTime.utc(2026, 12, 17, 12);

  ReportObservation vote(String id, String station, String? uid, int age, ReportDensity? level, {String type = 'Yoğunluk'}) =>
    ReportObservation(id: id, stationId: station, type: type, description: '',
      time: now.subtract(Duration(minutes: age)), density: level, userId: uid);

  test('Density parsing does not guess legacy levels', () {
    expect(ReportDensity.parse(1), ReportDensity.low);
    expect(ReportDensity.parse(2), ReportDensity.medium);
    expect(ReportDensity.parse(3), ReportDensity.high);
    for (final value in [null, 0, 4, '3', 2.5]) {
      expect(ReportDensity.parse(value), isNull);
    }
  });

  test('Legacy names resolve only if unambiguous; explicit invalid IDs are rejected', () {
    final stations = {'a': a, 'b': b, 'c': c};
    final old = ReportObservation.decode('old', {'station': 'A', 'type': 'Yoğunluk', 'description': 'Busy'}, now, stations)!;
    expect(old.stationId, 'a');
    expect(old.density, isNull);
    expect(ReportObservation.decode('bad', {'stationId': 'unknown', 'station': 'A', 'type': 'Yoğunluk'}, now, stations), isNull);
    expect(ReportObservation.decode('pending', {'station': 'A', 'type': 'Yoğunluk'}, null, stations), isNull);
    final ambiguous = {...stations, 'duplicate': const Station(id: 'duplicate', name: 'A')};
    expect(ReportObservation.decode('ambiguous', {'station': 'A', 'type': 'Yoğunluk'}, now, ambiguous), isNull);
    final current = ReportObservation.decode('new', {'stationId': 'b', 'station': 'A', 'type': 'Yoğunluk', 'densityLevel': 3, 'userId': 'u'}, now, stations)!;
    expect(current.stationId, 'b');
    expect(current.density, ReportDensity.high);
    expect(current.userId, 'u');
    final fault = ReportObservation.decode('fault', {'stationId': 'b', 'type': 'Arıza', 'densityLevel': 3}, now, stations)!;
    expect(fault.density, isNull);
  });

  test('Route counts latest valid vote per rider/station; excludes stale, future and off-route data', () {
    final data = [
      vote('old', 'a', 'u1', 20, ReportDensity.low),
      vote('new', 'a', 'u1', 1, ReportDensity.high),
      vote('second', 'a', 'u2', 4, ReportDensity.high),
      vote('legacy', 'b', null, 5, null),
      vote('stale', 'b', 'u2', 31, ReportDensity.high),
      vote('future', 'b', 'u2', -1, ReportDensity.high),
      vote('outside', 'c', 'u1', 2, ReportDensity.high),
    ];
    final results = ReportInsights.byStation([a, b], data, now);
    expect(results.map((r) => r.station.id), ['a', 'b']);
    expect(results.first.count, 2);
    expect(results.first.average, closeTo(3.0, 0.000001));
    expect(results.first.level, ReportDensity.high);
    expect(results.last.count, 0);
    expect(results.last.average, isNull);
    expect(results.last.level, isNull);
    expect(ReportInsights.byStation([a], data, now.add(const Duration(minutes: 31))).single.count, 0);
  });

  test('Newer reports carry more weight; one rider can report two distinct stations', () {
    final data = [
      vote('old-low', 'a', 'one', 30, ReportDensity.low),
      vote('new-high', 'a', 'two', 0, ReportDensity.high),
      vote('other', 'b', 'two', 0, ReportDensity.medium),
    ];
    final results = ReportInsights.byStation([a, b], data, now);
    expect(results.first.average, closeTo(7 / 3, .001));
    expect(results.first.level, ReportDensity.medium);
    expect(results.map((r) => r.count), [2, 1]);
  });

  testWidgets('Slider and cards select three levels without overflow on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var current = ReportDensity.low;
    for (final brightness in [Brightness.light, Brightness.dark]) {
      current = ReportDensity.low;
      await tester.pumpWidget(MaterialApp(theme: ThemeData(brightness: brightness),
        home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: StatefulBuilder(
          builder: (context, setState) => DensitySelector(value: current, english: false,
            onChanged: (level) => setState(() => current = level)),
        )))));
      await tester.pumpAndSettle();
      expect(find.text('Düşük yoğunluk seçildi'), findsOneWidget);
      final low = find.byKey(const ValueKey('density-card-1'));
      final high = find.byKey(const ValueKey('density-card-3'));
      expect(tester.getSize(low).width, greaterThan(tester.getSize(high).width));
      await tester.tap(find.byKey(const ValueKey('density-slider')));
      await tester.pumpAndSettle();
      expect(current, ReportDensity.medium);
      await tester.tap(high);
      await tester.pumpAndSettle();
      expect(current, ReportDensity.high);
      expect(tester.getSize(high).width, greaterThan(tester.getSize(low).width));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Route chart exposes count and no-data state, not percentages', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Padding(
      padding: EdgeInsets.all(16), child: StationCrowdingChart(route: true, english: false, text: turkish,
        samples: [StationDensity(a, 2, 3), StationDensity(b, 0, null)],
      ),
    ))));
    expect(find.text('2 bildirim'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('crowding-b')));
    await tester.pumpAndSettle();
    expect(find.text('Veri yok'), findsOneWidget);
    expect(find.text('0 bildirim'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
