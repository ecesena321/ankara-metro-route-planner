import 'package:flutter/material.dart';

import '../core/metro_models.dart';
import '../core/report_insights.dart';
import '../profile/traveler.dart';
import 'density_selector.dart';

/// Six chronological, one-hour report buckets (the last is the current hour).
/// Each rider/station combination contributes at most once per bucket.
class HourlyDensityChart extends StatelessWidget {
  const HourlyDensityChart({super.key, required this.reports, required this.stations,
    required this.now, required this.text});
  final List<ReportObservation> reports;
  final List<Station> stations;
  final DateTime now;
  final Words text;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 380);
    // Istanbul has a fixed UTC+3 offset. Display local metro time, regardless
    // of where the visitor's device is configured.
    final local = now.toUtc().add(const Duration(hours: 3));
    final start = DateTime.utc(local.year, local.month, local.day, local.hour)
        .subtract(const Duration(hours: 8)); // UTC instant, five hours before current TR hour.
    final buckets = <List<int>>[];
    final stationIds = stations.map((s) => s.id).toSet();
    for (int i = 0; i < 6; i++) {
      final from = start.add(Duration(hours: i)), to = from.add(const Duration(hours: 1));
      final votes = ReportInsights.votes(reports.where((r) => stationIds.contains(r.stationId) &&
        !r.time.isBefore(from) && r.time.isBefore(to) && !r.time.isAfter(now)));
      buckets.add([for (final level in ReportDensity.values) votes.where((r) => r.density == level).length]);
    }
    final totals = buckets.map((b) => b.fold<int>(0, (sum, n) => sum + n)).toList();
    final total = totals.fold<int>(0, (sum, n) => sum + n);
    final maxCount = totals.fold<int>(1, (max, n) => n > max ? n : max);
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(text('Saatlik yoğunluk grafiği', 'Hourly crowding'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(text('Son 6 saat dilimi · Ankara saati', 'Last 6 hourly buckets · Ankara time'),
              style: Theme.of(context).textTheme.bodySmall),
          ])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            AnimatedSwitcher(duration: duration, child: Text('$total', key: ValueKey(total),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
            Text(text('Bildirim', 'Reports'), style: Theme.of(context).textTheme.bodySmall),
          ]),
        ]),
        const SizedBox(height: 18),
        SizedBox(height: 132, child: Stack(children: [
          Positioned.fill(child: Padding(padding: const EdgeInsets.only(bottom: 20),
            child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (int i = 0; i < 3; i++) Divider(height: 1, thickness: 1, color: c.outlineVariant),
            ]))),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (int i = 0; i < 6; i++) Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('${totals[i]}', style: TextStyle(fontSize: 10, color: c.onSurfaceVariant)),
              const SizedBox(height: 3),
              ClipRRect(borderRadius: BorderRadius.circular(6), child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (int j = 2; j >= 0; j--) AnimatedContainer(duration: duration, curve: Curves.easeOutCubic,
                  width: 24, height: 92 * buckets[i][j] / maxCount, color: densityColor(ReportDensity.values[j])),
                if (totals[i] == 0) Container(width: 24, height: 4, color: c.outlineVariant),
              ])),
              const SizedBox(height: 5),
              Text('${start.add(Duration(hours: i + 3)).hour.toString().padLeft(2, '0')}:00',
                style: TextStyle(fontSize: 10, color: c.onSurfaceVariant)),
            ])),
          ]),
        ])),
        const SizedBox(height: 8),
        Wrap(spacing: 12, runSpacing: 6, children: [
          for (final level in ReportDensity.values) Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.circle, size: 9, color: densityColor(level)), const SizedBox(width: 4),
            Text(switch (level) {
              ReportDensity.low => text('Düşük', 'Low'),
              ReportDensity.medium => text('Orta', 'Medium'),
              ReportDensity.high => text('Yüksek', 'High'),
            }, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ]),
        if (total == 0) ...[const SizedBox(height: 8), Text(text('Bu saatler için henüz yoğunluk bildirimi yok.', 'No crowding reports in these hours yet.'), style: Theme.of(context).textTheme.bodySmall)],
      ],
    )));
  }
}
