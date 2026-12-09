import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:suapin_mobile/core/auth/auth_session_notifier.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final request = context.read<CookieRequest>();
    final auth = AuthService(request);

    final res = await auth.register(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      passwordConfirm: _confirmController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res['status'] == true) {
      await auth.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      context.read<AuthSessionNotifier>().notifyAuthChanged();
      chConfetti(context, n: 80);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Akun berhasil dibuat!'),
          backgroundColor: ChC.green500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Pendaftaran gagal. Periksa kembali data Anda.'),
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
    TextInputType? keyboardType,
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
        keyboardType: keyboardType,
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
        title: Text('Buat Akun Baru', style: fredoka(22, t.text)),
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
                        width: 84,
                        height: 84,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.eco_rounded,
                          size: 48,
                          color: ChC.green500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Bergabung dengan Suap.in',
                      textAlign: TextAlign.center,
                      style: fredoka(23, t.text),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Mulailah langkah kecil kurangi jejak karbon piring makanmu hari ini.',
                      textAlign: TextAlign.center,
                      style: nunito(13.5, t.text2),
                    ),
                    const SizedBox(height: 24),
                    _neuField(
                      t,
                      controller: _usernameController,
                      label: 'Username',
                      icon: Icons.person_outline_rounded,
                      validator: (v) {
                        final raw = v?.trim() ?? '';
                        if (raw.isEmpty) return 'Username wajib diisi';
                        if (raw.length < 3) return 'Username minimal 3 karakter';
                        if (raw.contains(' ')) return 'Username tidak boleh mengandung spasi';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    _neuField(
                      t,
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                        if (!v.contains('@')) return 'Format email tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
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
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password wajib diisi';
                        if (v.length < 6) return 'Password minimal 6 karakter';
                        final uname = _usernameController.text.trim().toLowerCase();
                        if (uname.isNotEmpty && v.toLowerCase() == uname) {
                          return 'Password tidak boleh sama dengan username';
                        }
                        if (RegExp(r'^\d+$').hasMatch(v)) {
                          return 'Password tidak boleh hanya berupa angka';
                        }
                        const common = {'123456', '12345678', 'password', 'qwerty', 'admin123'};
                        if (common.contains(v.toLowerCase())) {
                          return 'Password terlalu umum, gunakan kombinasi lain';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    _neuField(
                      t,
                      controller: _confirmController,
                      label: 'Konfirmasi Password',
                      icon: Icons.lock_reset_rounded,
                      obscureText: _obscurePassword,
                      validator: (v) {
                        if (v != _passwordController.text) return 'Konfirmasi password tidak cocok';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ChunkyButton(
                      label: _isLoading ? 'Mendaftar...' : 'Daftar Akun',
                      kind: ChBtnKind.ok,
                      onPressed: _isLoading ? null : _handleRegister,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Sudah punya akun? ', style: nunito(13.5, t.text2)),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                          },
                          child: Text(
                            'Masuk',
                            style: nunito(13.5, ChC.blue600, w: FontWeight.w800),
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
