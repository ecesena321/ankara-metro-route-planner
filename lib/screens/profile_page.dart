import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
String _userName = 'Kullanıcı Adı';
String _email = 'ornek@email.com';
  String _membershipStatus = 'Üyelik aktif';
  String _homeStation = 'Kızılay';
  final List<String> _favoriteStations = ['Kızılay', 'AŞTİ', 'Söğütözü'];
  bool _notificationsEnabled = true;
  bool _privacyLocationMask = true;

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _editProfileInfo() async {
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _email);
    String tempMembership = _membershipStatus;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Profil Bilgilerini Düzenle'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Ad Soyad / Kullanıcı Adı',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-posta Adresi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: tempMembership,
                      decoration: const InputDecoration(
                        labelText: 'Üyelik Durumu',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Üyelik aktif',
                          child: Text('Üyelik aktif'),
                        ),
                        DropdownMenuItem(
                          value: 'Öğrenci abonmanı aktif',
                          child: Text('Öğrenci abonmanı aktif'),
                        ),
                        DropdownMenuItem(
                          value: 'Standart hesap',
                          child: Text('Standart hesap'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => tempMembership = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('İptal'),
                ),
                FilledButton(
                  onPressed: () {
                    final newName = nameController.text.trim();
                    final newEmail = emailController.text.trim();
                    setState(() {
                      if (newName.isNotEmpty) _userName = newName;
                      if (newEmail.isNotEmpty) _email = newEmail;
                      _membershipStatus = tempMembership;
                    });
                    Navigator.pop(dialogContext);
                    _showSnack('Profil bilgileri güncellendi.');
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    emailController.dispose();
  }

  Future<void> _editHomeStation() async {
    final controller = TextEditingController(text: _homeStation);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ana Konum / İstasyon'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Başlangıç veya Ana İstasyon',
              hintText: 'Örn: Kızılay, Koru, Batıkent',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) {
                  setState(() => _homeStation = value);
                  _showSnack('Ana konum "$value" olarak kaydedildi.');
                }
                Navigator.pop(dialogContext);
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  Future<void> _manageFavorites() async {
    final newStationController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                            controller: newStationController,
                            decoration: const InputDecoration(
                              labelText: 'Durak adı ekle',
                              hintText: 'Örn: Ulus, ODTÜ',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () {
                            final station = newStationController.text.trim();
                            if (station.isNotEmpty &&
                                !_favoriteStations.contains(station)) {
                              setState(() => _favoriteStations.add(station));
                              setDialogState(() {});
                              newStationController.clear();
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
                        child: Text('Henüz favori durak eklenmedi.'),
                      )
                    else
                      ..._favoriteStations.map(
                        (station) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.train_outlined),
                          title: Text(station),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              setState(() => _favoriteStations.remove(station));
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

    newStationController.dispose();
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
                  'Rota aramalarında hassas konum kaydını sınırlar.',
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
            'Ankara Metro Rota Planlayıcı üzerinden hat ve aktarma bilgilerini görüntüleyebilir, favori duraklarınızı ve ana konumunuzu profil ekranından yönetebilirsiniz.',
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
                        _membershipStatus,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Profili düzenle',
                  onPressed: _editProfileInfo,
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
            onTap: _editProfileInfo,
          ),
          ListTile(
            leading: const Icon(Icons.near_me_outlined),
            title: const Text('Ana konumum'),
            subtitle: Text(_homeStation),
            trailing: const Icon(Icons.chevron_right),
            onTap: _editHomeStation,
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
            onTap: _manageFavorites,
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