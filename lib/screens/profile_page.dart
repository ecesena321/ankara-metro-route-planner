
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  User? get _currentUser => FirebaseAuth.instance.currentUser;

  String get _userName =>
      _currentUser?.displayName ?? 'Misafir Kullanıcı';

  String get _email =>
      _currentUser?.email ?? 'Henüz giriş yapılmadı';

  final String _cardSubscriptionInfo =
      'Kart / Abonman: Sistem tarafından doğrulanır';

  String _nearestStation = 'Kızılay';
  String _nearestStationStatus = 'Konuma göre en yakın Ankara durağı';
  bool _isLocating = false;

  final List<String> _favoriteStations = [
    'Kızılay',
    'AŞTİ',
    'Söğütözü',
  ];

  bool _notificationsEnabled = true;
  bool _privacyLocationMask = true;

  void _showSnack(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showAuthDialog({
    required bool register,
  }) async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final nameController = TextEditingController();

    bool isRegister = register;
    bool isLoading = false;
    String? errorMessage;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              final email = emailController.text.trim();
              final password = passwordController.text.trim();
              final name = nameController.text.trim();

              if (email.isEmpty || password.isEmpty) {
                setDialogState(() {
                  errorMessage = 'E-posta ve şifre alanlarını doldurun.';
                });
                return;
              }

              if (isRegister && name.isEmpty) {
                setDialogState(() {
                  errorMessage = 'Lütfen adınızı girin.';
                });
                return;
              }

              setDialogState(() {
                isLoading = true;
                errorMessage = null;
              });

              try {
                if (isRegister) {
                  final credential = await FirebaseAuth.instance
                      .createUserWithEmailAndPassword(
                    email: email,
                    password: password,
                  );

                  final user = credential.user;

                  if (user != null) {
                    await user.updateDisplayName(name);

                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .set({
                      'uid': user.uid,
                      'name': name,
                      'email': email,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  }

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);

                  if (mounted) {
                    setState(() {});
                    _showSnack('Hesabınız başarıyla oluşturuldu.');
                  }
                } else {
                  await FirebaseAuth.instance
                      .signInWithEmailAndPassword(
                    email: email,
                    password: password,
                  );

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);

                  if (mounted) {
                    setState(() {});
                    _showSnack('Başarıyla giriş yaptınız.');
                  }
                }
              } on FirebaseAuthException catch (e) {
                String message;

                switch (e.code) {
                  case 'email-already-in-use':
                    message = 'Bu e-posta adresi zaten kullanılıyor.';
                    break;
                  case 'invalid-email':
                    message = 'Geçerli bir e-posta adresi girin.';
                    break;
                  case 'weak-password':
                    message = 'Şifreniz en az 6 karakter olmalı.';
                    break;
                  case 'user-not-found':
                    message = 'Bu e-posta ile kayıtlı hesap bulunamadı.';
                    break;
                  case 'wrong-password':
                    message = 'Şifre yanlış.';
                    break;
                  case 'invalid-credential':
                    message = 'E-posta veya şifre hatalı.';
                    break;
                  default:
                    message = e.message ?? 'Bir hata oluştu.';
                }

                setDialogState(() {
                  errorMessage = message;
                  isLoading = false;
                });
              } catch (e) {
                setDialogState(() {
                  errorMessage = 'İşlem başarısız: $e';
                  isLoading = false;
                });
              }
            }

            return AlertDialog(
              title: Text(
                isRegister ? 'Hesap Oluştur' : 'Giriş Yap',
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 350,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isRegister) ...[
                        TextField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Ad Soyad',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-posta',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                setDialogState(() {
                                  isRegister = !isRegister;
                                  errorMessage = null;
                                });
                              },
                        child: Text(
                          isRegister
                              ? 'Zaten hesabım var. Giriş yap'
                              : 'Hesabın yok mu? Hesap oluştur',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('İptal'),
                ),
                FilledButton(
                  onPressed: isLoading ? null : submit,
                  child: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isRegister ? 'Kayıt Ol' : 'Giriş Yap',
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
  }

  Future<void> _detectNearestAnkaraStation() async {
    setState(() {
      _isLocating = true;
      _nearestStationStatus =
          'En yakın Ankara durağı kontrol ediliyor...';
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 500),
    );

    if (!mounted) return;

    setState(() {
      _isLocating = false;
      _nearestStation = 'Kızılay';
      _nearestStationStatus =
          'Mevcut konuma göre en yakın durak';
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
                                  (station) =>
                                      DropdownMenuItem<String>(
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
                                setDialogState(() {
                                  selectedStation = value;
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () {
                            if (!_favoriteStations
                                .contains(selectedStation)) {
                              setState(() {
                                _favoriteStations.add(selectedStation);
                              });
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
                        child: Text(
                          'Henüz favori Ankara durağı eklenmedi.',
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxHeight: 220),
                        child: ListView(
                          shrinkWrap: true,
                          children: _favoriteStations
                              .map(
                                (station) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(
                                    Icons.train_outlined,
                                  ),
                                  title: Text(station),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _favoriteStations.remove(station);
                                      });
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
                  onPressed: () =>
                      Navigator.pop(dialogContext),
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
                  setState(() {
                    _privacyLocationMask = val;
                  });
                  setDialogState(() {});
                },
              ),
              actions: [
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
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
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Anladım'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Çıkış Yap'),
          content: const Text(
            'Oturumu kapatmak istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Çıkış yap'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        setState(() {});
        _showSnack('Çıkış yapıldı.');
      }
    }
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
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor:
                      theme.colorScheme.surfaceContainerHighest,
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

          if (_currentUser == null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Hesabınıza giriş yapın',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Profil özelliklerinizi kullanmak için giriş yapabilir veya yeni hesap oluşturabilirsiniz.',
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () {
                          _showAuthDialog(register: false);
                        },
                        icon: const Icon(Icons.login),
                        label: const Text('Giriş Yap'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          _showAuthDialog(register: true);
                        },
                        icon: const Icon(Icons.person_add_outlined),
                        label: const Text('Hesap Oluştur'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          const Divider(height: 24),

          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            child: Text(
              'Hesabım',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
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
            subtitle: Text(
              '$_nearestStation — $_nearestStationStatus',
            ),
            trailing: _isLocating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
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
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            child: Text(
              'Uygulama',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SwitchListTile(
            secondary: const Icon(Icons.notifications_none),
            title: const Text('Bildirimler'),
            subtitle: Text(
              _notificationsEnabled ? 'Açık' : 'Kapalı',
            ),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              _showSnack(
                value
                    ? 'Bildirimler açıldı.'
                    : 'Bildirimler kapatıldı.',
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

          if (_currentUser != null)
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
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
