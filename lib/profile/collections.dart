import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/route_result_page.dart';
import 'traveler.dart';
import '../core/report_insights.dart';

enum Section { history, favorites, saved, reports }

extension SectionTitle on Section {
  String title(Words t) => switch (this) {
    Section.history => t('Geçmiş yolculuklar', 'Trip history'),
    Section.favorites => t('Favori istasyonlar', 'Favorite stations'),
    Section.saved => t('Kaydedilen rotalar', 'Saved routes'),
    Section.reports => t('Bildirimlerim', 'My reports'),
  };
}

class TripRow extends StatelessWidget {
  final Journey trip;
  final bool saved;
  const TripRow(this.trip, {this.saved = false, super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler>();
    final t = p.text, colors = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: IconBox(
        saved ? Icons.bookmark_rounded : Icons.train_outlined,
        colors.primary,
      ),
      title: Text(
        '${p.station(trip.from)} → ${p.station(trip.to)}',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          '${saved ? "" : "${p.date(trip.time)}\n"}${p.number(trip.km)} km · ${trip.minutes.ceil()} ${t("dk", "min")}',
          style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
        ),
      ),
      trailing: saved
          ? IconButton(
              tooltip: t('Kaydı kaldır', 'Remove bookmark'),
              onPressed: () {
                p.saved.remove(trip);
                p.save();
              },
              icon: Icon(Icons.bookmark, color: colors.primary),
            )
          : const Icon(Icons.chevron_right, size: 20),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              RouteResultPage(startStation: trip.from, endStation: trip.to),
        ),
      ),
    );
  }
}

class IconBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  const IconBox(this.icon, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 37,
    height: 37,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color, size: 21),
  );
}

class CollectionPage extends StatefulWidget {
  final Section section;
  const CollectionPage(this.section, {super.key});
  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  String filter = '';
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler>();
    final t = p.text;
    final s = widget.section;
    final colors = Theme.of(context).colorScheme;
    String normalized(String v) =>
        v.replaceAll('İ', 'i').replaceAll('ı', 'i').toLowerCase();
    final ids = p.stations.keys
        .where(
          (id) => normalized(p.station(id)).contains(normalized(filter.trim())),
        )
        .toList();
    ids.sort((a, b) {
      final x = p.favorites.contains(a), y = p.favorites.contains(b);
      if (x != y) return x ? -1 : 1;
      return p.station(a).compareTo(p.station(b));
    });
    final count = switch (s) {
      Section.history => p.history.length,
      Section.saved => p.saved.length,
      Section.reports => p.reports.length,
      Section.favorites => ids.length,
    };
    return Scaffold(
      appBar: AppBar(title: Text(s.title(t))),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              if (s == Section.favorites)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: t('İstasyon ara', 'Find a station'),
                    ),
                    onChanged: (v) => setState(() => filter = v),
                  ),
                ),
              Expanded(
                child: count == 0
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(switch (s) {
                            Section.favorites => t(
                              'İstasyon bulunamadı.',
                              'No matching stations.',
                            ),
                            Section.reports => t(
                              'Gönderdiğin bildirimler burada görünecek.',
                              'Reports you send will appear here.',
                            ),
                            Section.history => t(
                              'Henüz tamamlanmış yolculuk yok.',
                              'No completed trips yet.',
                            ),
                            Section.saved => t(
                              'Rota sonucundaki yer imiyle ilk rotanı kaydet.',
                              'Use the bookmark on a route to save it here.',
                            ),
                          }, textAlign: TextAlign.center),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: count,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          Widget item;
                          if (s == Section.favorites) {
                            final id = ids[i], fav = p.favorites.contains(id);
                            item = ListTile(
                              title: Text(p.station(id)),
                              subtitle: Text(
                                p.stations[id]!.lines
                                    .map((l) => l.name.toUpperCase())
                                    .join(' · '),
                              ),
                              onTap: () => Navigator.pop(context, id),
                              trailing: IconButton(
                                tooltip: fav
                                    ? t('Favoriden çıkar', 'Remove favorite')
                                    : t('Favorilere ekle', 'Add favorite'),
                                icon: Icon(
                                  fav
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: fav
                                      ? const Color(0xffec9900)
                                      : colors.onSurfaceVariant,
                                ),
                                onPressed: () => p.toggleFavorite(id),
                              ),
                            );
                          } else if (s == Section.reports) {
                            final report = p.reports[i];
                            final level = ReportDensity.parse(int.tryParse(report['densityLevel'] ?? ''));
                            item = ListTile(
                              leading: IconBox(
                                Icons.campaign_outlined,
                                colors.primary,
                              ),
                              title: Text(
                                '${report["station"]} · ${p.typeName(report["type"]!)}${level == null ? "" : " · ${level.label(p.english)}"}',
                              ),
                              subtitle: Text(
                                [
                                  '${report["description"]}',
                                  p.date(
                                    DateTime.parse(report['time']!).toLocal(),
                                  ),
                                ].where((v) => v.isNotEmpty).join('\n'),
                              ),
                            );
                          } else {
                            item = TripRow(
                              s == Section.history ? p.history[i] : p.saved[i],
                              saved: s == Section.saved,
                            );
                          }
                          final card = Material(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(16),
                            clipBehavior: Clip.antiAlias,
                            child: item,
                          );
                          if (s != Section.history) return card;
                          return SwipeTrip(key: ObjectKey(p.history[i]), trip: p.history[i], child: card);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SwipeTrip extends StatelessWidget {
  final Journey trip;
  final Widget child;
  const SwipeTrip({super.key, required this.trip, required this.child});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler>();
    final t = p.text;
    final i = p.history.indexOf(trip);
                          return Dismissible(
                            key: ObjectKey(trip), direction: DismissDirection.startToEnd,
                            background: Container(alignment: Alignment.centerLeft, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.red.shade700, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.delete_outline, color: Colors.white)),
                            onDismissed: (_) {
                              p.history.remove(trip); p.save();
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('Yolculuk silindi', 'Trip deleted')), action: SnackBarAction(label: t('Geri al', 'Undo'), onPressed: () { if (!p.history.contains(trip)) { p.history.insert(i.clamp(0, p.history.length).toInt(), trip); p.save(); } })));
                            }, child: child,
                          );
  }
}
