import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro/core/metro_service.dart';
import 'package:metro/main.dart';
import 'package:metro/profile/traveler.dart';
import 'package:metro/screens/route_result_page.dart';
import 'package:provider/provider.dart';

void main() {
  test('Recent stations and favorites persist together', () {
    final storage = <String, String>{};
    final p = Traveler(read: (key) => storage[key], write: (key, value) {
      if (value == null) { storage.remove(key); } else { storage[key] = value; }
    });
    final ids = p.stations.keys.take(6).toList();
    for (final id in ids) { p.rememberStation(id); }
    p.rememberStation(ids[2]);
    p.toggleFavorite(ids[2]);
    final restored = Traveler(read: (key) => storage[key]);
    expect(restored.recentStations.first, ids[2]);
    expect(restored.recentStations.length, 5);
    expect(restored.favorites, contains(ids[2]));
    p.dispose();
    restored.dispose();
  });

  final route = MetroService().findRoute(
    startStationId: 'a1_asti',
    targetStationId: 'm1_ulus',
  )!;
  test('Yerel profil, geçmiş, favoriler ve ayarlar tekrar açılıyor', () {
    final data = <String, String?>{};
    Traveler create() => Traveler(
      read: (key) => data[key],
      write: (key, value) => data[key] = value,
    );
    final p = create();
    expect(p.verified, isFalse);
    p.updateInfo('Deniz Yılmaz', 'test@example.com', '');
    p.complete(route);
    p.toggleSaved(route);
    p.toggleFavorite('a1_asti');
    p.dark = true;
    p.english = true;
    p.muted.add('Gecikme');
    p.addReport('Ulus', 'Arıza', 'test');
    final restored = create();
    expect(restored.verified, false);
    expect(restored.displayName, 'Deniz Yılmaz');
    expect(restored.email, 'test@example.com');
    expect(restored.history.single.matches(route), true);
    expect(restored.distance, route.totalDistanceKm);
    expect(restored.isSaved(route), true);
    expect(restored.favorites, {'a1_asti'});
    expect(restored.reports.length, 1);
    expect(restored.dark && restored.english, true);
    expect(restored.muted, {'Gecikme'});
    restored.record = false;
    expect(restored.complete(route), isNull);
    restored.clearLocal();
    expect(create().history, isEmpty);
    expect(create().email, isEmpty);
  });
  test('Depolama kullanılamadığında oturumda düzenleme yapılabilir', () {
    final p = Traveler(
      read: (_) => throw StateError('denied'),
      write: (_, _) => throw StateError('denied'),
    );
    p.updateInfo('Deniz', '', '');
    expect(p.storageError, isTrue);
    expect(p.displayName, 'Deniz');
  });
  testWidgets(
    'Rota aramak geçmişi değiştirmez, tamamlama ve geri alma ayrı çalışır',
    (t) async {
      final p = Traveler();
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: p,
          child: const MaterialApp(
            home: RouteResultPage(
              startStation: 'a1_asti',
              endStation: 'm1_ulus',
            ),
          ),
        ),
      );
      expect(p.history, isEmpty);
      await t.tap(find.byTooltip('Rotayı kaydet'));
      await t.pumpAndSettle();
      expect(p.saved.length, 1);
      await t.ensureVisible(find.text('Yolculuğu tamamladım'));
      await t.pumpAndSettle();
      await t.tap(find.text('Yolculuğu tamamladım'));
      await t.pumpAndSettle();
      expect(p.history.length, 1);
      await t.tap(find.text('Geçmişe eklendi · Geri al'));
      await t.pumpAndSettle();
      expect(p.history, isEmpty);
    },
  );
  testWidgets('Dar ekranda profil, düzenleme, doğrulama ve ayarlar', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MetroApp(disableAnimations: true));
    // Let the simulated offline Firebase request time out.
    await t.pump(const Duration(seconds: 13));
    await t.pumpAndSettle();
    await t.tap(find.text('Profil'));
    await t.pumpAndSettle();
    expect(find.text('Misafir yolcu'), findsOneWidget);
    expect(find.text('Doğrulanmadı'), findsOneWidget);
    await t.tap(find.byTooltip('Profili düzenle'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Deniz Yılmaz');
    await t.enterText(find.byType(TextFormField).last, 'test@example.com');
    await t.ensureVisible(find.text('Kaydet'));
    await t.pumpAndSettle();
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();
    expect(find.text('Deniz Yılmaz'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    await t.tap(find.byTooltip('Ayarlar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Karanlık mod'));
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.text('Ayarlar').last)).brightness,
      Brightness.dark,
    );
    await t.ensureVisible(find.text('ENG'));
    await t.pumpAndSettle();
    await t.tap(find.text('ENG').last);
    await t.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });
}
