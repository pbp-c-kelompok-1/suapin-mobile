import 'package:material_ui/material_ui.dart';

import 'challenge_screen.dart';

/// Nama lama dipertahankan supaya main.dart tidak perlu banyak diubah.
/// Isinya sekarang modul Challenge lengkap (Misi, Laporan, Notifikasi, Profil).
class MissionPage extends StatelessWidget {
  final ValueChanged<int>? onOpenTab;
  const MissionPage({super.key, this.onOpenTab});

  @override
  Widget build(BuildContext context) => ChallengeScreen(onOpenTab: onOpenTab);
}
