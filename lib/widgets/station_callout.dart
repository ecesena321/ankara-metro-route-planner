import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/metro_models.dart';

/// Screen-space geometry, kept separate from the geographic projection so the
/// edge/rotation/resize behavior can be regression tested without map tiles.
class StationCalloutPlacement {
  final Rect card;
  final Offset tip;
  final bool above;
  const StationCalloutPlacement(this.card, this.tip, this.above);
}

StationCalloutPlacement? placeStationCallout({
  required Rect visible,
  required Offset anchor,
  required Size bubble,
  Rect? anchorBounds,
}) {
  const gap = 9.0;
  const markerRadius = 18.0;
  const clearance = markerRadius + gap;
  if (visible.width < bubble.width ||
      visible.height < bubble.height ||
      !(anchorBounds ?? visible).contains(anchor)) {
    return null;
  }
  final aboveBottom = math.min(visible.bottom, anchor.dy - clearance);
  final belowTop = math.max(visible.top, anchor.dy + clearance);
  final above = aboveBottom - bubble.height >= visible.top;
  final below = belowTop + bubble.height <= visible.bottom;
  if (!above && !below) return null;
  final x = (anchor.dx - bubble.width / 2)
      .clamp(visible.left, visible.right - bubble.width)
      .toDouble();
  final y = above
      ? aboveBottom - bubble.height
      : belowTop;
  return StationCalloutPlacement(
    Rect.fromLTWH(x, y, bubble.width, bubble.height),
    Offset(anchor.dx, anchor.dy + (above ? -markerRadius : markerRadius)),
    above,
  );
}

/// A screen-space FlutterMap layer. MapCamera.of subscribes to pan, zoom,
/// rotation and viewport size updates, without rebuilding the tile layer.
class StationCallout extends StatelessWidget {
  final Station station;
  final Map<MetroLine, Color> colors;
  final EdgeInsets reserved;
  final EdgeInsets anchorInsets;

  const StationCallout({
    super.key,
    required this.station,
    required this.colors,
    required this.reserved,
    required this.anchorInsets,
  });

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final point = camera.latLngToScreenPoint(LatLng(station.latitude, station.longitude));
    final anchor = Offset(point.x, point.y);
    final c = Theme.of(context).colorScheme;
    final inherited = DefaultTextStyle.of(context).style;
    final nameStyle = inherited.merge(TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.onSurface, height: 1.2));
    final lineStyle = inherited.merge(TextStyle(fontSize: 11, color: c.onSurfaceVariant, height: 1.3));
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final visible = Rect.fromLTRB(
            reserved.left,
            reserved.top,
            constraints.maxWidth - reserved.right,
            constraints.maxHeight - reserved.bottom,
          );
          final anchorBounds = Rect.fromLTRB(
            anchorInsets.left, anchorInsets.top,
            constraints.maxWidth - anchorInsets.right,
            constraints.maxHeight - anchorInsets.bottom,
          );
          if (visible.width < 96 || visible.height < 80 || !anchorBounds.contains(anchor)) {
            return const SizedBox.expand();
          }
          // Compact for one line, wider for interchange stations and larger
          // accessibility text. TextPainter keeps the card height honest.
          final title = TextPainter(text: TextSpan(text: station.name, style: nameStyle), textDirection: direction, textScaler: scaler)..layout();
          final linePainters = [
            for (final line in station.lines)
              TextPainter(text: TextSpan(text: line.displayName, style: lineStyle), textDirection: direction, textScaler: scaler)..layout(),
          ];
          final preferred = math.max(title.width + 24, linePainters.fold<double>(0, (w, p) => math.max(w, p.width + 38)));
          final width = math.min(visible.width, preferred.clamp(132.0, math.max(132.0, 248.0 * scaler.scale(1))).toDouble());
          title.layout(maxWidth: width - 24);
          for (final p in linePainters) {
            p.layout(maxWidth: width - 38);
          }
          final height = 24.0 + title.height + (linePainters.isEmpty ? 0.0 : 4.0) + linePainters.fold<double>(0.0, (sum, p) => sum + p.height + 2.0);
          title.dispose();
          for (final p in linePainters) {
            p.dispose();
          }
          final placement = placeStationCallout(visible: visible, anchor: anchor, bubble: Size(width, height), anchorBounds: anchorBounds);
          if (placement == null) return const SizedBox.expand();
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _CalloutPointer(placement, c.surface)),
              Positioned.fromRect(
                rect: placement.card,
                child: Semantics(
                  container: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 9, offset: Offset(0, 2))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(station.name, style: nameStyle, textAlign: TextAlign.center),
                          if (station.lines.isNotEmpty) const SizedBox(height: 4),
                          for (final line in station.lines)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(width: 6, height: 6, decoration: BoxDecoration(color: colors[line] ?? c.primary, shape: BoxShape.circle)),
                                  const SizedBox(width: 5),
                                  Flexible(child: Text(line.displayName, style: lineStyle, textAlign: TextAlign.center)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CalloutPointer extends CustomPainter {
  final StationCalloutPlacement placement;
  final Color color;
  _CalloutPointer(this.placement, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = placement.card;
    final x = placement.tip.dx.clamp(rect.left + 17, rect.right - 17).toDouble();
    final y = placement.above ? rect.bottom - 2 : rect.top + 2;
    final path = ui.Path()
      ..moveTo(x - 7, y)
      ..lineTo(placement.tip.dx, placement.tip.dy)
      ..lineTo(x + 7, y)
      ..close();
    canvas.drawShadow(path, const Color(0x26000000), 2, false);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CalloutPointer oldDelegate) =>
      oldDelegate.placement.card != placement.card ||
      oldDelegate.placement.tip != placement.tip ||
      oldDelegate.placement.above != placement.above ||
      oldDelegate.color != color;
}
