import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_version.dart';
import 'identity.dart';
import 'traveler.dart';

String authError(Object e, Words t) {
  final code = e is FirebaseAuthException ? e.code : '';
  return switch (code) {
    'invalid-email' => t(
      'E-posta biçimini kontrol edin.',
      'Check the email format.',
    ),
    'email-already-in-use' => t(
      'Bu adresle giriş yapmayı deneyin.',
      'Try signing in with this address.',
    ),
    'invalid-credential' || 'wrong-password' || 'user-not-found' => t(
      'E-posta veya şifre hatalı.',
      'Check your email and password.',
    ),
    'weak-password' => t(
      'Daha güçlü bir şifre seçin.',
      'Choose a stronger password.',
    ),
    'operation-not-allowed' || 'configuration-not-found' => t(
      'Firebase projesinde e-posta ile giriş etkin değil.',
      'Email sign-in is not enabled in Firebase.',
    ),
    'too-many-requests' => t(
      'Çok fazla deneme oldu. Biraz bekleyin.',
      'Too many attempts. Please wait.',
    ),
    'requires-recent-login' => t(
      'Çıkış yapıp yeniden giriş yapın.',
      'Sign out, then sign in again.',
    ),
    _ => t(
      'Hesap hizmetine erişilemedi. Bağlantıyı kontrol edin.',
      'Account service unavailable. Check the connection.',
    ),
  };
}

