import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro/core/metro_service.dart';
import 'package:metro/core/extended_dijkstra.dart';
import 'package:metro/core/metro_models.dart';
import 'package:metro/data/ankara_metro_data.dart';
import 'package:metro/screens/route_result_page.dart';
import 'package:metro/main.dart';
import 'package:metro/widgets/station_picker.dart';

void main() {
  test('57 düğüm, Ankara sınır kontrolü ve çift yönlü bağlantılar', () {
    final n = AnkaraMetroNetwork.build();
    expect(n.stations.length, 57);
    for (final station in n.stations.values) {
      expect(station.latitude, inInclusiveRange(39.7, 40.2));
      expect(station.longitude, inInclusiveRange(32.4, 33.0));
      for (final e in n.adjacencyList[station.id]!) {
        expect(
          n.adjacencyList[e.toStationId]!.any(
            (r) =>
                r.toStationId == station.id &&
                r.line == e.line &&
                r.distanceKm == e.distanceKm &&
                r.type == e.type,
          ),
          isTrue,
        );
      }
    }
  });
  test('Tüm yönlü çiftler ve aynı durak', () {
    final m = MetroService();
    for (final a in m.getAllStations()) {
      for (final b in m.getAllStations()) {
        final r = m.findRoute(startStationId: a.id, targetStationId: b.id)!;
        var id = a.id;
        for (final step in r.steps) {
          if (step.fromStationId != id || step.actualMinutes <= 0) {
            fail('Geçersiz adım $id');
          }
          id = step.toStationId;
        }
        expect(id, b.id);
        expect(r.totalActualMinutes.isFinite, true);
        expect(r.steps.isEmpty, a.id == b.id);
        expect(
          r.transferCount,
          r.steps.where((s) => s.connection.type != ConnectionType.rail).length,
        );
      }
    }
  });
  test('Kapalı istasyon, bağlantı ve eksik durak', () {
    final m = MetroService();
    RouteResult? run() =>
        m.findRoute(startStationId: 'a1_asti', targetStationId: 'a1_emek');
    expect(run()!.steps.length, 1);
    m.setStationActive('a1_asti', false);
    expect(run(), isNull);
    m.setStationActive('a1_asti', true);
    m.setConnectionActive('a1_emek', 'a1_asti', false);
    expect(run(), isNull);
    expect(
      m.findRoute(startStationId: 'x', targetStationId: 'm1_ulus'),
      isNull,
    );
  });
  test('Aktarma tercihleri', () {
    final m = MetroService();
    RouteResult? route(RoutePreferenceMode mode) => m.findRoute(
      startStationId: 'a1_asti',
      targetStationId: 'm1_ulus',
      mode: mode,
    );
    expect(route(RoutePreferenceMode.noTransfers), isNull);
    expect(route(RoutePreferenceMode.fewestTransfers)!.transferCount, 1);
  });
  testWidgets('Kısa ekranda uzun rota kaydırılabiliyor', (t) async {
    t.view.physicalSize = const Size(320, 480);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      const MaterialApp(
        home: RouteResultPage(
          startStation: 'm2_koy_hizmetleri',
          endStation: 'm3_torekent',
        ),
      ),
    );
    await t.drag(find.byType(ListView).first, const Offset(0, -310));
    await t.pumpAndSettle();
    expect(find.text('HARİTADA GÖSTER'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('Station search selects directly without a wheel', (t) async {
    final stations = MetroService().getAllStations();
    final target = stations.firstWhere((s) => s.id == 'm1_m2_kizilay');
    String? result;
    await t.pumpWidget(MaterialApp(home: Builder(builder: (context) => Scaffold(body: Center(child: TextButton(onPressed: () async { result = await showStationPicker(context, stations, target.id, false); }, child: const Text('Open picker')))))));
    await t.tap(find.text('Open picker'));
    await t.pumpAndSettle();
    expect(find.byType(ListWheelScrollView), findsNothing);
    await t.enterText(find.byType(TextField).first, target.name);
    await t.pumpAndSettle();
    final tile = find.widgetWithText(ListTile, target.name);
    await t.ensureVisible(tile.first);
    await t.tap(tile.first);
    await t.pumpAndSettle();
    expect(result, target.id);
    expect(t.takeException(), isNull);
  });
  testWidgets('Firebase yokken açılış ve bildirim ekranı', (t) async {
    t.view.physicalSize = const Size(320, 480);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MetroApp(disableAnimations: true));
await t.pump(const Duration(seconds: 13));
await t.pumpAndSettle();
    expect(find.text('metro.'), findsOneWidget);
    await t.tap(find.byIcon(Icons.notifications_none));
    await t.pumpAndSettle();
    expect(find.text('Bildirim Merkezi'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
