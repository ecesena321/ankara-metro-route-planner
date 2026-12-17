import '../widgets/floating_sheet.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'browser_stub.dart' if (dart.library.js_interop) 'browser_web.dart';
import 'traveler.dart';

class Avatar extends StatelessWidget {
  final String photo, name;
  final double size;
  const Avatar(this.photo, this.name, {this.size = 88, super.key});
  @override
  Widget build(BuildContext context) {
    Uint8List? bytes;
    try {
      if (photo.isNotEmpty) bytes = base64Decode(photo);
    } catch (_) {}
    final dark = Theme.of(context).brightness == Brightness.dark;
    final placeholder = Icon(Icons.person_outline_rounded,
        size: size * .55, color: dark ? Colors.white : Colors.black);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: dark ? Colors.white24 : Colors.black12),
      ),
      child: ClipOval(
        child: ColoredBox(
          color: dark ? const Color(0xff292929) : const Color(0xfff2f2f2),
          child: Center(
            child: bytes == null
                ? placeholder
                : Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    width: size,
                    height: size,
                    errorBuilder: (_, _, _) => placeholder,
                  ),
          ),
        ),
      ),
    );
  }
}

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String description,
  String action,
) async {
  final t = context.read<Traveler>().text;
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t('Vazgeç', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

Future<void> editProfile(BuildContext context) async {
  await showFloatingSheet<void>(context, const _Edit());
}

class _Edit extends StatefulWidget {
  const _Edit();
  @override
  State<_Edit> createState() => _EditState();
}

class _EditState extends State<_Edit> {
  final form = GlobalKey<FormState>();
  late final profile = context.read<Traveler>();
  late final String owner;
  @override
  void initState() {
    super.initState();
    owner = profile.storageKey;
  }

  late final fullName = TextEditingController(
    text: profile.name.isEmpty
        ? (profile.user?.displayName ?? '')
        : profile.name,
  );
  late final email = TextEditingController(text: profile.email);
  late String photo = profile.photo;
  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = profile.text;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t('Profili düzenle', 'Edit profile'),
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              Avatar(photo, fullName.text, size: 76),
              if (kIsWeb)
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () async {
                        try {
                          final data = await pickPhoto();
                          if (mounted && data.isNotEmpty) {
                            setState(() => photo = data);
                          }
                        } catch (_) {
                          if (context.mounted) {
                            message(
                              context,
                              t(
                                '8 MB altında JPG, PNG veya WebP seçin.',
                                'Choose a JPG, PNG or WebP under 8 MB.',
                              ),
                            );
                          }
                        }
                      },
                      child: Text(t('Fotoğraf seç', 'Choose photo')),
                    ),
                    if (photo.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(() => photo = ''),
                        child: Text(t('Kaldır', 'Remove')),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: fullName,
                decoration: InputDecoration(
                  labelText: t('Ad soyad', 'Full name'),
                  counterText: '',
                ),
                maxLength: 64,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: email,
                readOnly: profile.signedIn,
                maxLength: 254,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: t('E-posta', 'Email'),
                  counterText: '',
                  suffixIcon: profile.signedIn
                      ? const Icon(Icons.lock_outline)
                      : null,
                ),
                validator: (v) => v!.trim().isNotEmpty && !validEmail(v.trim())
                    ? t('Geçerli bir e-posta girin.', 'Enter a valid email.')
                    : null,
              ),
              const SizedBox(height: 12),
              Text(
                t(
                  'Profil düzenlemeleri bu tarayıcıda saklanır.',
                  'Profile edits are saved in this browser.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    if (!form.currentState!.validate()) return;
                    if (owner == profile.storageKey) {
                      profile.updateInfo(fullName.text, email.text, photo);
                    }
                    Navigator.pop(context);
                  },
                  child: Text(t('Kaydet', 'Save')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool validEmail(String value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
