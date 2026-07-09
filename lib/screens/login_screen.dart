import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/widgets.dart';
import 'registerscreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _login() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = e.code == 'user-not-found' ? 'Kullanıcı bulunamadı'
            : e.code == 'wrong-password' ? 'Şifre hatalı' : 'Giriş başarısız';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: kGreen,
                    borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.route, color: Colors.white, size: 28),
              ),
              const SizedBox(height: 24),
              const Text('Tekrar\nhoş geldin.',
                  style: TextStyle(color: kInk, fontSize: 36,
                      fontWeight: FontWeight.bold, height: 1.1)),
              const SizedBox(height: 8),
              const Text('Rotana devam et 🌿',
                  style: TextStyle(color: kMuted, fontSize: 16)),
              const SizedBox(height: 40),
              NatureField(controller: _emailController,
                  label: 'E-posta', icon: Icons.email_outlined),
              const SizedBox(height: 12),
              NatureField(controller: _passwordController,
                  label: 'Şifre', icon: Icons.lock_outline, obscure: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: kEarth, fontSize: 13)),
              ],
              const SizedBox(height: 24),
              GreenButton(label: 'Giriş Yap',
                  isLoading: _isLoading, onPressed: _login),
              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text.rich(TextSpan(
                    text: 'Hesabın yok mu?  ',
                    style: TextStyle(color: kMuted, fontSize: 14),
                    children: [TextSpan(text: 'Kayıt ol',
                        style: TextStyle(color: kGreen,
                            fontWeight: FontWeight.bold))],
                  )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}