Future<void> openLogin(BuildContext context) => Navigator.push<void>(
  context,
  MaterialPageRoute(builder: (_) => const LoginPage()),
);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final mail = TextEditingController(text: context.read<Traveler>().email);
  final password = TextEditingController();
  bool create = false, busy = false, hidden = true;
  String? error;
  @override
  void dispose() {
    mail.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit({bool reset = false}) async {
    final p = context.read<Traveler>();
    final t = p.text;
    if (busy) return;
    final address = mail.text.trim();
    if (!validEmail(address)) {
      setState(
        () => error = t(
          'E-posta adresini kontrol edin.',
          'Check your email address.',
        ),
      );
      return;
    }
    if (!reset &&
        (password.text.isEmpty || create && password.text.length < 6)) {
      setState(
        () => error = t(
          'Şifrenizi girin. Yeni şifre en az 6 karakter olmalı.',
          'Enter your password. New passwords need at least 6 characters.',
        ),
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (reset) {
        final auth = await p.connect();
        await auth.sendPasswordResetEmail(email: address);
        if (mounted) {
          message(
            context,
            t(
              'Kayıtlı adres için sıfırlama bağlantısı istendi.',
              'Password reset requested for the registered address.',
            ),
          );
        }
      } else {
        await p.login(address, password.text, create);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => error = authError(e, t));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<Traveler>().text;
    final action = create
        ? t('Hesap oluştur', 'Create account')
        : t('Giriş yap', 'Sign in');
    return Scaffold(
      appBar: AppBar(title: Text(action)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              Icon(
                Icons.account_circle_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                t(
                  'Misafir profiliniz ayrı kalır. Yolculuklar bu tarayıcıda, her hesap için ayrı tutulur.',
                  'Your guest profile stays separate. Trips are saved for each account in this browser.',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: mail,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(labelText: t('E-posta', 'Email')),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: password,
                enabled: !busy,
                obscureText: hidden,
                enableSuggestions: false,
                autocorrect: false,
                onSubmitted: (_) => submit(),
                decoration: InputDecoration(
                  labelText: t('Şifre', 'Password'),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => hidden = !hidden),
                  ),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (!create)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: busy ? null : () => submit(reset: true),
                    child: Text(t('Şifremi unuttum', 'Forgot password')),
                  ),
                ),
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: busy ? null : () => submit(),
                  child: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(action),
                ),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                        create = !create;
                        error = null;
                      }),
                child: Text(
                  create
                      ? t('Mevcut hesapla giriş yap', 'Sign in instead')
                      : t('Yeni hesap oluştur', 'Create an account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void openSettings(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 644),
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: FractionallySizedBox(
          heightFactor: .90,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: const SettingsPage(),
          ),
        ),
      ),
    ),
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool busy = false;
  Future<void> run(Future<void> Function() action, [String? success]) async {
    if (busy) return;
    final t = context.read<Traveler>().text;
    setState(() => busy = true);
    try {
      await action();
      if (mounted && success != null) message(context, success);
    } catch (e) {
      if (mounted) message(context, authError(e, t));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Traveler>();
    final t = p.text;
    final colors = Theme.of(context).colorScheme;
    Widget group(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 8, 8),
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ),
          Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
    Widget row(
      IconData icon,
      String title,
      VoidCallback action, {
      String? subtitle,
      bool danger = false,
    }) => ListTile(
      leading: Icon(icon, color: danger ? colors.error : colors.primary),
      title: Text(title, style: TextStyle(color: danger ? colors.error : null)),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: busy ? null : action,
    );
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(t('Ayarlar', 'Settings')),
        actions: [IconButton(tooltip: t('Kapat', 'Close'), onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(4), child: const SizedBox(height: 4)),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (busy) const LinearProgressIndicator(),
              group(t('Hesap', 'Account'), [
                row(
                  Icons.person_outline,
                  t('Hesap bilgileri', 'Account details'),
                  () => editProfile(context),
                  subtitle: p.email.isEmpty ? p.displayName : p.email,
                ),
                if (!p.signedIn)
                  row(
                    Icons.login,
                    t(
                      'Giriş yap veya hesap oluştur',
                      'Sign in or create an account',
                    ),
                    () => openLogin(context),
                  ),
                if (p.signedIn) ...[
                  if (!p.verified)
                    row(
                      Icons.mark_email_read_outlined,
                      t(
                        'Doğrulama e-postası gönder',
                        'Send verification email',
                      ),
                      () => run(
                        () => p.user!.sendEmailVerification(),
                        t(
                          'Doğrulama bağlantısı gönderildi.',
                          'Verification link sent.',
                        ),
                      ),
                    ),
                  row(
                    Icons.refresh,
                    p.verified
                        ? t('E-posta doğrulandı', 'Email verified')
                        : t('Doğrulamayı kontrol et', 'Check verification'),
                    () => run(p.refresh),
                  ),
                  row(
                    Icons.password,
                    t('Şifreyi değiştir', 'Change password'),
                    () async {
                      if (await confirm(
                            context,
                            t('Şifre sıfırlama', 'Reset password'),
                            p.email,
                            t('Bağlantı gönder', 'Send link'),
                          ) &&
                          mounted) {
                        await run(
                          () => FirebaseAuth.instance.sendPasswordResetEmail(
                            email: p.email,
                          ),
                          t('Bağlantı gönderildi.', 'Link sent.'),
                        );
                      }
                    },
                  ),
                ],
              ]),
              group(t('Görünüm', 'Appearance'), [
                WideSwitchTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(t('Karanlık mod', 'Dark mode')),
                  value: p.dark,
                  onChanged: (v) {
                    p.dark = v;
                    p.save();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(t('Dil', 'Language')),
                  trailing: SizedBox(width: 140, height: 46, child: _LanguageCapsule(english: p.english, onChanged: (v) { p.english = v; p.save(); })),
                ),
              ]),
              group(t('Bildirim merkezinde göster', 'Show in Reports'), [
                for (final kind in ['Yoğunluk', 'Arıza', 'Gecikme'])
                  WideSwitchTile(
                    title: Text(p.typeName(kind)),
                    value: !p.muted.contains(kind),
                    onChanged: (v) {
                      if (v) {
                        p.muted.remove(kind);
                      } else {
                        p.muted.add(kind);
                      }
                      p.save();
                    },
                  ),
              ]),
              group(t('Gizlilik ve güvenlik', 'Privacy & security'), [
                WideSwitchTile(
                  title: Text(t('Yolculuk geçmişi', 'Trip history')),
                  subtitle: Text(
                    t(
                      'Yalnızca tamamladığın rotaları bu tarayıcıda sakla.',
                      'Save trips you mark complete in this browser.',
                    ),
                  ),
                  value: p.record,
                  onChanged: (v) {
                    p.record = v;
                    p.save();
                  },
                ),
                if (p.history.isNotEmpty)
                  row(
                    Icons.history_toggle_off,
                    t('Geçmişi temizle', 'Clear trip history'),
                    () async {
                      if (await confirm(
                            context,
                            t('Geçmiş temizlensin mi?', 'Clear trip history?'),
                            t(
                              'Yolculuk ve mesafe sayaçları sıfırlanır.',
                              'Trip and distance counters will reset.',
                            ),
                            t('Temizle', 'Clear'),
                          ) &&
                          mounted) {
                        p.history.clear();
                        p.save();
                      }
                    },
                  ),
                row(
                  Icons.delete_outline,
                  t('Yerel verileri temizle', 'Clear local data'),
                  () async {
                    if (await confirm(
                          context,
                          t('Yerel veriler silinsin mi?', 'Clear local data?'),
                          t(
                            'Profil, fotoğraf, geçmiş ve tercihler bu tarayıcıdan silinir. Hesap ve paylaşılan bildirimler kalır.',
                            'Deletes the local profile, photo, history and preferences. Your account and shared reports remain.',
                          ),
                          t('Sil', 'Delete'),
                        ) &&
                        mounted) {
                      p.clearLocal();
                    }
                  },
                  danger: true,
                ),
                if (p.signedIn) ...[
                  row(
                    Icons.logout,
                    t('Çıkış yap', 'Sign out'),
                    () => run(p.signOut),
                  ),
                  row(
                    Icons.person_remove_outlined,
                    t('Hesabı sil', 'Delete account'),
                    () async {
                      if (await confirm(
                            context,
                            t(
                              'Hesap kalıcı olarak silinsin mi?',
                              'Permanently delete account?',
                            ),
                            t(
                              'Firebase hesabın ve bu tarayıcıdaki hesap verilerin silinir. Daha önce paylaştığın anonim bildirimler kalır. Bu işlem geri alınamaz.',
                              'Deletes the Firebase account and its data in this browser. Anonymous public reports remain. This cannot be undone.',
                            ),
                            t('Hesabı sil', 'Delete account'),
                          ) &&
                          mounted) {
                        await run(p.deleteAccount);
                      }
                    },
                    danger: true,
                  ),
                ],
              ]),
              Center(
                child: Text(
                  'Metro Asistanı  ·  $appVersion',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class WideSwitchTile extends StatelessWidget {
  final Widget title;
  final Widget? subtitle, secondary;
  final bool value;
  final ValueChanged<bool> onChanged;
  const WideSwitchTile({super.key, required this.title, this.subtitle, this.secondary, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: secondary, title: title, subtitle: subtitle,
    onTap: () => onChanged(!value),
    trailing: SizedBox(width: 64, height: 44, child: Center(child: CupertinoSwitch(value: value, activeTrackColor: Theme.of(context).colorScheme.primary, onChanged: onChanged))),
  );
}

class _LanguageCapsule extends StatelessWidget {
  final bool english;
  final ValueChanged<bool> onChanged;
  const _LanguageCapsule({required this.english, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: c.surfaceContainerHigh, borderRadius: BorderRadius.circular(32)), child: LayoutBuilder(builder: (context, size) => Stack(children: [
      AnimatedAlign(duration: const Duration(milliseconds: 330), curve: Curves.easeOutCubic, alignment: english ? Alignment.centerRight : Alignment.centerLeft, child: Container(width: size.maxWidth / 2, decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(32)))),
      Row(children: [for (final v in [false, true]) Expanded(child: Semantics(selected: v == english, button: true, child: InkWell(borderRadius: BorderRadius.circular(32), onTap: () => onChanged(v), child: Center(child: Text(v ? 'ENG' : 'TR', style: TextStyle(fontWeight: FontWeight.w600, color: v == english ? c.primary : c.onSurfaceVariant))))))]),
    ])));
  }
}
