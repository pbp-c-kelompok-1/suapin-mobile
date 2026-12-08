/// Aturan nama tampilan & bio di Profil (modul Challenge).
///
/// Dart murni (tanpa Flutter) supaya mudah dites. Aturannya HARUS sama dengan
/// `challenge/profile_rules.py` di server, karena server adalah penjaga terakhir.
library;

const int kNameMax = 24;
const int kBioMax = 80;

/// true  = bio boleh dikosongkan (opsional); kalau diisi tetap harus bermakna.
/// false = bio wajib diisi.
const bool kBioOptional = true;

// Semua jenis spasi (dipakai eksplisit, bukan \s, supaya Dart dan Python sama).
const String _ws = r'[\t\n\v\f\r \u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]';
final RegExp _wsRun = RegExp('$_ws+');

// Karakter tak terlihat: kontrol, format (zero-width, bidi override, soft hyphen),
// private-use, surrogate yatim, belum terdefinisi, + "filler" yang tampak kosong.
// ZWJ (U+200D) dibiarkan karena dipakai emoji gabungan.
final RegExp invisibleChars = RegExp(
  r'(?!\u200d)[\p{Cc}\p{Cf}\p{Co}\p{Cs}\p{Cn}]|[\u115f\u1160\u3164\uffa0\u2800\u034f]',
  unicode: true,
);

final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _alnum = RegExp(r'[\p{L}\p{N}]', unicode: true);
final RegExp _sameRun = RegExp(r'(.)\1{7}', unicode: true, dotAll: true); // 8+ karakter sama berturut-turut
final RegExp _markRun = RegExp(r'\p{M}{5,}', unicode: true); // zalgo
final RegExp _latin = RegExp(r'\p{Script=Latin}', unicode: true);
final RegExp _lookalike = RegExp(r'[\p{Script=Cyrillic}\p{Script=Greek}]', unicode: true);
final RegExp _url = RegExp(
  r'(https?:\/\/|www\.|\b[a-z0-9-]+\.(com|net|org|xyz|info|link|tk)\b)',
  caseSensitive: false,
);

const Set<String> _reserved = {
  'admin', 'administrator', 'adminsuapin', 'moderator', 'mod', 'staff', 'system',
  'sistem', 'root', 'support', 'official', 'suapin', 'suapinofficial', 'suapinadmin',
  'suapinteam', 'null', 'undefined', 'anonymous', 'anonim',
};

/// Spasi aneh jadi satu spasi biasa, lalu dipangkas. Dipakai sebelum validasi & kirim.
String normalizeText(String s) => s.replaceAll(_wsRun, ' ').trim();

int _len(String s) => s.runes.length; // hitung code point, sama dengan len() di Python

String _skeleton(String s) {
  const leet = {'0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '7': 't', '@': 'a', r'$': 's', '!': 'i'};
  final lower = s.toLowerCase();
  final b = StringBuffer();
  for (final r in lower.runes) {
    final ch = String.fromCharCode(r);
    b.write(leet[ch] ?? ch);
  }
  return b.toString().replaceAll(RegExp(r'[^a-z]'), '');
}

class ProfileValidator {
  /// Mengembalikan pesan error, atau null kalau valid. [value] sebaiknya sudah di-normalize.
  static String? name(String raw) {
    final s = normalizeText(raw);
    if (s.isEmpty) return 'Namanya belum diisi nih, isi dulu ya.';
    final common = _common(s, 'Nama', kNameMax);
    if (common != null) return common;
    if (!_letter.hasMatch(s)) return 'Tambahin minimal satu huruf ya, biar namamu kebaca.';
    if (_alnum.allMatches(s).length < 2) return 'Namanya kependekan, minimal 2 huruf atau angka ya.';
    if (_latin.hasMatch(s) && _lookalike.hasMatch(s)) {
      return 'Ada huruf yang mirip tapi dari alfabet lain (misal Kiril). Pakai huruf biasa dulu ya.';
    }
    if (_reserved.contains(_skeleton(s))) return 'Nama itu dipakai sistem, coba nama lain ya.';
    return null;
  }

  static String? bio(String raw) {
    final s = normalizeText(raw);
    if (s.isEmpty) return kBioOptional ? null : 'Bio-nya belum diisi nih, tulis sesuatu ya.';
    final common = _common(s, 'Bio', kBioMax);
    if (common != null) return common;
    if (!_alnum.hasMatch(s)) return 'Bio-nya belum ada huruf atau angkanya. Tulis sesuatu yang kebaca ya.';
    return null;
  }

  static String? _common(String s, String label, int max) {
    if (_len(s) > max) return '$label kepanjangan nih, maksimal $max karakter ya.';
    if (invisibleChars.hasMatch(s)) return '$label ada karakter yang nggak kelihatan. Coba ketik ulang ya.';
    if (s.contains('<') || s.contains('>')) return '$label belum bisa pakai tanda < atau >, ganti yang lain ya.';
    if (_sameRun.hasMatch(s)) return 'Ada karakter yang diulang kebanyakan di $label. Dikurangi dikit ya.';
    if (_markRun.hasMatch(s)) return 'Tanda aksen di $label kebanyakan, coba disederhanakan ya.';
    if (_url.hasMatch(s)) return '$label belum boleh berisi link. Hapus dulu ya.';
    return null;
  }
}