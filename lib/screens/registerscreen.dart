import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _register() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      await cred.user?.updateDisplayName(_nameController.text.trim());
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = e.code == 'email-already-in-use' ? 'Bu e-posta zaten kullanımda'
            : e.code == 'weak-password' ? 'Şifre en az 6 karakter olmalı'
            : 'Kayıt başarısız';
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
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: kCard,
                      borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
                  child: const Icon(Icons.arrow_back_ios_new, size: 16, color: kInk),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Yolculuğuna\nbaşla.',
                  style: TextStyle(color: kInk, fontSize: 36, fontWeight: FontWeight.bold, height: 1.1)),
              const SizedBox(height: 8),
              const Text('RouteWalk\'a katıl 🌱', style: TextStyle(color: kMuted, fontSize: 16)),
              const SizedBox(height: 40),
              NatureField(controller: _nameController, label: 'Ad Soyad', icon: Icons.person_outline),
              const SizedBox(height: 12),
              NatureField(controller: _emailController, label: 'E-posta', icon: Icons.email_outlined),
              const SizedBox(height: 12),
              NatureField(controller: _passwordController, label: 'Şifre', icon: Icons.lock_outline, obscure: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: kEarth, fontSize: 13)),
              ],
              const SizedBox(height: 24),
              GreenButton(label: 'Hesap Oluştur', isLoading: _isLoading, onPressed: _register),
            ],
          ),
        ),
      ),
    );
  }
}