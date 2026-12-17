import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../profile/traveler.dart';
import '../profile/collections.dart';
import '../profile/settings.dart';
import '../profile/identity.dart';

class ProfilePage extends StatelessWidget {
  final void Function([String? origin]) onPlan;
  const ProfilePage({required this.onPlan, super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler>();
    final t = p.text;
    final c = Theme.of(context).colorScheme;
    void settings() => openSettings(context);
    Future<void> open(Section s) async {
      final id = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => CollectionPage(s)),
      );
      if (context.mounted && id != null) onPlan(id);
    }

    Widget panel(Widget child) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0b173160),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
    Widget stat(IconData icon, String value, String label, Section section) =>
        Expanded(
          child: InkWell(
            onTap: () => open(section),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
              child: Column(
                children: [
                  Icon(icon, size: 21, color: c.primary),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.5,
                      ),
                    ),
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: c.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    Widget divider() => Container(
      height: 42,
      width: 1,
      color: c.onSurface.withValues(alpha: .09),
    );
    Widget shortcut(
      Section s,
      IconData icon,
      Color color,
      int count,
    ) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: IconBox(icon, color),
      title: Text(
        s.title(t),
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(count.toString(), style: TextStyle(color: c.onSurfaceVariant)),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ),
      onTap: () => open(s),
    );
    final verified = p.verified;
    final badge = verified ? const Color(0xff008567) : const Color(0xffb15a00);
    final identity = Column(
      children: [
        SizedBox(
          height: 106,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Semantics(
                button: true,
                label: t('Profil fotoğrafını düzenle', 'Edit profile photo'),
                child: GestureDetector(
                  onTap: () => editProfile(context),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Avatar(p.photo, p.name, size: 96),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          p.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 25,
            letterSpacing: -.7,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          p.email.isEmpty ? t('E-posta eklenmedi', 'No email added') : p.email,
          style: TextStyle(color: c.onSurfaceVariant, fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: settings,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: BoxDecoration(
              color: badge.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  verified ? Icons.verified : Icons.pending_outlined,
                  size: 15,
                  color: c.brightness == Brightness.dark
                      ? Color.lerp(badge, Colors.white, .55)
                      : badge,
                ),
                const SizedBox(width: 5),
                Text(
                  verified
                      ? t('Doğrulandı', 'Verified')
                      : t('Doğrulanmadı', 'Unverified'),
                  style: TextStyle(
                    color: c.brightness == Brightness.dark
                        ? Color.lerp(badge, Colors.white, .55)
                        : badge,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (p.storageError)
          Text(
            t(
              'Tarayıcıya kaydedilemedi. Depolama iznini ve boş alanı kontrol edin.',
              'Could not save. Check browser permissions and available space.',
            ),
            style: TextStyle(color: c.error),
          ),
        const SizedBox(height: 14),
        panel(
          Row(
            children: [
              stat(
                Icons.directions_subway_outlined,
                '${p.history.length}',
                t('Yolculuk', 'Trips'),
                Section.history,
              ),
              divider(),
              stat(
                Icons.route_outlined,
                '${p.number(p.distance)} km',
                t('Mesafe', 'Distance'),
                Section.history,
              ),
              divider(),
              stat(
                Icons.notifications_none_rounded,
                '${p.reports.length}',
                t('Bildirim', 'Reports'),
                Section.reports,
              ),
            ],
          ),
        ),
      ],
    );
    final activity = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                Section.history.title(t),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.35,
                ),
              ),
            ),
            if (p.history.isNotEmpty)
              TextButton(
                onPressed: () => open(Section.history),
                child: Text(t('Tümünü gör', 'See all')),
              ),
          ],
        ),
        const SizedBox(height: 11),
        if (p.history.isEmpty)
          panel(
            InkWell(
              onTap: p.record ? () => onPlan() : settings,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconBox(Icons.history_rounded, c.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.record
                                ? t('Henüz yolculuk yok', 'No trips yet')
                                : t('Geçmiş kapalı', 'History is off'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            p.record
                                ? t('İlk rotanı planla', 'Plan your first trip')
                                : t('Ayarlardan aç', 'Enable in settings'),
                            style: TextStyle(
                              fontSize: 13,
                              color: c.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: c.primary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          for (final trip in p.history.take(2))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SwipeTrip(key: ObjectKey(trip), trip: trip, child: panel(TripRow(trip))),
            ),
        const SizedBox(height: 20),
        panel(
          Column(
            children: [
              shortcut(
                Section.favorites,
                Icons.star_rounded,
                const Color(0xffe89a0d),
                p.favorites.length,
              ),
              Divider(
                height: 1,
                indent: 66,
                endIndent: 18,
                color: c.onSurface.withValues(alpha: .08),
              ),
              shortcut(
                Section.saved,
                Icons.bookmark_rounded,
                c.primary,
                p.saved.length,
              ),
            ],
          ),
        ),
        if (!p.signedIn)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: const StadiumBorder(),
              ),
              onPressed: () => openLogin(context),
              icon: const Icon(Icons.person_outline, size: 20),
              label: Text(
                t(
                  'Giriş yap veya hesap oluştur',
                  'Sign in or create an account',
                ),
              ),
            ),
          ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: LayoutBuilder(
              builder: (context, size) {
                final wide = size.maxWidth >= 800;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 32 : 16,
                    wide ? 24 : 6,
                    wide ? 32 : 16,
                    104 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 96,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            Padding(padding: const EdgeInsets.only(top: 13), child: Text(
                              t('Profil', 'Profile'),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            )),
                            Align(
                              alignment: Alignment.topRight,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _PressIcon(icon: Icons.settings_outlined, label: t('Ayarlar', 'Settings'), action: settings),
                                  _PressIcon(icon: Icons.edit_outlined, label: t('Profili düzenle', 'Edit profile'), action: () => editProfile(context)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 10, child: identity),
                            const SizedBox(width: 42),
                            Expanded(flex: 12, child: activity),
                          ],
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 530),
                          child: Column(
                            children: [
                              identity,
                              const SizedBox(height: 23),
                              activity,
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}


class _PressIcon extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback action;
  const _PressIcon({required this.icon, required this.label, required this.action});
  @override
  State<_PressIcon> createState() => _PressIconState();
}
class _PressIconState extends State<_PressIcon> {
  bool pressed = false;
  void update(bool value) { if (pressed != value) setState(() => pressed = value); }
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: (_) => update(true),
      onPointerUp: (_) => update(false),
      onPointerCancel: (_) => update(false),
      child: AnimatedScale(
        scale: pressed ? .90 : 1,
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 110),
        child: IconButton.filledTonal(
          style: IconButton.styleFrom(backgroundColor: c.surface, foregroundColor: c.onSurface),
          tooltip: widget.label,
          onPressed: widget.action,
          icon: Icon(widget.icon, size: 22),
        ),
      ),
    );
  }
}
