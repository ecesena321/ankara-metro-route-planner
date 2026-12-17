import 'dart:js_interop';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

/// Custom-element embedding does not supply safe-area/keyboard insets in
/// Flutter 3.47. Preserve the normal MediaQuery on all other platforms.
class MetroViewport extends StatefulWidget {
  final Widget child;
  const MetroViewport({super.key, required this.child});

  @override
  State<MetroViewport> createState() => _MetroViewportState();
}

class _MetroViewportState extends State<MetroViewport> {
  late final JSFunction _listener;

  @override
  void initState() {
    super.initState();
    _listener = ((web.Event event) {
      if (mounted) setState(() {});
    }).toJS;
    web.window.addEventListener('metro-viewport-change', _listener);
  }

  @override
  void dispose() {
    web.window.removeEventListener('metro-viewport-change', _listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final host = web.document.getElementById('metro-flutter-host');
    if (host?.getAttribute('data-active') != 'true') return widget.child;
    final values = (host?.getAttribute('data-insets') ?? '').split(',').map(double.tryParse).toList();
    if (values.length != 5 || values.any((v) => v == null || !v.isFinite || v < 0)) return widget.child;
    final base = MediaQuery.of(context);
    final safe = EdgeInsets.fromLTRB(values[3]!, values[0]!, values[1]!, values[2]!);
    final keyboard = math.max(base.viewInsets.bottom, values[4]!).clamp(0.0, math.max(0.0, base.size.height - 1)).toDouble();
    final insets = base.viewInsets.copyWith(bottom: keyboard);
    return MediaQuery(
      data: base.copyWith(
        viewPadding: safe,
        viewInsets: insets,
        padding: EdgeInsets.fromLTRB(
          math.max(0.0, safe.left - insets.left),
          math.max(0.0, safe.top - insets.top),
          math.max(0.0, safe.right - insets.right),
          math.max(0.0, safe.bottom - insets.bottom),
        ),
      ),
      child: widget.child,
    );
  }
}
