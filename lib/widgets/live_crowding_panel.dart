import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/metro_models.dart';
import '../core/report_insights.dart';
import '../data/ankara_metro_data.dart';
import '../profile/traveler.dart';
import '../services/firestore_service.dart';
import 'density_selector.dart';
import 'hourly_density_chart.dart';

/// Home and route use the same source and aggregation. The query is periodically
/// renewed so that a long-lived screen does not accumulate older documents.
class LiveCrowdingPanel extends StatefulWidget {
  const LiveCrowdingPanel({super.key, required this.stations, required this.text,
    this.route = false, this.english = false});
  final List<Station> stations;
  final Words text;
  final bool route, english;

  @override
  State<LiveCrowdingPanel> createState() => _LiveCrowdingPanelState();
}

class _LiveCrowdingPanelState extends State<LiveCrowdingPanel> {
  final service = FirestoreService();
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subscription;
  Timer? timer;
  List<ReportObservation>? observations;
  DateTime now = DateTime.now();
  DateTime? lastQuery;
  bool failed = false, cached = false;
  int generation = 0;

  Duration get window => widget.route ? ReportInsights.liveWindow : const Duration(hours: 6);
  Duration get refreshInterval => widget.route ? const Duration(minutes: 5) : const Duration(minutes: 30);

  @override
  void initState() {
    super.initState();
    // Widget tests do not connect to the real Firebase project.
    if (const bool.fromEnvironment('FLUTTER_TEST')) {
      observations = const [];
      return;
    }
    listen();
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      setState(() => now = DateTime.now());
      if (lastQuery != null && now.difference(lastQuery!) >= refreshInterval) listen();
    });
  }

  void listen() {
    final token = ++generation;
    subscription?.cancel();
    lastQuery = DateTime.now();
    final stations = AnkaraMetroNetwork.build().stations;
    final scopedIds = widget.stations.map((station) => station.id).toSet();
    subscription = service.since(lastQuery!.subtract(window)).listen((snapshot) {
      if (!mounted || token != generation) return;
      final parsed = <ReportObservation>[];
      for (final doc in snapshot.docs) {
        if (doc.metadata.hasPendingWrites) continue;
        final data = doc.data();
        final stamp = data['timestamp'];
        final report = ReportObservation.decode(doc.id, data,
          stamp is Timestamp ? stamp.toDate() : null, stations);
        if (report != null && scopedIds.contains(report.stationId)) parsed.add(report);
      }
      setState(() {
        now = DateTime.now(); observations = parsed;
        cached = snapshot.metadata.isFromCache; failed = false;
      });
    }, onError: (Object error) {
      if (!mounted || token != generation) return;
      setState(() => failed = true);
    });
  }

  @override
  void dispose() {
    generation++;
    timer?.cancel();
    subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.text;
    final data = observations;
    if (data == null || (cached && data.isEmpty) || failed) {
      return Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.route ? t('Rota yoğunluğu', 'Route crowding') : t('Canlı yoğunluk', 'Live crowding'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(failed ? t('Bildirim verileri alınamadı.', 'Reports could not be loaded.')
              : cached ? t('Çevrimdışı · doğrulanmış veri yok.', 'Offline · no confirmed data.')
              : t('Bildirimler yükleniyor…', 'Loading reports…')),
          if (!failed && !cached) ...[const SizedBox(height: 12), const LinearProgressIndicator()],
          if (failed || cached) TextButton(onPressed: () { setState(() { failed = false; cached = false; observations = null; }); listen(); },
            child: Text(t('Tekrar dene', 'Retry'))),
        ],
      )));
    }
    final samples = ReportInsights.byStation(widget.stations, data, now);
    final shown = widget.route ? samples : samples.where((s) => s.count > 0).toList();
    final notes = ReportInsights.inWindow(data, now, ReportInsights.liveWindow,
      widget.stations.map((s) => s.id).toSet());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (cached) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(
        t('Çevrimdışı · önbellekteki bildirimler', 'Offline · cached reports'),
        style: Theme.of(context).textTheme.bodySmall)),
      if (!widget.route) ...[
        HourlyDensityChart(reports: data, stations: widget.stations, now: now, text: t),
        const SizedBox(height: 16),
      ],
      StationCrowdingChart(samples: shown, route: widget.route, text: t, english: widget.english),
      if (widget.route) ...[
        const SizedBox(height: 12),
        _RouteNotes(reports: notes, stations: widget.stations, text: t, english: widget.english, now: now),
      ],
    ]);
  }
}

