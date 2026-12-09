import 'package:flutter/material.dart';

/// "Design system" kecil modul Social, disalin dari CSS situs web Suap.in
/// (challenge/static/challenge/css/tokens.css + laporan.css) supaya tampilan mobile
/// konsisten dengan web: warna teal, latar hijau muda, kartu "timbul" (neumorphism),
/// font Fredoka untuk judul/angka dan Nunito untuk teks biasa.
class SocialColors {
  static bool isDark = false;

  static Color get bg => isDark ? const Color(0xFF111B18) : const Color(0xFFEAF7F1); // --bg
  static Color get surface => isDark ? const Color(0xFF182622) : const Color(0xFFFFFFFF); // --surface
  static Color get text => isDark ? const Color(0xFFE8F5F0) : const Color(0xFF12201D); // --text
  static Color get text2 => isDark ? const Color(0xFF9AB5AD) : const Color(0xFF5B6B66); // --text-2
  static Color get border => isDark ? const Color(0xFF253832) : const Color(0xFFE4E9E8); // --border
  static Color get shadowDark => isDark ? const Color(0xFF0A110F) : const Color(0xFFBFDCCF); // --sh-d
  static Color get shadowLight => isDark ? const Color(0xFF20332D) : Colors.white;
  static Color get teal50 => isDark ? const Color(0xFF163834) : const Color(0xFFE6FBFA);
  static const teal300 = Color(0xFF4DD8CE);
  static const teal500 = Color(0xFF0DA69B);
  static const teal700 = Color(0xFF086866);
  static const blue = Color(0xFF2F80ED); // --cta (tombol utama)
  static const blueEdge = Color(0xFF1A4FA0); // --cta-edge
  static const ok = Color(0xFF1EA854); // --ok (tombol hijau, status hijau)
  static const okEdge = Color(0xFF126C36);
  static const warn = Color(0xFFF5A623); // status kuning
  static const danger = Color(0xFFEB4848); // status merah

  /// Warna status karbon, sama dengan web (scanner.services.get_carbon_status):
  /// green <= 600 g, yellow <= 1200 g, red > 1200 g, none = belum ada data.
  static Color status(String status) {
    switch (status) {
      case 'green':
        return ok;
      case 'yellow':
        return warn;
      case 'red':
        return danger;
      default:
        return text2;
    }
  }

  /// Status dari angka gram (untuk data yang belum punya field status).
  static String statusOf(int grams) {
    if (grams <= 600) return 'green';
    if (grams <= 1200) return 'yellow';
    return 'red';
  }
}

/// Gaya teks. Font variabel memakai fontVariations supaya tebalnya benar-benar berubah.
class SocialText {
  static TextStyle fredoka(double size, {FontWeight weight = FontWeight.w600, Color? color}) {
    return TextStyle(
      fontFamily: 'Fredoka',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      color: color ?? SocialColors.text,
      height: 1.2,
    );
  }

  static TextStyle nunito(double size, {FontWeight weight = FontWeight.w700, Color? color}) {
    return TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      color: color ?? SocialColors.text,
      height: 1.35,
    );
  }
}

/// Bayangan "timbul" ala web (.raise): gelap di kanan-bawah, terang di kiri-atas.
List<BoxShadow> get raisedShadow => [
  BoxShadow(color: SocialColors.shadowDark, offset: const Offset(6, 6), blurRadius: 14),
  BoxShadow(color: SocialColors.shadowLight, offset: const Offset(-6, -6), blurRadius: 14),
];

/// Kartu putih timbul (.raise.card di web).
class NeuCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  const NeuCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = const EdgeInsets.only(bottom: 18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: SocialColors.surface,
        borderRadius: BorderRadius.circular(26),
        boxShadow: raisedShadow,
      ),
      child: child,
    );
  }
}

/// Judul bagian + keterangan kecil di kanannya (.sec-head di web).
class SectionHead extends StatelessWidget {
  final String title;
  final String? subtitle;

  const SectionHead(this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 10,
        children: [
          Text(title, style: SocialText.fredoka(19, color: textTheme.titleMedium?.color ?? SocialColors.text)),
          if (subtitle != null)
            Text(subtitle!, style: SocialText.nunito(13, color: textTheme.bodyMedium?.color ?? SocialColors.text2)),
        ],
      ),
    );
  }
}

enum NeuButtonKind { cta, ok, ghost }

