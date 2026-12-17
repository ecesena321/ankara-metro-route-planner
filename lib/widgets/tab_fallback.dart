import 'package:flutter/material.dart';

class LocalTabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final bool english;
  final bool compact;
  const LocalTabs({
    super.key,
    required this.index,
    required this.onChanged,
    required this.english,
    this.compact = false,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final names = english
        ? ['Route', 'Map', 'Reports', 'Profile']
        : ['Rota', 'Harita', 'Bildirim', 'Profil'];
    const icons = [
      Icons.route_outlined,
      Icons.map_outlined,
      Icons.notifications_none,
      Icons.person_outline,
    ];
    const filled = [Icons.route, Icons.map, Icons.notifications, Icons.person];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: Color(0x200a2038),
            blurRadius: 14,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, size) => Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 330),
              curve: Curves.easeOutBack,
              alignment: Alignment(-1 + index * 2 / 3, 0),
              child: Container(
                width: size.maxWidth / 4,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
            ),
            Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      label: names[i],
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(32),
                        onTap: () => onChanged(i),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                index == i ? filled[i] : icons[i],
                                size: compact ? 21 : 24,
                                color: index == i
                                    ? colors.primary
                                    : colors.onSurface,
                              ),
                              if (!compact) Text(
                                names[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: index == i
                                      ? colors.primary
                                      : colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

typedef MetroTabs = LocalTabs;
