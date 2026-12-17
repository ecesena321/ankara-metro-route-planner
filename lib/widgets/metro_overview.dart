import 'package:flutter/material.dart';

import '../profile/traveler.dart';

/// The approved compact dashboard: one header and one shared statistics panel.
class MetroOverview extends StatelessWidget {
  final List<int>? counts;
  final bool unavailable;
  final VoidCallback onRefresh;
  final Words text;

  const MetroOverview({
    super.key,
    required this.counts,
    required this.unavailable,
    required this.onRefresh,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final dark = c.brightness == Brightness.dark;
    final items = [
      (Icons.assessment, text('Toplam', 'Total'), const Color(0xff2859c5)),
      (Icons.people, text('Yoğunluk', 'Crowding'), const Color(0xffdf922f)),
      (Icons.build, text('Arıza', 'Faults'), const Color(0xffdb5148)),
    ];
    return Container(
      key: const ValueKey('metro-overview'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff303030) : const Color(0xffe0eafc),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text('Akıllı Metro Asistanı', 'Smart Metro Assistant'),
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: dark ? c.onSurface : const Color(0xff14213d),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      text(
                        'En uygun rotayı oluştur ve canlı bildirimleri takip et',
                        'Plan your route and follow live reports',
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: dark ? c.onSurfaceVariant : const Color(0xff526684),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.train, size: 40, color: c.primary),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            key: const ValueKey('metro-statistics'),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Container(width: 1, height: 46, color: c.outlineVariant),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(items[i].$1, color: dark && i == 0 ? c.primary : items[i].$3, size: 21),
                          const SizedBox(height: 5),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              counts != null && counts!.length > i ? '${counts![i]}' : '—',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.onSurface),
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(items[i].$2, style: TextStyle(fontSize: 12, color: c.onSurfaceVariant)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          if (unavailable)
            TextButton.icon(
              onPressed: onRefresh,
              style: TextButton.styleFrom(foregroundColor: c.primary),
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(text('Bildirimler alınamadı. Tekrar dene', 'Reports unavailable. Try again'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            )
          else if (counts == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.sync, size: 14, color: c.primary),
                const SizedBox(width: 8),
                Flexible(child: Text(text('Bildirimler yükleniyor', 'Loading reports'), style: TextStyle(fontSize: 12, color: c.onSurfaceVariant))),
              ]),
            )
          else
            TextButton.icon(
              onPressed: onRefresh,
              style: TextButton.styleFrom(foregroundColor: c.onSurfaceVariant),
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(text('Bildirimleri yenile', 'Refresh reports'), style: const TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
