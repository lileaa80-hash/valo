import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'home_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _loading = false;
  bool _hide = true;
  String? _error;

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _error = 'Email dan password wajib diisi');
      return;
    }
    if (!_isLogin && _name.text.trim().isEmpty) {
      setState(() => _error = 'Nama wajib diisi');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_isLogin) {
        await ApiService.login(_email.text.trim(), _pass.text);
      } else {
        await ApiService.register(
            _name.text.trim(), _email.text.trim(), _pass.text);
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeShell()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggle() {
    setState(() {
      _isLogin = !_isLogin;
      _error = null;
    });
  }

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    bool password = false,
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        obscureText: password && _hide,
        keyboardType: type,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white54, letterSpacing: 1),
          prefixIcon: Icon(icon, color: Colors.white54, size: 20),
          suffixIcon: password
              ? IconButton(
                  icon: Icon(
                    _hide ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white38,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _hide = !_hide),
                )
              : null,
          filled: true,
          fillColor: kCard,
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: Colors.white12),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: kRed),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: kRed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.gps_fixed, color: Colors.black),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _isLogin ? '// SIGN IN' : '// CREATE ACCOUNT',
                    style: const TextStyle(
                        color: kRed, fontSize: 11, letterSpacing: 2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLogin ? 'WELCOME_BACK' : 'JOIN_THE_LINE',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (!_isLogin)
                    _field(_name, 'NAMA', Icons.person_outline),
                  _field(_email, 'EMAIL', Icons.mail_outline,
                      type: TextInputType.emailAddress),
                  _field(_pass, 'PASSWORD', Icons.lock_outline, password: true),
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kRed.withValues(alpha: 0.12),
                        border: Border.all(color: kRed),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: kRed, fontSize: 13),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _loading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: kRed,
                        foregroundColor: Colors.black,
                        shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.black),
                            )
                          : Text(
                              _isLogin ? 'MASUK' : 'DAFTAR',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 3,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: _loading ? null : _toggle,
                      child: Text(
                        _isLogin
                            ? 'Belum punya akun? Daftar'
                            : 'Sudah punya akun? Masuk',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}