/// Tombol ala web: biru (cta) / hijau (ok) dengan "tepi" 3D di bawahnya, atau ghost (abu-abu).
class NeuButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final NeuButtonKind kind;
  final bool small;

  const NeuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = NeuButtonKind.cta,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (Color bg, Color edge, Color fg) = switch (kind) {
      NeuButtonKind.cta => (SocialColors.blue, SocialColors.blueEdge, Colors.white),
      NeuButtonKind.ok => (SocialColors.ok, SocialColors.okEdge, Colors.white),
      NeuButtonKind.ghost => (SocialColors.bg, SocialColors.shadowDark, SocialColors.text),
    };
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: edge, offset: Offset(0, small ? 3 : 4))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onPressed,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: small ? 12 : 18, vertical: small ? 8 : 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: small ? 16 : 18, color: fg),
                    const SizedBox(width: 6),
                  ],
                  Text(label, style: SocialText.nunito(small ? 13 : 14, weight: FontWeight.w800, color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deretan tab berbentuk pil di dalam wadah cekung (.tabs di web), contoh Teman / Kampus / Nasional.
class PillTabs extends StatelessWidget {
  final Map<String, String> options; // nilai -> label
  final String selected;
  final ValueChanged<String> onChanged;

  const PillTabs({super.key, required this.options, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: SocialColors.bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: SocialColors.shadowDark.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          for (final entry in options.entries)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(entry.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: entry.key == selected ? SocialColors.blue : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: entry.key == selected
                        ? const [BoxShadow(color: SocialColors.blueEdge, offset: Offset(0, 3))]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    entry.value,
                    style: SocialText.nunito(13,
                        weight: FontWeight.w800,
                        color: entry.key == selected ? Colors.white : SocialColors.text2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kotak nomor peringkat: 1 emas, 2 perak, 3 perunggu (.pos.p1/.p2/.p3 di web).
class PosBadge extends StatelessWidget {
  final int? pos;

  const PosBadge(this.pos, {super.key});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color? edge) = switch (pos) {
      1 => (const Color(0xFFFFD36B), const Color(0xFF7A4E00), const Color(0xFFC99400)),
      2 => (const Color(0xFFDDE4E2), const Color(0xFF3D4A46), const Color(0xFFA7B3AF)),
      3 => (const Color(0xFFF2B48A), const Color(0xFF6B3410), const Color(0xFFC17A47)),
      _ => (SocialColors.bg, SocialColors.text2, null),
    };
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: edge == null ? null : [BoxShadow(color: edge, offset: const Offset(0, 3))],
      ),
      child: Text(pos == null ? '–' : '$pos', style: SocialText.fredoka(16, weight: FontWeight.w700, color: fg)),
    );
  }
}

/// Lingkaran huruf depan username (.av di web).
class InitialAvatar extends StatelessWidget {
  final String name;
  final Color color;

  const InitialAvatar(this.name, {super.key, this.color = SocialColors.teal500});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 19,
      backgroundColor: color,
      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
          style: SocialText.fredoka(16, color: Colors.white)),
    );
  }
}

/// Satu baris daftar (.rank li di web). Baris milik user yang login diberi garis teal.
class RankRow extends StatelessWidget {
  final List<Widget> leading;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget? bottom; // widget di bawah judul (dipakai untuk tombol yang lebar, misal Terima/Tolak)
  final bool highlight;

  const RankRow({
    super.key,
    this.leading = const [],
    required this.title,
    required this.subtitle,
    this.trailing,
    this.bottom,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: highlight
            ? LinearGradient(colors: [SocialColors.teal50, SocialColors.surface])
            : null,
        color: highlight ? null : SocialColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlight ? SocialColors.teal300 : SocialColors.border,
          width: highlight ? 3 : 1,
        ),
      ),
      child: Row(
        children: [
          for (final w in leading) ...[w, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SocialText.nunito(15, weight: FontWeight.w800), overflow: TextOverflow.ellipsis),
                Text(subtitle, style: SocialText.nunito(12.5, color: SocialColors.text2)),
                if (bottom != null) ...[const SizedBox(height: 8), bottom!],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Angka besar + satuan kecil di kanan baris, contoh "420 g CO₂/scan" (.co di web).
class ValueLabel extends StatelessWidget {
  final String value;
  final String unit;
  final String? note;
  final Color? color;

  const ValueLabel(this.value, this.unit, {super.key, this.note, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? SocialColors.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text.rich(TextSpan(children: [
          TextSpan(text: value, style: SocialText.fredoka(17, color: c)),
          TextSpan(text: ' $unit', style: SocialText.nunito(11, color: SocialColors.text2)),
        ])),
        if (note != null) Text(note!, style: SocialText.nunito(11, color: SocialColors.text2)),
      ],
    );
  }
}

/// Keadaan kosong (.empty di web): judul, penjelasan, dan tombol opsional.
class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final String mascot; // nama file di assets/images/, maskot yang sama dengan web

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.mascot = 'bingung.png',
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      child: Column(
        children: [
          Image.asset('assets/images/$mascot', height: 92,
              errorBuilder: (context, error, stack) => const SizedBox(height: 8)),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center,
              style: SocialText.fredoka(18, color: textTheme.titleMedium?.color ?? SocialColors.text)),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center,
              style: SocialText.nunito(13.5, color: textTheme.bodyMedium?.color ?? SocialColors.text2)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            NeuButton(label: actionLabel!, icon: actionIcon, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// Kotak pesan berhasil / gagal (.fr-msg.ok / .fr-msg.err di web).
class MessageBanner extends StatelessWidget {
  final String text;
  final bool error;

  const MessageBanner(this.text, {super.key, this.error = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: error ? SocialColors.danger.withValues(alpha: 0.12) : SocialColors.teal50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text,
          style: SocialText.nunito(13.5,
              weight: FontWeight.w800,
              color: error ? SocialColors.danger : (isDark ? SocialColors.teal300 : SocialColors.teal700))),
    );
  }
}

/// Label kecil abu-abu bulat (.chip di web), contoh "3 foto".
class InfoChip extends StatelessWidget {
  final String text;

  const InfoChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: SocialColors.bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: SocialText.nunito(12.5, weight: FontWeight.w800, color: SocialColors.text2)),
    );
  }
}

/// Label emisi berwarna sesuai status, contoh "420 g CO₂" berlatar hijau (.cp-co2 di web).
class Co2Pill extends StatelessWidget {
  final int grams;
  final String status;

  const Co2Pill(this.grams, this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: SocialColors.status(status), borderRadius: BorderRadius.circular(99)),
      child: Text('$grams g CO₂', style: SocialText.nunito(12, weight: FontWeight.w800, color: Colors.white)),
    );
  }
}

/// Snackbar hasil aksi (berhasil = teal, gagal = merah).
void showSocialSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? SocialColors.danger : SocialColors.teal700,
      content: Text(message, style: SocialText.nunito(14, color: Colors.white)),
    ));
}

/// Format rupiah sederhana: 15000 -> "Rp15.000".
String rupiah(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp$buffer';
}
