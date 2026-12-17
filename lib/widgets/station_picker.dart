import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../core/metro_models.dart';
import '../profile/traveler.dart';
import '../profile/browser_stub.dart'
    if (dart.library.js_interop) '../profile/browser_web.dart' as browser;
import 'floating_sheet.dart';

Future<String?> showStationPicker(
  BuildContext context, List<Station> stations, String? initial, bool en, {
  bool routePicker = true, Traveler? traveler, String? title,
}) => showFloatingSheet<String>(context, _Picker(
  stations: stations, initial: initial, en: en, routePicker: routePicker,
  traveler: traveler, title: title,
));

class _Picker extends StatefulWidget {
  final List<Station> stations;
  final String? initial, title;
  final bool en, routePicker;
  final Traveler? traveler;
  const _Picker({required this.stations, required this.initial, required this.en,
    required this.routePicker, this.traveler, this.title});
  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  final search = TextEditingController(), place = TextEditingController();
  final scroll = ScrollController();
  MetroLine? line;
  bool location = false, busy = false, closing = false;
  String message = '';
  Station? nearest;
  static const lines = [MetroLine.a1, MetroLine.m1, MetroLine.m2, MetroLine.m3, MetroLine.m4];
  static const colors = {MetroLine.a1: Colors.red, MetroLine.m1: Colors.blue,
    MetroLine.m2: Colors.green, MetroLine.m3: Colors.orange, MetroLine.m4: Colors.purple};
  String t(String tr, String en) => widget.en ? en : tr;
  String norm(String s) => s.toLowerCase().replaceAll('ı','i').replaceAll('ç','c')
      .replaceAll('ğ','g').replaceAll('ö','o').replaceAll('ş','s').replaceAll('ü','u').replaceAll('\u0307','');
  @override
  void dispose() { search.dispose(); place.dispose(); scroll.dispose(); super.dispose(); }
  void filter() {
    setState(() {});
    if (scroll.hasClients) scroll.jumpTo(0);
  }
  void choose(Station s) {
    if (closing) return;
    closing = true;
    if (widget.routePicker) widget.traveler?.rememberStation(s.id);
    Navigator.of(context).pop(s.id);
  }
  Future<void> locate(bool gps) async {
    if (busy || closing) return;
    if (!gps && place.text.trim().isEmpty) {
      setState(() => message = t('Adres girin.', 'Enter an address.'));
      return;
    }
    setState(() { busy = true; message = ''; nearest = null; });
    try {
      final point = gps ? await browser.metroPosition() : await browser.metroGeocode(place.text.trim());
      if (!mounted || closing) return;
      final valid = widget.stations.where((s) => s.isActive && (s.latitude != 0 || s.longitude != 0)).toList();
      if (valid.isEmpty || point.length < 2 || !point[0].isFinite || !point[1].isFinite) throw StateError('No location');
      const distance = Distance();
      final here = LatLng(point[0], point[1]);
      valid.sort((a,b) => distance(here, LatLng(a.latitude,a.longitude)).compareTo(distance(here, LatLng(b.latitude,b.longitude))));
      final s = valid.first;
      search.clear();
      setState(() { line = null; nearest = s; location = false;
        message = '${(distance(here, LatLng(s.latitude,s.longitude))/1000).toStringAsFixed(2)} km (${t("kuş uçuşu", "straight line")})'; });
      if (scroll.hasClients) scroll.jumpTo(0);
    } catch (_) {
      if (mounted && !closing) setState(() => message = t('Konum bulunamadı. İzinleri veya adresi kontrol edin.', 'Location unavailable. Check permissions or address.'));
    } finally { if (mounted && !closing) setState(() => busy = false); }
  }
  Widget heading(String text) => Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge));
  Widget row(Station s, {IconData? leading, String? detail}) {
    final c = Theme.of(context).colorScheme;
    final p = widget.traveler;
    final favorite = p?.favorites.contains(s.id) ?? false;
    return ListTile(
      key: ValueKey('station-${s.id}-${leading?.codePoint ?? 0}'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      selected: s.id == widget.initial,
      selectedTileColor: c.primaryContainer.withValues(alpha: .35),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
      leading: leading != null ? Icon(leading, color: c.primary) : Icon(Icons.circle, size: 13, color: colors[line ?? (s.lines.isEmpty ? MetroLine.none : s.lines.first)] ?? c.primary),
      title: Text(s.name, style: TextStyle(color: c.onSurface)),
      subtitle: Text(detail ?? s.lines.map((l) => l.name.toUpperCase()).join(' · ')),
      trailing: widget.routePicker && p != null ? IconButton(
        tooltip: favorite ? t('Favoriden çıkar','Remove favorite') : t('Favorilere ekle','Add favorite'),
        icon: Icon(favorite ? Icons.star_rounded : Icons.star_outline_rounded, color: favorite ? const Color(0xffec9900) : c.onSurfaceVariant),
        onPressed: () { p.toggleFavorite(s.id); setState(() {}); },
      ) : (s.id == widget.initial ? Icon(Icons.check, color: c.primary) : null),
      onTap: () => choose(s),
    );
  }
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final items = widget.stations.where((s) => (line == null || s.lines.contains(line)) && norm(s.name).contains(norm(search.text.trim()))).toList();
    final byId = {for (final s in widget.stations) s.id: s};
    final shortcuts = widget.routePicker && line == null && search.text.trim().isEmpty;
    final recent = [for (final id in widget.traveler?.recentStations ?? <String>[]) if (byId.containsKey(id)) byId[id]!];
    final favorites = [for (final id in widget.traveler?.favorites ?? <String>{}) if (byId.containsKey(id)) byId[id]!];
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(padding: EdgeInsets.only(bottom: keyboard), child: LayoutBuilder(builder: (context, constraints) {
      return SizedBox(height: constraints.maxHeight.clamp(0.0, 620.0).toDouble(), child: ListView(
        controller: scroll, padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Row(children: [Expanded(child: Text(widget.title ?? t('İstasyon seç','Select station'), style: Theme.of(context).textTheme.titleLarge)), IconButton(tooltip: t('Kapat','Close'), onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))]),
          TextField(controller: search, onChanged: (_) => filter(), decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search), hintText: t('İstasyon ara','Search station'),
            filled: true, fillColor: c.surfaceContainerHighest.withValues(alpha: .55),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
            suffixIcon: search.text.isEmpty ? null : IconButton(onPressed: () { search.clear(); filter(); }, icon: const Icon(Icons.close)))),
          const SizedBox(height: 8),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
            for (final l in <MetroLine?>[null, ...lines]) Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
              shape: const StadiumBorder(), label: Text(l == null ? t('Tümü','All') : l.name.toUpperCase()),
              selected: line == l, onSelected: (_) { line = l; filter(); },
            )),
          ])),
          if (shortcuts || !widget.routePicker) ...[
            const SizedBox(height: 8),
            Material(color: c.primaryContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(20), child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              leading: Icon(Icons.my_location, color: c.primary), title: Text(t('Konumdan en yakın istasyonu bul','Find nearest station')),
              subtitle: Text(t('GPS veya adres kullan','Use GPS or address')), trailing: Icon(location ? Icons.expand_less : Icons.chevron_right),
              onTap: () => setState(() => location = !location),
            )),
            if (location) ...[
              TextButton.icon(onPressed: busy ? null : () => locate(true), icon: const Icon(Icons.gps_fixed), label: Text(t('Mevcut konumum','My current location'))),
              TextField(controller: place, decoration: InputDecoration(hintText: t('Adres veya mekân ara','Search address or place'))),
              TextButton(onPressed: busy ? null : () => locate(false), child: Text(t('En yakın istasyonu bul','Find nearest station'))),
            ],
            if (busy) const LinearProgressIndicator(),
            if (nearest != null) row(nearest!, leading: Icons.near_me, detail: message),
            if (nearest == null && message.isNotEmpty) Text(message),
          ],
          if (shortcuts && recent.isNotEmpty) ...[heading(t('Son kullanılanlar','Recent stations')), for (final s in recent) row(s, leading: Icons.history)],
          if (shortcuts && favorites.isNotEmpty) ...[heading(t('Favoriler','Favorites')), for (final s in favorites) row(s, leading: Icons.star_outline)],
          if (items.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(t('İstasyon bulunamadı','No stations found')))),
          if (widget.routePicker) ...[
            for (final l in lines) if (items.any((s) => s.lines.contains(l) && (line != null || s.lines.first == l))) ...[
              heading(l.displayName),
              for (final s in items.where((s) => s.lines.contains(l) && (line != null || s.lines.first == l))) row(s),
            ],
            for (final s in items.where((s) => !s.lines.any(lines.contains))) row(s),
          ] else ...[for (final s in items) row(s)],
        ],
      ));
    }));
  }
}
