// Aturan nama tampilan & bio di Profil Challenge.
//
// HARUS sama dengan challenge/profile_rules.py di web. Server tetap penjaga terakhir,
// validasi di aplikasi hanya supaya pengguna tahu salahnya sebelum menekan Simpan.
// Setiap fungsi validasi mengembalikan pesan error, atau null kalau isinya sudah benar.

const int nameMax = 24;
const int bioMax = 80;
const bool bioOptional = true;

final RegExp _ws = RegExp(
  r'[\u0009\u000a\u000b\u000c\u000d\u0020\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]+',
  unicode: true,
);
const Set<int> _fillers = {0x115f, 0x1160, 0x3164, 0xffa0, 0x2800, 0x034f};
final RegExp _other = RegExp(r'^\p{C}$', unicode: true); // Cc, Cf, Co, Cs, Cn
final RegExp _letter = RegExp(r'^\p{L}$', unicode: true);
final RegExp _letterOrNumber = RegExp(r'^[\p{L}\p{N}]$', unicode: true);
final RegExp _mark = RegExp(r'^\p{M}$', unicode: true);
final RegExp _latin = RegExp(r'^\p{Script=Latin}$', unicode: true);
final RegExp _cyrillic = RegExp(r'^\p{Script=Cyrillic}$', unicode: true);
final RegExp _greek = RegExp(r'^\p{Script=Greek}$', unicode: true);
final RegExp _sameRun = RegExp(r'(.)\1{7}', unicode: true, dotAll: true);
final RegExp _url = RegExp(
  r'(https?://|www\.|\b[a-z0-9-]+\.(com|net|org|xyz|info|link|tk)\b)',
  caseSensitive: false,
);

const Map<String, String> _leet = {
  '0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '7': 't', '@': 'a', '\$': 's', '!': 'i',
};
const Set<String> _reserved = {
  'admin', 'administrator', 'adminsuapin', 'moderator', 'mod', 'staff', 'system',
  'sistem', 'root', 'support', 'official', 'suapin', 'suapinofficial', 'suapinadmin',
  'suapinteam', 'null', 'undefined', 'anonymous', 'anonim',
};

bool _is(int rune, RegExp re) => re.hasMatch(String.fromCharCode(rune));

/// Spasi aneh jadi satu spasi biasa, lalu dipangkas.
String normalizeText(String s) => s.replaceAll(_ws, ' ').trim();

bool _hasInvisible(List<int> runes) =>
    runes.any((r) => r != 0x200d && (_is(r, _other) || _fillers.contains(r)));

bool _hasMarkRun(List<int> runes, [int n = 5]) {
  var run = 0;
  for (final r in runes) {
    run = _is(r, _mark) ? run + 1 : 0;
    if (run >= n) return true;
  }
  return false;
}

String _skeleton(String s) {
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    b.write(_leet[ch] ?? ch);
  }
  return b.toString().replaceAll(RegExp(r'[^a-z]'), '');
}

String? _common(String s, String label, int mx) {
  final runes = s.runes.toList();
  if (runes.length > mx) return '$label kepanjangan nih, maksimal $mx karakter ya.';
  if (_hasInvisible(runes)) return '$label ada karakter yang nggak kelihatan. Coba ketik ulang ya.';
  if (s.contains('<') || s.contains('>')) return '$label belum bisa pakai tanda < atau >, ganti yang lain ya.';
  if (_sameRun.hasMatch(s)) return 'Ada karakter yang diulang kebanyakan di $label. Dikurangi dikit ya.';
  if (_hasMarkRun(runes)) return 'Tanda aksen di $label kebanyakan, coba disederhanakan ya.';
  if (_url.hasMatch(s)) return '$label belum boleh berisi link. Hapus dulu ya.';
  return null;
}

String? validateName(String raw) {
  final s = normalizeText(raw);
  if (s.isEmpty) return 'Namanya belum diisi nih, isi dulu ya.';
  final err = _common(s, 'Nama', nameMax);
  if (err != null) return err;
  final runes = s.runes.toList();
  if (!runes.any((r) => _is(r, _letter))) return 'Tambahin minimal satu huruf ya, biar namamu kebaca.';
  if (runes.where((r) => _is(r, _letterOrNumber)).length < 2) {
    return 'Namanya kependekan, minimal 2 huruf atau angka ya.';
  }
  final hasLatin = runes.any((r) => _is(r, _latin));
  final hasOther = runes.any((r) => _is(r, _cyrillic) || _is(r, _greek));
  if (hasLatin && hasOther) {
    return 'Ada huruf yang mirip tapi dari alfabet lain (misal Kiril). Pakai huruf biasa dulu ya.';
  }
  if (_reserved.contains(_skeleton(s))) return 'Nama itu dipakai sistem, coba nama lain ya.';
  return null;
}

String? validateBio(String raw) {
  final s = normalizeText(raw);
  if (s.isEmpty) return bioOptional ? null : 'Bio-nya belum diisi nih, tulis sesuatu ya.';
  final err = _common(s, 'Bio', bioMax);
  if (err != null) return err;
  if (!s.runes.any((r) => _is(r, _letterOrNumber))) {
    return 'Bio-nya belum ada huruf atau angkanya. Tulis sesuatu yang kebaca ya.';
  }
  return null;
}
