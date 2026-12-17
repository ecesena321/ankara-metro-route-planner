import 'package:flutter/material.dart';

Future<T?> showFloatingSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(10, 8, 10,
            MediaQuery.viewPaddingOf(ctx).bottom + 10),
        child: Material(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 10),
            Container(width: 36, height: 4, decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.onSurfaceVariant.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(4))),
            Flexible(child: child),
          ]),
        ),
      ),
    );
