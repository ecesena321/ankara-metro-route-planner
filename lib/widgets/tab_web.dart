import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'tab_fallback.dart' show LocalTabs;

class MetroTabs extends StatefulWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final bool english;
  final bool compact;
  const MetroTabs({
    super.key,
    required this.index,
    required this.onChanged,
    required this.english,
    this.compact = false,
  });
  @override
  State<MetroTabs> createState() => _MetroTabsState();
}

class _MetroTabsState extends State<MetroTabs> {
  web.HTMLElement? element;
  bool fallback = web.window.customElements.get('metro-tabs') == null;
  String theme = 'light';
  int slot = 72;
  void sync() {
    final el = element;
    if (el == null) return;
    for (final pair in {
      'current': '${widget.index}',
      'data-theme': theme,
      'lang': widget.english ? 'en' : 'tr',
      'slot-width': slot.toString(),
      'compact': widget.compact.toString(),
    }.entries) {
      if (el.getAttribute(pair.key) != pair.value) {
        el.setAttribute(pair.key, pair.value);
      }
    }
  }

  void attach(Object obj) {
    if (!mounted) return;
    final el = element = obj as web.HTMLElement;
    el.addEventListener(
      'metro-select',
      ((web.Event event) {
        final i = int.tryParse(el.getAttribute('data-next') ?? '');
        if (mounted && i != null && i >= 0 && i < 4) widget.onChanged(i);
      }).toJS,
    );
    el.addEventListener(
      'metro-fallback',
      ((web.Event event) {
        if (mounted) setState(() => fallback = true);
      }).toJS,
    );
    sync();
  }

  @override
  Widget build(BuildContext context) {
    if (fallback) {
      return LocalTabs(
        index: widget.index,
        onChanged: widget.onChanged,
        english: widget.english,
        compact: widget.compact,
      );
    }
    theme = Theme.of(context).brightness.name;
    return LayoutBuilder(
      builder: (_, size) {
        slot = ((size.maxWidth - 40) / 4).floor().clamp(48, 96);
        sync();
        return HtmlElementView.fromTagName(
          tagName: 'metro-tabs',
          onElementCreated: attach,
        );
      },
    );
  }
}
