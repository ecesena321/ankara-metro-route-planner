import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/report_insights.dart';

Color densityColor(ReportDensity level) => switch (level) {
  ReportDensity.low => const Color(0xff32aa76),
  ReportDensity.medium => const Color(0xffdba22e),
  ReportDensity.high => const Color(0xffe35c60),
};

class DensitySelector extends StatelessWidget {
  const DensitySelector({super.key, required this.value, required this.onChanged,
    required this.english, this.enabled = true});
  final ReportDensity value;
  final ValueChanged<ReportDensity> onChanged;
  final bool english, enabled;

  void select(ReportDensity next) {
    if (!enabled || next == value) return;
    HapticFeedback.selectionClick();
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero : const Duration(milliseconds: 400);
    final selectedColor = densityColor(value);
    final text = english ? 'How crowded is the station?' : 'İstasyon ne kadar yoğun?';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      SizedBox(height: 142, child: LayoutBuilder(builder: (context, bounds) {
        final width = (bounds.maxWidth - 16) / 3.6;
        return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (final level in ReportDensity.values)
            Builder(builder: (context) {
              final active = value == level;
              final color = densityColor(level);
              final foreground = Color.lerp(c.onSurfaceVariant, color, active ? 1 : .52)!;
              return Semantics(button: true, selected: active, enabled: enabled,
                label: level.label(english), child: GestureDetector(
                  key: ValueKey('density-card-${level.value}'),
                  onTap: enabled ? () => select(level) : null,
                  child: AnimatedContainer(duration: duration, curve: Curves.easeOutCubic,
                    width: width * (active ? 1.6 : 1), height: active ? 140 : 96,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
                      color: Color.lerp(c.surface, color, active ? .13 : .045),
                      border: Border.all(color: Color.lerp(c.outlineVariant, color, active ? 1 : .22)!)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      AnimatedScale(scale: active ? 1.12 : .85, duration: duration,
                        child: SizedBox(width: 48, height: 35,
                          child: FittedBox(child: Row(mainAxisSize: MainAxisSize.min, children: [
                            for (var i = 0; i < level.value; i++) Icon(Icons.person_rounded, color: foreground, size: 23),
                          ])))),
                      const SizedBox(height: 8),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: FittedBox(fit: BoxFit.scaleDown,
                        child: AnimatedDefaultTextStyle(duration: duration,
                          style: TextStyle(fontSize: active ? 16 : 13, fontWeight: FontWeight.w700, color: foreground),
                          child: Text(level.label(english))))),
                    ]),
                  ),
                ));
            }),
        ]);
      })),
      const SizedBox(height: 14),
      // Native Slider supplies keyboard, accessibility and drag semantics. The
      // custom round thumb follows the three stops and cards animate in sync.
      Container(height: 50, decoration: BoxDecoration(color: c.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30)), child: LayoutBuilder(builder: (context, bounds) {
          final inset = ((bounds.maxWidth - 16) * 2 / 9 - 21).clamp(0.0, bounds.maxWidth / 4).toDouble();
          return Padding(padding: EdgeInsets.symmetric(horizontal: inset), child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 2, trackShape: const RoundedRectSliderTrackShape(), activeTrackColor: Colors.transparent, inactiveTrackColor: Colors.transparent,
          thumbColor: selectedColor, thumbShape: const _DensityThumb(),
          overlayShape: SliderComponentShape.noOverlay,
          tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 3),
          activeTickMarkColor: c.outline, inactiveTickMarkColor: c.outline,
          showValueIndicator: ShowValueIndicator.never,
        ),
        child: Slider(key: const ValueKey('density-slider'), min: 1, max: 3, divisions: 2,
          value: value.value.toDouble(),
          semanticFormatterCallback: (v) => ReportDensity.values[v.round() - 1].label(english),
          onChanged: enabled ? (v) => select(ReportDensity.values[v.round() - 1]) : null),
      ));
      })),
      const SizedBox(height: 8),
      Text(english ? '${value.label(true)} crowding selected' : '${value.label(false)} yoğunluk seçildi',
        textAlign: TextAlign.center, style: TextStyle(color: c.onSurfaceVariant, fontSize: 12)),
    ]);
  }
}

class _DensityThumb extends SliderComponentShape {
  const _DensityThumb();
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(42, 42);
  @override
  void paint(PaintingContext context, Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete, required TextPainter labelPainter,
    required RenderBox parentBox, required SliderThemeData sliderTheme,
    required TextDirection textDirection, required double value,
    required double textScaleFactor, required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center.translate(0, 2), 20, Paint()..color = Colors.black12);
    final color = sliderTheme.thumbColor ?? Colors.grey;
    canvas.drawCircle(center, 19, Paint()..color = Color.lerp(Colors.grey, color, enableAnimation.value)!);
    final path = Path()
      ..moveTo(center.dx - 5, center.dy - 4)..lineTo(center.dx - 9, center.dy)..lineTo(center.dx - 5, center.dy + 4)
      ..moveTo(center.dx + 5, center.dy - 4)..lineTo(center.dx + 9, center.dy)..lineTo(center.dx + 5, center.dy + 4);
    canvas.drawPath(path, Paint()..color = Colors.white..style = PaintingStyle.stroke
      ..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
  }
}
