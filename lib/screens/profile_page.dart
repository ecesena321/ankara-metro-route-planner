import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const List<String> _ankaraMetroStations = [
    'Kızılay',
    'Sıhhiye',
    'Ulus',
    'Atatürk Kültür Merkezi',
    'Akköprü',
    'İvedik',
    'Yenimahalle',
    'Demetevler',
    'Hastane',
    'Macunköy',
    'OSTİM',
    'Batıkent',
    'Batı Merkez',
    'Mesa',
    'Botanik',
    'İstanbul Yolu',
    'GOP',
    'Fatih',
    'Harikalar Diyarı',
    'Devlet Mahallesi',
    'Milli Kütüphane',
    'Söğütözü',
    'MTA',
    'ODTÜ',
    'Bilkent',
    'Tarım Bakanlığı-Danıştay',
    'Beytepe',
    'Ümitköy',
    'Çayyolu',
    'Koru',
    'AŞTİ',
    'Emek',
    'Bahçelievler',
    'Beşevler',
    'Anadolu/Anıtkabir',
    'Tandoğan',
    'Maltepe',
    'Demirtepe',
    'Kolej',
    'Kurtuluş',
    'Dikimevi',
  ];

  final String _userName = 'Kullanıcı Adı';
  final String _email = 'ornek@email.com';
  final String _cardSubscriptionInfo = 'Kart / Abonman: Sistem tarafından doğrulanır';

  String _nearestStation = 'Kızılay';
  String _nearestStationStatus = 'Konuma göre en yakın Ankara durağı';
  bool _isLocating = false;

  final List<String> _favoriteStations = ['Kızılay', 'AŞTİ', 'Söğütözü'];
  bool _notificationsEnabled = true;
  bool _privacyLocationMask = true;

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _detectNearestAnkaraStation() async {
    setState(() {
      _isLocating = true;
      _nearestStationStatus = 'En yakın Ankara durağı kontrol ediliyor...';
    });

    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    setState(() {
      _isLocating = false;
      _nearestStation = 'Kızılay';
      _nearestStationStatus = 'Mevcut konuma göre en yakın durak';
    });
    _showSnack('En yakın Ankara durağı: $_nearestStation');
  }

  Future<void> _manageFavoriteAnkaraStations() async {
    String selectedStation = _ankaraMetroStations.first;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Favori Duraklarım (Ankara)'),
              content: SizedBox(
                width: 350,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedStation,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Ankara durağı seç',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: _ankaraMetroStations
                                .map(
                                  (station) => DropdownMenuItem<String>(
                                    value: station,
                                    child: Text(
                                      station,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() => selectedStation = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () {
                            if (!_favoriteStations.contains(selectedStation)) {
                              setState(() => _favoriteStations.add(selectedStation));
                              setDialogState(() {});
                            }
                          },
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_favoriteStations.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Henüz favori Ankara durağı eklenmedi.'),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: ListView(
                          shrinkWrap: true,
                          children: _favoriteStations
                              .map(
                                (station) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.train_outlined),
                                  title: Text(station),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () {
                                      setState(
                                        () => _favoriteStations.remove(station),
                                      );
                                      setDialogState(() {});
                                    },
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Kapat'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openPrivacyDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Gizlilik Ayarları'),
              content: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Konum geçmişini gizle'),
                subtitle: const Text(
                  'Ankara içi rota aramalarında konum geçmişini sınırlar.',
                ),
                value: _privacyLocationMask,
                onChanged: (val) {
                  setState(() => _privacyLocationMask = val);
                  setDialogState(() {});
                },
              ),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Tamam'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openHelpDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Yardım ve Destek'),
          content: const Text(
            'Ankara Metro Rota Planlayıcı üzerinden yalnızca Ankara metro ve Ankaray duraklarını yönetebilir, en yakın durağı kontrol edebilir ve favori duraklarınızı düzenleyebilirsiniz.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Anladım'),
            ),
          ],
        );
      },
    );
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Çıkış Yap'),
          content: const Text('Oturumu kapatmak istediğinize emin misiniz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(dialogContext);
                _showSnack('Çıkış işlemi tetiklendi.');
              },
              child: const Text('Çıkış yap'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilim'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.person_outline,
                    size: 32,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _email,
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _cardSubscriptionInfo,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'Hesabım',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profil bilgilerim'),
            subtitle: Text('$_userName • $_email'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showSnack(_cardSubscriptionInfo),
          ),
          ListTile(
            leading: const Icon(Icons.my_location_outlined),
            title: const Text('Ana konumum'),
            subtitle: Text('$_nearestStation — $_nearestStationStatus'),
            trailing: _isLocating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onTap: _detectNearestAnkaraStation,
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Favori duraklarım'),
            subtitle: Text(
              _favoriteStations.isEmpty
                  ? 'Henüz durak eklenmedi'
                  : _favoriteStations.join(', '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _manageFavoriteAnkaraStations,
          ),
          const Divider(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'Uygulama',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_none),
            title: const Text('Bildirimler'),
            subtitle: Text(_notificationsEnabled ? 'Açık' : 'Kapalı'),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() => _notificationsEnabled = value);
              _showSnack(
                value ? 'Bildirimler açıldı.' : 'Bildirimler kapatıldı.',
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.shield_outlined),
            title: const Text('Gizlilik'),
            subtitle: Text(
              _privacyLocationMask
                  ? 'Konum geçmişi gizli'
                  : 'Standart konum paylaşımı',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openPrivacyDialog,
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Yardım ve destek'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openHelpDialog,
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Çıkış yap',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }
}