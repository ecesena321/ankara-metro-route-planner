import 'package:provider/provider.dart';

import '../profile/traveler.dart';

import 'package:flutter/material.dart';

import '../core/metro_service.dart';
import '../core/metro_models.dart';
import '../widgets/live_crowding_panel.dart';
import 'map_page.dart';

class RouteResultPage extends StatefulWidget {
  final String startStation;
  final String endStation;

  const RouteResultPage({
    super.key,
    required this.startStation,
    required this.endStation,
  });

  @override
  State<RouteResultPage> createState() => _RouteResultPageState();
}

class _RouteResultPageState extends State<RouteResultPage> with SingleTickerProviderStateMixin {
  late final AnimationController reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 1050));
  bool started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!started) { started = true; if (MediaQuery.disableAnimationsOf(context)) { reveal.value = 1; } else { reveal.forward(); } }
  }
  @override
  void dispose() { reveal.dispose(); super.dispose(); }
  Color lineColor(MetroLine line) => switch(line) { MetroLine.a1 => Colors.red, MetroLine.m1 => Colors.blue, MetroLine.m2 => Colors.green, MetroLine.m3 => Colors.orange, MetroLine.m4 => Colors.purple, MetroLine.none => Colors.grey };
  Journey? completed;
  String get startStation => widget.startStation;
  String get endStation => widget.endStation;
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler?>();
    final t = p?.text ?? turkish;
    final metroService = MetroService();

    final stations = metroService.getAllStations();

    final startName = stations.firstWhere((s) => s.id == startStation).name;

    final endName = stations.firstWhere((s) => s.id == endStation).name;

    final result = metroService.findRoute(
      startStationId: startStation,
      targetStationId: endStation,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(t("Rota Sonucu", "Route details")),
        actions: [
          if (p != null && result != null && result.steps.isNotEmpty)
            IconButton(
              tooltip: p.isSaved(result)
                  ? t('Kaydı kaldır', 'Remove bookmark')
                  : t('Rotayı kaydet', 'Save route'),
              icon: Icon(
                p.isSaved(result)
                    ? Icons.bookmark
                    : Icons.bookmark_outline_rounded,
              ),
              onPressed: () => p.toggleSaved(result),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: result == null
            ? Center(
                child: Text(
                  t("Rota bulunamadı.", "No route found."),
                  style: TextStyle(fontSize: 18),
                ),
              )
            : ListView(
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            Icons.route,
                            size: 60,
                            color: Theme.of(context).colorScheme.primary,
                          ),

                          const SizedBox(height: 15),

                          Text(
                            "$startName ➜ $endName",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(children: [
                            for (final item in [
                              (Icons.train, '${result.steps.length}', t('Toplam Adım', 'Steps')),
                              (Icons.access_time, '${result.totalActualMinutes.toStringAsFixed(1)} ${t("dk", "min")}', t('Tahmini Süre', 'Est. duration')),
                              (Icons.swap_horiz, '${result.transferCount}', t('Aktarma', 'Transfers')),
                              (Icons.straighten, '${result.totalDistanceKm.toStringAsFixed(2)} km', t('Mesafe', 'Distance')),
                            ]) Expanded(child: Column(children: [Icon(item.$1, color: Theme.of(context).colorScheme.onSurfaceVariant), const SizedBox(height: 8), FittedBox(fit: BoxFit.scaleDown, child: Text(item.$2, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600))), const SizedBox(height: 4), Text(item.$3, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))])),
                          ]),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            transitionDuration: const Duration(milliseconds: 320),
                            transitionsBuilder: (_, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
                            pageBuilder: (_, animation, secondaryAnimation) => MapPage(
                              animateArrival: true,
                              route: result,
                              routeIds: [
                                startStation,
                                ...result.steps.map((e) => e.toStationId),
                              ],
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.map),
                      label: Text(t("HARİTADA GÖSTER", "SHOW ON MAP")),
                    ),
                  ),

                  if (p != null && result.steps.isNotEmpty && p.record) ...[
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () {
                        setState(() {
                          if (completed == null) {
                            completed = p.complete(result);
                          } else {
                            p.history.remove(completed);
                            p.save();
                            completed = null;
                          }
                        });
                      },
                      icon: Icon(
                        completed == null
                            ? Icons.check_circle_outline
                            : Icons.undo,
                      ),
                      label: Text(
                        completed == null
                            ? t('Yolculuğu tamamladım', 'Mark trip complete')
                            : t(
                                'Geçmişe eklendi · Geri al',
                                'Trip added · Undo',
                              ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 15),
                  LiveCrowdingPanel(
                    route: true, text: t, english: p?.english ?? false,
                    stations: [
                      for (final id in {startStation, ...result.steps.map((step) => step.toStationId)})
                        stations.firstWhere((station) => station.id == id),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    child: Card(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: result.steps.length,
                        itemBuilder: (context, index) {
                          final step = result.steps[index];

                          return AnimatedBuilder(animation: reveal, builder: (context, child) {
                            final progress = (reveal.value * (result.steps.length + 1) - index).clamp(0.0, 1.0).toDouble();
                            final color = lineColor(step.connection.line);
                            return Stack(children: [
                              Positioned(left: 27, top: index == 0 ? 36 : 0, bottom: index == result.steps.length - 1 ? 36 : 0, child: Align(alignment: Alignment.topCenter, child: FractionallySizedBox(heightFactor: progress, child: Container(width: 2, color: color)))),
                              Opacity(opacity: progress, child: child),
                            ]);
                          }, child: ListTile(
                            leading: Container(color: Theme.of(context).colorScheme.surface, child: const Icon(Icons.train)),
                            title: Text(
                              metroService
                                  .getAllStations()
                                  .firstWhere((s) => s.id == step.toStationId)
                                  .name,
                            ),
                            subtitle: Text(step.connection.line.displayName),
                          ));
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
      ),
    );
  }
}
