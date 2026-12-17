import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../profile/traveler.dart';
import '../profile/browser_stub.dart' if (dart.library.js_interop) '../profile/browser_web.dart' as browser;
import '../widgets/station_picker.dart';
import '../widgets/live_crowding_panel.dart';
import '../core/metro_models.dart';
import '../core/metro_service.dart';
import 'route_result_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onReports;
  final String? initialStation;
  final ValueChanged<String?>? onOriginChanged;
  const HomePage({super.key, this.onReports, this.initialStation, this.onOriginChanged});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late String? startStation = widget.initialStation;
  String? endStation;
  final stations = MetroService().getAllStations();
  final query = TextEditingController();
  final focus = FocusNode();
  final scroll = ScrollController();
  late final AnimationController glow;
  bool get animateGlow => !const bool.fromEnvironment('FLUTTER_TEST') && !MediaQuery.disableAnimationsOf(context);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateGlow();
  }
  void _updateGlow() {
    if (animateGlow && TickerMode.valuesOf(context).enabled) {
      if (!glow.isAnimating) glow.repeat();
    } else {
      glow.stop();
    }
  }
  static int? _sessionPhoto;
  static const _photoKey = 'metro.hero.lastPhoto.v1';
  late final int photo = _sessionPhoto ??= _choosePhoto();
  static int _choosePhoto() {
    int? previous;
    try { previous = int.tryParse(browser.readStore(_photoKey) ?? ''); } catch (_) {}
    final valid = previous != null && previous >= 0 && previous < photos.length;
    var next = Random().nextInt(valid ? photos.length - 1 : photos.length);
    if (previous != null && valid && next >= previous) next++;
    try { browser.writeStore(_photoKey, next.toString()); } catch (_) {}
    return next;
  }
  static const photos = [
    'assets/images/ankara_1.webp', 'assets/images/ankara_2.webp',
    'assets/images/ankara_3.webp', 'assets/images/ankara_4.webp',
    'assets/images/ankara_5.webp', 'assets/images/ankara_6.webp',
  ];
  static const photoAlignments = [Alignment(0, .18), Alignment(0, .28), Alignment(0, -.22), Alignment(0, -.55), Alignment(0, .12), Alignment(0, -.25)];
  static const lines = [MetroLine.a1, MetroLine.m1, MetroLine.m2, MetroLine.m3, MetroLine.m4];
  static const colors = [Colors.red, Colors.blue, Colors.green, Colors.orange, Colors.purple];
  static const names = ['Ankaray', 'Batıkent', 'Çayyolu', 'Sincan', 'Keçiören'];
  @override
  void initState() {
    super.initState();
    glow = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    focus.addListener(_focusChanged);
  }
  void _focusChanged() {
    glow.duration = Duration(milliseconds: focus.hasFocus ? 1600 : 4000);
    glow.stop();
    _updateGlow();
    setState(() {});
  }
  @override
  void dispose() { focus.removeListener(_focusChanged); focus.dispose(); query.dispose(); scroll.dispose(); glow.dispose(); super.dispose(); }
  String name(String? id) => id == null ? '' : stations.firstWhere((s) => s.id == id).name;
  String fold(String s) => s.toLowerCase().replaceAll('ı','i').replaceAll('i\u0307','i').replaceAll('ş','s').replaceAll('ğ','g').replaceAll('ü','u').replaceAll('ö','o').replaceAll('ç','c');
  void select(Station s) { setState(() { endStation = s.id; query.text = s.name; }); focus.unfocus(); if (scroll.hasClients) { scroll.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOut); } }
  Future<void> pick(bool origin) async {
    final p = context.read<Traveler>();
    final id = await showStationPicker(context, stations, origin ? startStation : endStation, p.english, traveler: p, title: origin ? p.text('Başlangıç','From') : p.text('Varış','To'));
    if (!mounted || id == null) return;
    if (origin) { setState(() => startStation = id); widget.onOriginChanged?.call(id); }
    else { select(stations.firstWhere((s) => s.id == id)); }
  }
  void route() {
    final p = context.read<Traveler>();
    if (startStation == null || endStation == null || startStation == endStation) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(p.text('İki farklı istasyon seçin.', 'Choose two different stations.')))); return;
    }
    Navigator.push(context, PageRouteBuilder(pageBuilder: (_, animation, secondaryAnimation) => RouteResultPage(startStation: startStation!, endStation: endStation!), transitionDuration: const Duration(milliseconds: 360), transitionsBuilder: (_, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: SlideTransition(position: Tween(begin: const Offset(0, .045), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), child: child))));
  }
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler>(); final t = p.text; final theme = Theme.of(context); final c = theme.colorScheme; final bg = theme.scaffoldBackgroundColor;
    final matches = query.text.trim().isEmpty || endStation != null ? <Station>[] : stations.where((s) => fold(s.name).contains(fold(query.text.trim()))).take(7).toList();
    return Scaffold(body: SafeArea(top: false, bottom: false, child: CustomScrollView(controller: scroll, slivers: [
      SliverToBoxAdapter(child: SizedBox(height: 285, child: Stack(fit: StackFit.expand, children: [
        Image.asset(photos[photo], fit: BoxFit.cover, alignment: photoAlignments[photo], errorBuilder: (_, error, stack) => const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xff8099b3), Color(0xffe0c4a7)])), child: Center(child: Icon(Icons.location_city, size: 100, color: Colors.white54)))),
        // Blend independently blurred copies over the sharp photo, without hard clip boundaries.
        for (final layer in [(3.0, .30, .57), (8.0, .46, .75), (14.0, .62, .92)])
          Positioned.fill(child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: const [Colors.transparent, Colors.transparent, Colors.white, Colors.white],
              stops: [0, layer.$2, layer.$3, 1],
            ).createShader(bounds),
            child: ClipRect(child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: layer.$1, sigmaY: layer.$1, tileMode: TileMode.clamp),
              child: Image.asset(photos[photo], fit: BoxFit.cover, alignment: photoAlignments[photo], errorBuilder: (_, error, stack) => const SizedBox.expand()),
            )),
          )),
        DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black26, Colors.transparent, bg.withValues(alpha: .35), bg], stops: const [0,.32,.62,1]))),
        Positioned(top: MediaQuery.viewPaddingOf(context).top + 18, left: 20, child: Text('metro.', style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800))),
        Positioned(top: MediaQuery.viewPaddingOf(context).top + 60, left: 20, right: 20, child: Text('Ankara · Türkiye', style: theme.textTheme.labelSmall?.copyWith(color: Colors.white, shadows: const [Shadow(color: Colors.black, blurRadius: 5)]))),
        Positioned(bottom: 12, left: 20, right: 20, child: Text(t('Nereye gidiyoruz?', 'Where are we going?'), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
      ]))),
      SliverPadding(padding: EdgeInsets.fromLTRB(16, 0, 16, 100 + MediaQuery.viewPaddingOf(context).bottom), sliver: SliverList.list(children: [
        AnimatedBuilder(animation: glow, builder: (_, child) => Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), gradient: SweepGradient(transform: GradientRotation(glow.value * 2 * pi), colors: [c.outlineVariant,c.outlineVariant,c.primary,c.onSurface,c.outlineVariant], stops: const [0,.72,.86,.94,1])), child: child), child: Material(color: c.surface, borderRadius: BorderRadius.circular(999), child: TextField(controller: query, focusNode: focus, onChanged: (_) => setState(() => endStation = null), decoration: InputDecoration(hintText: t('Varış noktası ara','Search a destination'), prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(tooltip: t('İstasyon seç','Select station'), onPressed: () => pick(false), icon: const Icon(Icons.arrow_upward)), border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 20))))),
        for (final s in matches) ListTile(leading: const Icon(Icons.train_outlined), title: Text(s.name), onTap: () => select(s)),
        if (endStation != null) ...[
          const SizedBox(height: 12),
          Card(child: ListTile(leading: const Icon(Icons.trip_origin), title: Text(t('Başlangıç','From')), subtitle: Text(startStation == null ? t('İstasyon seç','Select station') : name(startStation)), onTap: () => pick(true), trailing: const Icon(Icons.chevron_right))),
          const SizedBox(height: 8), FilledButton.icon(onPressed: route, icon: const Icon(Icons.route), label: Text(t('Rota bul','Find route'))),
        ],
        const SizedBox(height: 26), Row(children: [Expanded(child: Text(t('Metro hatları','Metro lines'), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))), Text(t('5 hat','5 lines'), style: theme.textTheme.bodySmall)]), const SizedBox(height: 12),
        for (int i=0; i<lines.length; i++) ...[
          Card(child: ExpansionTile(leading: SizedBox(width: 42, child: Text(lines[i].name.toUpperCase(), style: theme.textTheme.headlineSmall?.copyWith(color: colors[i], fontWeight: FontWeight.w800))), title: Text(names[i], style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)), subtitle: Text('${stations.where((s) => s.lines.contains(lines[i])).first.name} — ${stations.where((s) => s.lines.contains(lines[i])).last.name}'), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))), children: [for (final (j, s) in stations.where((s) => s.lines.contains(lines[i])).indexed) Stack(children: [Positioned(left: 42, top: j == 0 ? 24 : 0, bottom: j == stations.where((s) => s.lines.contains(lines[i])).length - 1 ? 24 : 0, child: Container(width: 2, color: colors[i])), ListTile(dense: true, contentPadding: const EdgeInsets.only(left: 35,right: 16), leading: Container(color: c.surface, child: Icon(Icons.radio_button_checked, color: colors[i], size: 16)), title: Text(s.name), onTap: () => select(s))])])), const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),
              // UYARI
              Card(
                color: p.dark ? const Color(0xff362d23) : Colors.orange.shade50,
                child: ExpansionTile(
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))),
                  collapsedShape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))),
                  leading: Icon(Icons.warning_amber, color: Colors.orange),
                  title: Text(t("Akıllı Rota Uyarısı", "Route information")),
                  children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Text(
                    t(
                      "Canlı bildirimleri rota sonucunda görebilirsin. Yolculuk süresi ve rota hesabı şimdilik değişmez.",
                      "Live reports appear in route details. Route and travel-time calculations are unchanged.",
                    ),
                  ))],
                ),
              ),

              const SizedBox(height: 20),

              // Real Firestore data replaces the two preview-only charts.
              LiveCrowdingPanel(stations: stations, text: t, english: p.english),

      ])),
    ])));
  }
}