class StationCrowdingChart extends StatefulWidget {
  const StationCrowdingChart({super.key, required this.samples, required this.route,
    required this.text, required this.english});
  final List<StationDensity> samples;
  final bool route, english;
  final Words text;
  @override
  State<StationCrowdingChart> createState() => _StationCrowdingChartState();
}

class _StationCrowdingChartState extends State<StationCrowdingChart> {
  String? selectedId;
  @override
  Widget build(BuildContext context) {
    final t = widget.text, c = Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 380);
    final samples = widget.samples;
    final total = samples.fold<int>(0, (acc, item) => acc + item.count);
    final matching = samples.where((s) => s.station.id == selectedId);
    final selected = matching.isNotEmpty ? matching.first : (samples.isEmpty ? null : samples.first);
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.route ? t('Rota yoğunluğu', 'Route crowding') : t('İstasyon yoğunluk analizi', 'Station crowding'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(t('Son 30 dakika', 'Last 30 minutes'), style: Theme.of(context).textTheme.bodySmall),
          ])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            AnimatedSwitcher(duration: duration, child: Text('$total', key: ValueKey(total),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
            Text(t('Bildirim', 'Reports'), style: Theme.of(context).textTheme.bodySmall),
          ]),
        ]),
        const SizedBox(height: 18),
        if (samples.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(
          t('Henüz yoğunluk verisi yok.', 'No crowding data yet.'), textAlign: TextAlign.center))
        else ...[
          // Horizontally scrollable: long routes do not squeeze station labels.
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 47, height: 112, child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final level in ReportDensity.values.reversed) Text(level.label(widget.english),
                  style: TextStyle(fontSize: 10, color: c.onSurfaceVariant)),
              ])),
            Expanded(child: LayoutBuilder(builder: (context, box) {
              final width = (box.maxWidth / samples.length).clamp(68.0, 112.0).toDouble();
              return SingleChildScrollView(scrollDirection: Axis.horizontal,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final s in samples) Semantics(button: true, selected: selected?.station.id == s.station.id,
                    label: '${s.station.name}, ${s.level?.label(widget.english) ?? t('Veri yok', 'No data')}, ${s.count} ${t('bildirim', 'reports')}',
                    child: InkWell(key: ValueKey('crowding-${s.station.id}'), borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => selectedId = s.station.id),
                      child: SizedBox(width: width, child: Column(children: [
                        SizedBox(height: 112, child: Stack(alignment: Alignment.bottomCenter, children: [
                          Positioned.fill(child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            for (int i = 0; i < 3; i++) Divider(height: 1, thickness: 1, color: c.outlineVariant.withValues(alpha: .6)),
                          ])),
                          AnimatedContainer(duration: duration, curve: Curves.easeOutCubic,
                            width: selected?.station.id == s.station.id ? 32 : 26,
                            height: s.average == null ? 17 : 12 + (s.average! - 1) * 50,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(7),
                              color: s.level == null ? c.outlineVariant : densityColor(s.level!).withValues(alpha: selected?.station.id == s.station.id ? 1 : .76)),
                            alignment: Alignment.center,
                            child: s.average == null ? Text('–', style: TextStyle(color: c.onSurfaceVariant, fontSize: 12)) : null,
                          ),
                        ])),
                        const SizedBox(height: 6),
                        SizedBox(height: 34, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Text(s.station.name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 10, fontWeight: selected?.station.id == s.station.id ? FontWeight.w700 : FontWeight.w400)))),
                      ])),
                    )),
                ]));
            })),
          ]),
          const SizedBox(height: 10),
          Text(t('Ayrıntı için istasyona dokun.', 'Tap a station for details.'),
            style: Theme.of(context).textTheme.bodySmall),
          if (selected != null) ...[
            const SizedBox(height: 12),
            AnimatedSwitcher(duration: duration, child: Container(key: ValueKey(selected.station.id),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.surfaceContainerHigh, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                Icon(Icons.circle, size: 12, color: selected.level == null ? c.outline : densityColor(selected.level!)),
                const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(selected.station.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(selected.level == null ? t('Veri yok', 'No data') : '${selected.level!.label(widget.english)} ${t('yoğunluk', 'crowding')}',
                    style: Theme.of(context).textTheme.bodySmall),
                ])),
                Text('${selected.count} ${t('bildirim', 'reports')}', style: Theme.of(context).textTheme.labelMedium),
              ]),
            )),
          ],
        ],
        if (total == 0 && samples.isNotEmpty) ...[
          const SizedBox(height: 8), Text(t('Bu istasyonlar için henüz bildirim yok.', 'No crowding reports for these stations yet.'),
            style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    )));
  }
}

