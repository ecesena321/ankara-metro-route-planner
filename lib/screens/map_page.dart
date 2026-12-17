import 'package:provider/provider.dart';

import '../profile/traveler.dart';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/ankara_metro_data.dart';
import '../core/metro_models.dart';
import '../widgets/station_callout.dart';

class MapPage extends StatefulWidget {
  final List<String> routeIds;
  final RouteResult? route;
  final bool animateArrival;

  const MapPage({super.key, this.routeIds = const [], this.route, this.animateArrival = false});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with SingleTickerProviderStateMixin {
  final MapController camera = MapController();
  late final AnimationController flight = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
  @override
  void dispose() { flight.dispose(); camera.dispose(); super.dispose(); }
  void arrive(CameraFit fit) {
    if (!mounted || !widget.animateArrival || MediaQuery.disableAnimationsOf(context)) return;
    final start = camera.camera;
    final target = fit.fit(start);
    flight.addListener(() {
      final t = Curves.easeInOutCubic.transform(flight.value);
      camera.move(LatLng(start.center.latitude + (target.center.latitude-start.center.latitude)*t, start.center.longitude + (target.center.longitude-start.center.longitude)*t), start.zoom + (target.zoom-start.zoom)*t);
    });
    flight.forward();
  }
  bool active = false, cleared = false, confirming = false;
  String? selectedStation;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler?>();
    final t = p?.text ?? turkish;
    final network = AnkaraMetroNetwork.build();
    final stations = network.stations.values;
    LatLng point(String id) {
      final station = network.stations[id]!;
      return LatLng(station.latitude, station.longitude);
    }

    final routePoints = cleared ? <LatLng>[] : widget.routeIds.map(point).toList();
    final hasRoute = routePoints.isNotEmpty;
    final root = ModalRoute.of(context)?.isFirst == true;
    final c = Theme.of(context).colorScheme;
    final safe = MediaQuery.viewPaddingOf(context);
    final bottomControls = (root ? 90.0 : 12.0) + safe.bottom;
    final selected = network.stations[selectedStation];
    const colors = {
      MetroLine.a1: Colors.red,
      MetroLine.m1: Colors.blue,
      MetroLine.m2: Colors.green,
      MetroLine.m3: Colors.orange,
      MetroLine.m4: Colors.purple,
    };
    final bounds = routePoints.isEmpty
        ? network.stations.keys.map(point).toList()
        : routePoints;
    final fit = CameraFit.coordinates(coordinates: bounds, padding: EdgeInsets.fromLTRB(32 + safe.left, 32 + safe.top, 32 + safe.right, 32 + bottomControls + (hasRoute ? 76 : 0)), maxZoom: 16);
    final animate = widget.animateArrival && !MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: FlutterMap(
        mapController: camera,
        options: MapOptions(
          onMapReady: () { if (animate) WidgetsBinding.instance.addPostFrameCallback((_) => arrive(fit)); },
          initialCameraFit: bounds.length > 1 && !animate
              ? CameraFit.coordinates(
                  coordinates: bounds,
                  padding: EdgeInsets.fromLTRB(32 + safe.left, 32 + safe.top, 32 + safe.right, 32 + bottomControls + (hasRoute ? 76 : 0)),
                  maxZoom: 16,
                )
              : null,
          initialCenter: bounds.first,
          initialZoom: animate ? 11 : 15,
          maxZoom: 19,
          onTap: (_, _) { if (selectedStation != null) { setState(() => selectedStation = null); } },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.metro',
          ),

          PolylineLayer(
            polylines: [
              for (final edges in network.adjacencyList.values)
                for (final edge in edges)
                  if (edge.type == ConnectionType.rail &&
                      edge.fromStationId.compareTo(edge.toStationId) < 0)
                    Polyline(
                      points: [
                        point(edge.fromStationId),
                        point(edge.toStationId),
                      ],
                      color: colors[edge.line]!,
                      strokeWidth: 5,
                    ),
              if (routePoints.length > 1)
                Polyline(
                  points: routePoints,
                  color: Colors.black,
                  strokeWidth: 8,
                ),
            ],
          ),

          MarkerLayer(
            markers: [...stations.where((s) => s.id != selectedStation), ?selected].map((station) {
              return Marker(
                point: LatLng(station.latitude, station.longitude),
                width: 40,
                height: 40,
                child: Semantics(button: true, label: station.name, selected: selectedStation == station.id, child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => selectedStation = station.id),
                  child: Center(child: AnimatedContainer(duration: const Duration(milliseconds: 180), width: selectedStation == station.id ? 34 : 25, height: selectedStation == station.id ? 34 : 25,
                    decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle, border: Border.all(color: colors[(station.lines.isEmpty ? MetroLine.none : station.lines.first)] ?? c.primary, width: selectedStation == station.id ? 3 : 1), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 3)]),
                    child: Icon(Icons.train, color: colors[(station.lines.isEmpty ? MetroLine.none : station.lines.first)] ?? c.primary, size: 18))),
                )),
              );
            }).toList(),
          ),
          if (selected != null)
            StationCallout(
              station: selected,
              colors: colors,
              anchorInsets: EdgeInsets.fromLTRB(
                safe.left, safe.top, safe.right,
                bottomControls + (hasRoute ? 76 : 0),
              ),
              reserved: EdgeInsets.fromLTRB(
                safe.left + 8,
                safe.top + (root ? 8 : 60),
                safe.right + 8,
                bottomControls + (hasRoute ? 76 : 0) + 30,
              ),
            ),
        ],
      )),
      if (!root) Positioned(top: 8, left: 12, child: SafeArea(child: FloatingActionButton.small(
        heroTag: 'mapBack', backgroundColor: c.surface, foregroundColor: c.onSurface,
        onPressed: () => Navigator.pop(context), child: const Icon(Icons.arrow_back),
      ))),
      Positioned(right: 8 + safe.right, bottom: bottomControls + (hasRoute ? 76 : 0),
        child: Material(color: c.surface, borderRadius: BorderRadius.circular(18),
          child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => showDialog<void>(context: context, builder: (ctx) => AlertDialog(
            title: Text(t('Harita bilgileri', 'Map information')),
            content: const SelectableText('© OpenStreetMap contributors\nhttps://www.openstreetmap.org/copyright'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('Kapat', 'Close')))],
          )), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.info_outline, size: 16), SizedBox(width: 4), Text('© OpenStreetMap', style: TextStyle(fontSize: 10))])))),
      ),
      if (hasRoute) Positioned(left: 12 + safe.left, right: 12 + safe.right, bottom: bottomControls,
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Material(
          color: c.surface, elevation: 3, borderRadius: BorderRadius.circular(24),
          child: Padding(padding: const EdgeInsets.all(10), child: LayoutBuilder(builder: (context, constraints) => Row(children: [
            Expanded(child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: active ? const Color(0xffb74747) : const Color(0xff1765d9), foregroundColor: Colors.white, minimumSize: const Size(0, 48)),
              onPressed: () {
                if (active) {
                  if (widget.route != null) { p?.complete(widget.route!); }
                  setState(() { active = false; confirming = false; });
                } else { setState(() { active = true; confirming = false; }); }
              }, icon: Icon(active ? Icons.stop_rounded : Icons.play_arrow_rounded),
              label: FittedBox(fit: BoxFit.scaleDown, child: Text(active ? t('Yolculuğu bitir', 'End trip') : t('Rotayı başlat', 'Start route'))),
            )), const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic,
              width: confirming ? (constraints.maxWidth - 8) / 2 : 48,
              height: 48, clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(color: c.surfaceContainerHighest, borderRadius: BorderRadius.circular(16)),
              child: LayoutBuilder(builder: (context, size) => confirming && size.maxWidth >= 110
                ? Row(children: [
                    IconButton(tooltip: t('İptal', 'Cancel'), onPressed: () => setState(() => confirming = false), icon: const Icon(Icons.close)),
                    Expanded(child: FilledButton(style: FilledButton.styleFrom(backgroundColor: const Color(0xffb74747), foregroundColor: Colors.white, padding: EdgeInsets.zero), onPressed: () => setState(() { active = false; cleared = true; confirming = false; }), child: FittedBox(fit: BoxFit.scaleDown, child: Text(t('Temizle', 'Clear'))))),
                  ])
                : IconButton(tooltip: t('Rotayı temizle', 'Clear route'), onPressed: () => setState(() => confirming = !confirming), icon: Icon(confirming ? Icons.close : Icons.delete_outline))),
            ),
          ]))),
        ))),
      ),
      ]),
    );
  }
}
