import 'package:material_ui/material_ui.dart';

import '../../authentication/screens/login_screen.dart';
import 'social_theme.dart';

/// Buka halaman login milik modul Autentikasi. Mengembalikan true kalau login berhasil
/// (LoginScreen memanggil Navigator.pop(context, true) setelah sukses).
Future<bool> openLogin(BuildContext context) async {
  final ok = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
  );
  return ok == true;
}

/// Keadaan "belum login" dengan tombol Masuk; onLoggedIn dipanggil setelah login berhasil.
class LoginPrompt extends StatelessWidget {
  final String message;
  final VoidCallback onLoggedIn;

  const LoginPrompt({super.key, required this.message, required this.onLoggedIn});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Masuk dulu',
      message: message,
      mascot: 'menyapa.png',
      actionLabel: 'Masuk',
      actionIcon: Icons.login,
      onAction: () async {
        if (await openLogin(context)) onLoggedIn();
      },
    );
  }
}
