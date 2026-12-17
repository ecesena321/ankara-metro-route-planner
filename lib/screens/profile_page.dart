
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

import '../profile/traveler.dart';
import '../profile/identity.dart';
import 'auth_page.dart';

class _AnkaraMetroStation {
  final String name;
  final String line;
  final double lat;
  final double lng;

  const _AnkaraMetroStation({
    required this.name,
    required this.line,
    required this.lat,
    required this.lng,
  });
}

class ProfilePage extends StatefulWidget {
  final void Function([String? origin]) onPlan;

  const ProfilePage({
    required this.onPlan,
    super.key,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color _pageBg = Color(0xFFFAFAFC);
  static const Color _cardBg = Color(0xFFF3F2F7);
  static const Color _cardBorder = Color(0xFFE5E3EC);
  static const Color _dividerColor = Color(0xFFDCDDE2);
  static const Color _avatarBg = Color(0xFFE2E2E4);
  static const Color _avatarIcon = Color(0xFF5C5D62);
  static const Color _primaryBlue = Color(0xFF4F6084);
  static const Color _accentText = Color(0xFF475B82);
  static const Color _mutedText = Color(0xFF5E6068);
  static const Color _outlineBtnBorder = Color(0xFF8E8F98);
  static const Color _titleColor = Color(0xFF1E1F24);

  static const List<_AnkaraMetroStation> _ankaraStations = [
    _AnkaraMetroStation(name: 'AŞTİ', line: 'Ankaray (A1)', lat: 39.9217, lng: 32.8384),
    _AnkaraMetroStation(name: 'Söğütözü', line: 'M2 Koru', lat: 39.9128, lng: 32.8096),
    _AnkaraMetroStation(name: 'Kızılay', line: 'M1/M2/M4 + Ankaray', lat: 39.9208, lng: 32.8541),
    _AnkaraMetroStation(name: 'Sıhhiye', line: 'M1 Batıkent', lat: 39.9296, lng: 32.8562),
    _AnkaraMetroStation(name: 'Ulus', line: 'M1 Batıkent', lat: 39.9417, lng: 32.8543),
    _AnkaraMetroStation(name: 'Atatürk Kültür Merkezi', line: 'M1/M4', lat: 39.9478, lng: 32.8456),
    _AnkaraMetroStation(name: 'Akköprü', line: 'M1 Batıkent', lat: 39.9562, lng: 32.8304),
    _AnkaraMetroStation(name: 'İvedik', line: 'M1 Batıkent', lat: 39.9614, lng: 32.8176),
    _AnkaraMetroStation(name: 'Yenimahalle', line: 'M1 Batıkent', lat: 39.9668, lng: 32.8058),
    _AnkaraMetroStation(name: 'Demetevler', line: 'M1 Batıkent', lat: 39.9729, lng: 32.7924),
    _AnkaraMetroStation(name: 'Macunköy', line: 'M1 Batıkent', lat: 39.9765, lng: 32.7753),
    _AnkaraMetroStation(name: 'Ostim', line: 'M1 Batıkent', lat: 39.9781, lng: 32.7574),
    _AnkaraMetroStation(name: 'Batıkent', line: 'M1/M3', lat: 39.9812, lng: 32.7347),
    _AnkaraMetroStation(name: 'Necatibey', line: 'M2 Koru', lat: 39.9219, lng: 32.8456),
    _AnkaraMetroStation(name: 'Milli Kütüphane', line: 'M2 Koru', lat: 39.9169, lng: 32.8264),
    _AnkaraMetroStation(name: 'MTA', line: 'M2 Koru', lat: 39.9102, lng: 32.7964),
    _AnkaraMetroStation(name: 'ODTÜ', line: 'M2 Koru', lat: 39.9078, lng: 32.7826),
    _AnkaraMetroStation(name: 'Bilkent', line: 'M2 Koru', lat: 39.9035, lng: 32.7621),
    _AnkaraMetroStation(name: 'Koru', line: 'M2 Koru', lat: 39.8789, lng: 32.6954),
    _AnkaraMetroStation(name: 'OSB-Törekent', line: 'M3', lat: 39.9924, lng: 32.6178),
    _AnkaraMetroStation(name: 'Dışkapı', line: 'M4', lat: 39.9569, lng: 32.8634),
    _AnkaraMetroStation(name: 'Şehitler', line: 'M4', lat: 39.9862, lng: 32.8618),
  ];

  final ScrollController _scrollController = ScrollController();

  String _nearestStationLabel = 'Kızılay';
  String _nearestStationDetail = 'Konuma göre en yakın Ankara metrosu';
  String? _currentUserLocationText;
  bool _isLocating = false;

  final List<String> _favoriteStations = [
    'Kızılay',
    'AŞTİ',
    'Söğütözü',
  ];

  bool _notificationsEnabled = true;
  bool _privacyLocationMask = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _detectNearestStation(showFeedback: false);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  double _distanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRad(double deg) => deg * (math.pi / 180.0);

  Future<void> _detectNearestStation({bool showFeedback = true}) async {
    setState(() {
      _isLocating = true;
      _nearestStationDetail = 'Konumunuz alınıyor ve en yakın metro aranıyor...';
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _applyFallbackStation(
          reason: 'Konum kapalı • Örnek konum (Kızılay)',
          showFeedback: showFeedback,
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _applyFallbackStation(
          reason: 'Konum izni verilmedi • Örnek konum (Kızılay)',
          showFeedback: showFeedback,
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      _AnkaraMetroStation closest = _ankaraStations.first;
      double bestDist = _distanceMeters(
        pos.latitude,
        pos.longitude,
        closest.lat,
        closest.lng,
      );

      for (final station in _ankaraStations.skip(1)) {
        final d = _distanceMeters(
          pos.latitude,
          pos.longitude,
          station.lat,
          station.lng,
        );
        if (d < bestDist) {
          bestDist = d;
          closest = station;
        }
      }

      if (bestDist > 65000) {
        _applyFallbackStation(
          reason: 'Ankara dışı konum • Örnek durak (${closest.name})',
          showFeedback: showFeedback,
        );
        return;
      }

      if (!mounted) return;

      final distText = bestDist >= 1000
          ? '${(bestDist / 1000).toStringAsFixed(1)} km'
          : '${bestDist.round()} m';

      setState(() {
        _isLocating = false;
        _nearestStationLabel = closest.name;
        _nearestStationDetail = '${closest.line} • $distText uzaklıkta';
        _currentUserLocationText = _privacyLocationMask
            ? 'Konum aktif (Gizlilik açık)'
            : '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
      });

      if (showFeedback) {
        _showSnack('En yakın metro: ${closest.name} ($distText)');
      }
    } catch (_) {
      _applyFallbackStation(
        reason: 'Örnek konum • En yakın Ankara metrosu',
        showFeedback: showFeedback,
      );
    }
  }

  void _applyFallbackStation({
    required String reason,
    required bool showFeedback,
  }) {
    if (!mounted) return;
    setState(() {
      _isLocating = false;
      _nearestStationLabel = 'Kızılay';
      _nearestStationDetail = reason;
      _currentUserLocationText = 'Örnek konum (Ankara Merkez)';
    });

    if (showFeedback) {
      _showSnack('En yakın metro: Kızılay (Örnek konum)');
    }
  }

  Future<void> _openAuthPage({required bool register}) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AuthPage(initialRegister: register),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _manageFavorites() async {
    final controller = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Favori Duraklarım'),
              content: SizedBox(
                width: 340,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              labelText: 'Ankara metro durağı ekle',
                              hintText: 'Örn: Koru, Ulus, ODTÜ',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () {
                            final station = controller.text.trim();

                            if (station.isNotEmpty &&
                                !_favoriteStations.contains(station)) {
                              setState(() {
                                _favoriteStations.add(station);
                              });

                              setDialogState(() {});
                              controller.clear();
                            }
                          },
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_favoriteStations.isEmpty)
                      const Text('Henüz favori durak eklenmedi.')
                    else
                      ..._favoriteStations.map(
                        (station) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.train_outlined),
                          title: Text(station),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              setState(() {
                                _favoriteStations.remove(station);
                              });
                              setDialogState(() {});
                            },
                          ),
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

    controller.dispose();
  }

  Future<void> _openPrivacyDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Gizlilik Ayarları'),
              content: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Konum geçmişini gizle'),
                subtitle: const Text(
                  'Rota aramalarında hassas konum kaydını sınırlar.',
                ),
                value: _privacyLocationMask,
                onChanged: (value) {
                  setState(() => _privacyLocationMask = value);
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
            'Ankara Metro Rota Planlayıcı üzerinden yalnızca Ankara '
            'sınırları içindeki metro hatlarını (Ankaray, M1, M2, M3, M4) '
            'görüntüleyebilir, konumunuza en yakın metro istasyonunu '
            'bulabilir ve favori duraklarınızı yönetebilirsiniz.',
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

  Future<void> _confirmLogout() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Çıkış Yap'),
          content: const Text(
            'Oturumu kapatmak istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Çıkış yap'),
            ),
          ],
        );
      },
    );

    if (result == true && mounted) {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        setState(() {});
        _showSnack('Oturum kapatıldı.');
      }
    }
  }

  Widget _buildGuestCircleAvatar() {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        color: _avatarBg,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.person_outline,
        size: 32,
        color: _avatarIcon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final traveler = context.watch<Traveler>();
    final currentUser = FirebaseAuth.instance.currentUser;
    final isSignedIn = currentUser != null || traveler.signedIn;

    final headerName = isSignedIn
        ? (currentUser?.displayName?.trim().isNotEmpty == true
            ? currentUser!.displayName!.trim()
            : traveler.displayName)
        : 'Misafir Kullanıcı';

    final headerSubtitle = isSignedIn
        ? (currentUser?.email ?? traveler.email)
        : 'Henüz giriş yapılmadı';

    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.only(top: 12, bottom: 88),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(
                'Profilim',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: _titleColor,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (isSignedIn) {
                        editProfile(context);
                      } else {
                        _openAuthPage(register: false);
                      }
                    },
                    child: isSignedIn
                        ? Avatar(
                            traveler.photo,
                            headerName,
                            size: 64,
                          )
                        : _buildGuestCircleAvatar(),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          headerName,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: _titleColor,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          headerSubtitle,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: _mutedText,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Kart / Abonman: Sistem tarafından doğrulanır',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: _accentText,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (!isSignedIn) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Hesabınıza giriş yapın',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Profil özelliklerinizi kullanmak için giriş yapabilir veya yeni hesap oluşturabilirsiniz.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: _mutedText,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 38,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => _openAuthPage(register: false),
                        icon: const Icon(Icons.login, size: 17),
                        label: const Text(
                          'Giriş Yap',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: const Color(0xFF2B2D34),
                          side: const BorderSide(
                            color: _outlineBtnBorder,
                            width: 1,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => _openAuthPage(register: true),
                        icon: const Icon(
                          Icons.person_add_alt_1_outlined,
                          size: 17,
                        ),
                        label: const Text(
                          'Hesap Oluştur',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            const Divider(height: 20, thickness: 0.8, color: _dividerColor),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Text(
                'Hesabım',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: _titleColor,
                ),
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.person_outline, color: _titleColor),
              title: const Text(
                'Profil bilgilerim',
                style: TextStyle(fontSize: 15, color: _titleColor),
              ),
              subtitle: Text(
                isSignedIn
                    ? '$headerName • ${currentUser?.email ?? traveler.email}'
                    : 'Misafir Kullanıcı • Henüz giriş yapılmadı',
                style: const TextStyle(fontSize: 13, color: _mutedText),
              ),
              trailing: const Icon(Icons.chevron_right, color: _titleColor),
              onTap: () {
                if (isSignedIn) {
                  editProfile(context);
                } else {
                  _openAuthPage(register: false);
                }
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.my_location_outlined, color: _titleColor),
              title: const Text(
                'Ana konumum',
                style: TextStyle(fontSize: 15, color: _titleColor),
              ),
              subtitle: Text(
                '$_nearestStationLabel — $_nearestStationDetail'
                '${_currentUserLocationText != null ? ' • $_currentUserLocationText' : ''}',
                style: const TextStyle(fontSize: 13, color: _mutedText),
              ),
              trailing: _isLocating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh, color: _titleColor),
              onTap: () => _detectNearestStation(showFeedback: true),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.star_outline, color: _titleColor),
              title: const Text(
                'Favori duraklarım',
                style: TextStyle(fontSize: 15, color: _titleColor),
              ),
              subtitle: Text(
                _favoriteStations.isEmpty
                    ? 'Henüz durak eklenmedi'
                    : _favoriteStations.join(', '),
                style: const TextStyle(fontSize: 13, color: _mutedText),
              ),
              trailing: const Icon(Icons.chevron_right, color: _titleColor),
              onTap: _manageFavorites,
            ),
            const Divider(height: 20, thickness: 0.8, color: _dividerColor),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Text(
                'Uygulama',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: _titleColor,
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              secondary: const Icon(Icons.notifications_none, color: _titleColor),
              title: const Text(
                'Bildirimler',
                style: TextStyle(fontSize: 15, color: _titleColor),
              ),
              subtitle: Text(
                _notificationsEnabled ? 'Açık' : 'Kapalı',
                style: const TextStyle(fontSize: 13, color: _mutedText),
              ),
              activeThumbColor: Colors.white,
              activeTrackColor: _primaryBlue,
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() => _notificationsEnabled = value);
                _showSnack(
                  value ? 'Bildirimler açıldı.' : 'Bildirimler kapatıldı.',
                );
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.shield_outlined, color: _titleColor),
              title: const Text(
                'Gizlilik',
                style: TextStyle(fontSize: 15, color: _titleColor),
              ),
              subtitle: Text(
                _privacyLocationMask
                    ? 'Konum geçmişi gizli'
                    : 'Standart konum paylaşımı',
                style: const TextStyle(fontSize: 13, color: _mutedText),
              ),
              trailing: const Icon(Icons.chevron_right, color: _titleColor),
              onTap: _openPrivacyDialog,
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.help_outline, color: _titleColor),
              title: const Text(
                'Yardım ve destek',
                style: TextStyle(fontSize: 15, color: _titleColor),
              ),
              trailing: const Icon(Icons.chevron_right, color: _titleColor),
              onTap: _openHelpDialog,
            ),
            if (isSignedIn)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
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
      ),
    );
  }
}