class _RouteNotes extends StatelessWidget {
  const _RouteNotes({required this.reports, required this.stations, required this.text,
    required this.english, required this.now});
  final List<ReportObservation> reports;
  final List<Station> stations;
  final Words text;
  final bool english;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = text, c = Theme.of(context).colorScheme;
    final names = {for (final s in stations) s.id: s.name};
    // Only optional written notes and route alerts. No invented or percentage data.
    final seen = <(String, String, String)>{};
    final entries = reports.where((r) => r.description.isNotEmpty || r.type == 'Arıza' || r.type == 'Gecikme')
        .where((r) => seen.add((r.stationId, r.voter, r.type))).toList();
    String kind(ReportObservation r) => r.density != null ? '${r.density!.label(english)} ${t('yoğunluk', 'crowding')}' : switch (r.type) {
      'Arıza' => t('Arıza', 'Fault'), 'Gecikme' => t('Gecikme', 'Delay'),
      'Yoğunluk' => t('Yoğunluk', 'Crowding'), _ => t('Bildirim', 'Report'),
    };
    Widget entry(ReportObservation r) => Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: Container(
      padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: c.surfaceContainerHigh, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(names[r.stationId] ?? r.stationId, style: const TextStyle(fontWeight: FontWeight.w700))),
          Text('${now.difference(r.time).inMinutes} ${t('dk önce', 'min ago')}', style: Theme.of(context).textTheme.bodySmall)]),
        if (r.description.isNotEmpty) ...[const SizedBox(height: 6), Text(r.description, maxLines: 6, overflow: TextOverflow.ellipsis)],
        const SizedBox(height: 5),
        Row(children: [Icon(Icons.circle, size: 8, color: r.density == null ? c.onSurfaceVariant : densityColor(r.density!)),
          const SizedBox(width: 5), Expanded(child: Text(kind(r), style: Theme.of(context).textTheme.bodySmall))]),
      ]),
    ));
    return Card(child: ExpansionTile(
      key: const PageStorageKey('route-notes'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      leading: const Icon(Icons.chat_bubble_outline_rounded),
      title: Text(t('Yolculardan bildirimler', 'Reports from riders'), style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(entries.isEmpty ? t('Henüz bildirim yok', 'No reports yet') : '${entries.length} ${t('bildirim · son 30 dk', 'reports · last 30 min')}'),
      children: [
        if (entries.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(t('Rotanız için yeni açıklama veya arıza bildirimi yok.', 'No recent notes or alerts on your route.'))),
        for (final r in entries.take(20)) entry(r),
        if (entries.length > 20) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(t('En güncel 20 bildirim gösteriliyor.', 'Showing the 20 most recent reports.'))),
      ],
    ));
  }
}
