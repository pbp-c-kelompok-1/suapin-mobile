import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:suapin_mobile/modules/authentication/screens/login_screen.dart';
import 'package:suapin_mobile/modules/authentication/screens/register_screen.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

/// Landing page aplikasi, padanan `/` di web untuk pengunjung yang belum masuk.
///
/// Sebelumnya tidak ada layar seperti ini: yang belum masuk tetap dibawa ke
/// cangkang bernavigasi, jadi judul "Suap.in" muncul dua kali (sekali di
/// AppBar, sekali di dalam halaman) dan bilah bawah menawarkan lima tab yang
/// semuanya berujung "kamu belum masuk akun".
///
/// Naskah dan urutan babaknya diambil dari
/// authentication/templates/authentication/landing.html supaya yang dibaca
/// orang di aplikasi sama dengan yang dibaca di web. Yang tidak ditiru:
/// panggung 3D-nya. Di web itu three.js yang digerakkan gulir; menirunya di
/// Flutter berarti menulis ulang seluruh adegan, dan hasilnya tetap bukan
/// adegan yang sama. Jadi di sini fotonya diam dan babaknya jadi kartu.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(child: const LandingBody()),
    );
  }
}

/// Isi landing tanpa Scaffold, supaya dashboard bisa memakainya juga saat
/// sesi tiba-tiba habis di tengah pemakaian.
class LandingBody extends StatelessWidget {
  final Future<void> Function()? onRefresh;
  final VoidCallback? onAuthReturn;

  const LandingBody({super.key, this.onRefresh, this.onAuthReturn});

  Future<void> _buka(BuildContext context, Widget layar) async {
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => layar));
    onAuthReturn?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);

    final daftar = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),
      children: [
        _hero(context, t),
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 14),
          child: Text('Begini jalannya', style: fredoka(21, t.text, w: FontWeight.w700)),
        ),
        for (final b in _babak) ...[
          _kartuBabak(t, b),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 10),
        Text(
          'Angka diambil dari basis data Suap.in, bersumber FAO dan Our World in Data.',
          textAlign: TextAlign.center,
          style: nunito(12, t.text2, w: FontWeight.w600, height: 1.5),
        ),
      ],
    );

    if (onRefresh == null) return daftar;
    return RefreshIndicator(color: ChC.teal500, onRefresh: onRefresh!, child: daftar);
  }

  Widget _hero(BuildContext context, ChT t) {
    return Raise(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 26),
      child: Column(
        children: [
          // Foto piring yang sama dengan panggung di web.
          ClipOval(
            child: Image.asset(
              'assets/images/piring/opor-nasi.webp',
              width: 210,
              height: 210,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 18),
          const MerekKata(ukuran: 30),
          const SizedBox(height: 10),
          Text(
            'Foto makananmu, jaga bumiku.',
            textAlign: TextAlign.center,
            style: nunito(15, t.text2, w: FontWeight.w700, height: 1.5),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: ChunkyButton(
                  label: 'Daftar gratis',
                  onPressed: () => _buka(context, const RegisterScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChunkyButton(
                  label: 'Masuk',
                  kind: ChBtnKind.ghost,
                  onPressed: () => _buka(context, const LoginScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kartuBabak(ChT t, _Babak b) {
    return Raise(
      depth: 5,
      radius: 18,
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Text(
              b.no,
              style: fredoka(17, t.isDark ? ChC.teal300 : ChC.teal600, w: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.judul, style: fredoka(17, t.text, w: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(b.isi, style: nunito(13.5, t.text2, w: FontWeight.w600, height: 1.55)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wordmark Suap.in: huruf i-nya sendok, sama dengan `templates/merek/kata.html`.
///
/// Ditulis sebagai Row, bukan satu gambar, supaya hurufnya memakai font yang
/// sama dengan teks di sekitarnya dan ikut mengecil bersama pengaturan ukuran
/// teks di ponsel.
class MerekKata extends StatelessWidget {
  final double ukuran;
  final Color? warna;
  const MerekKata({super.key, this.ukuran = 24, this.warna});

  @override
  Widget build(BuildContext context) {
    final t = ChScope.of(context);
    final c = warna ?? t.text;
    final gaya = fredoka(ukuran, c, w: FontWeight.w700);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text('Suap.', style: gaya),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: ukuran * 0.03),
          child: SvgPicture.asset(
            'assets/images/kata-sendok.svg',
            width: ukuran * 0.30,
            height: ukuran * 0.86,
            colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
          ),
        ),
        Text('n', style: gaya),
      ],
    );
  }
}

class _Babak {
  final String no;
  final String judul;
  final String isi;
  const _Babak(this.no, this.judul, this.isi);
}

const _babak = <_Babak>[
  _Babak('01', 'Makananmu, apa adanya',
      'Nasi padang, mie ayam, soto. Tidak perlu memilah per bahan, tidak perlu menimbang.'),
  _Babak('02', 'Arahkan kameranya',
      'Piringmu langsung terlihat di layar. Itu saja yang kamu lakukan.'),
  _Babak('03', 'Tiap lauk terbaca sendiri',
      'Bukan satu angka gelondongan. Tiap item punya emisinya masing-masing, '
      'jadi kamu tahu mana yang sebenarnya berat.'),
  _Babak('04', 'Angkanya keluar',
      'Lengkap dengan satu saran yang bisa dipakai besok, bukan ceramah.'),
  _Babak('05', 'XP masuk, streak jalan',
      'Catatanmu jadi angka, angka jadi level, level membuka episode komik berikutnya.'),
];
