import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final request = context.read<CookieRequest>();
    final auth = AuthService(request);

    final res = await auth.login(
      _usernameController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res['status'] == true) {
      context.read<AuthSessionNotifier>().notifyAuthChanged();
      chConfetti(context, n: 70);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Login berhasil!'),
          backgroundColor: ChC.green500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Username atau password salah.'),
          backgroundColor: ChC.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _neuField(
    ChT t, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return InsetBox(
      radius: 18,
      depth: 4,
      blur: 8,
      color: t.surface2,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        style: nunito(14.5, t.text, w: FontWeight.w700),
        validator: validator,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: nunito(13.5, t.text2, w: FontWeight.w700),
          prefixIcon: Icon(icon, color: ChC.teal600),
          suffixIcon: suffix,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
          child: GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Raise(
              radius: 14,
              depth: 5,
              padding: EdgeInsets.zero,
              child: Icon(Icons.arrow_back_rounded, color: t.text, size: 22),
            ),
          ),
        ),
        title: Text('Masuk Akun', style: fredoka(22, t.text)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Raise(
              radius: 26,
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 96,
                        height: 96,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.eco_rounded,
                          size: 56,
                          color: ChC.green500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Selamat Datang Kembali!',
                      textAlign: TextAlign.center,
                      style: fredoka(24, t.text),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Masuk untuk memantau anggaran karbon harian dan melanjutkan streak makan ramah lingkunganmu.',
                      textAlign: TextAlign.center,
                      style: nunito(13.5, t.text2),
                    ),
                    const SizedBox(height: 24),
                    _neuField(
                      t,
                      controller: _usernameController,
                      label: 'Username atau Email',
                      icon: Icons.person_outline_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    _neuField(
                      t,
                      controller: _passwordController,
                      label: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscureText: _obscurePassword,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          color: t.text2,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Password wajib diisi' : null,
                    ),
                    const SizedBox(height: 24),
                    ChunkyButton(
                      label: _isLoading ? 'Memproses...' : 'Masuk',
                      kind: ChBtnKind.cta,
                      onPressed: _isLoading ? null : _handleLogin,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Belum punya akun? ', style: nunito(13.5, t.text2)),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            );
                          },
                          child: Text(
                            'Daftar Sekarang',
                            style: nunito(13.5, ChC.green600, w: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
