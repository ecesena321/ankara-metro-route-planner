
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthPage extends StatefulWidget {
  final bool initialRegister;

  const AuthPage({
    super.key,
    this.initialRegister = false,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  late bool _isRegister;
  bool _loading = false;

  static const Color primaryBlue = Color(0xFF4F6084);

  @override
  void initState() {
    super.initState();
    _isRegister = widget.initialRegister;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty ||
        (_isRegister && name.isEmpty)) {
      _showError('Lütfen tüm alanları doldurun.');
      return;
    }

    setState(() => _loading = true);

    try {
      final auth = FirebaseAuth.instance;

      if (_isRegister) {
        final credential =
            await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        await credential.user?.updateDisplayName(name);
        await credential.user?.reload();
      } else {
        await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isRegister
                ? 'Hesabınız oluşturuldu.'
                : 'Giriş başarılı.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } on FirebaseAuthException catch (e) {
      String message = 'Bir hata oluştu.';

      switch (e.code) {
        case 'email-already-in-use':
          message = 'Bu e-posta zaten kullanılıyor.';
          break;
        case 'invalid-email':
          message = 'E-posta adresi geçersiz.';
          break;
        case 'weak-password':
          message = 'Şifre en az 6 karakter olmalı.';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'E-posta veya şifre hatalı.';
          break;
        case 'network-request-failed':
          message = 'İnternet bağlantınızı kontrol edin.';
          break;
      }

      _showError(message);
    } catch (e) {
      _showError('Bir hata oluştu: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFC),
        elevation: 0,
        title: Text(_isRegister ? 'Hesap Oluştur' : 'Giriş Yap'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.subway_outlined,
                size: 65,
                color: primaryBlue,
              ),
              const SizedBox(height: 24),
              Text(
                _isRegister ? 'Yeni Hesap Oluştur' : 'Hoş Geldiniz',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              if (_isRegister) ...[
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Ad Soyad',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'E-posta',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Şifre',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 22),

              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryBlue,
                  ),
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : Text(
                          _isRegister
                              ? 'Hesap Oluştur'
                              : 'Giriş Yap',
                        ),
                ),
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: _loading
                    ? null
                    : () {
                        setState(() {
                          _isRegister = !_isRegister;
                        });
                      },
                child: Text(
                  _isRegister
                      ? 'Zaten hesabım var • Giriş Yap'
                      : 'Hesabın yok mu? • Hesap Oluştur',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
