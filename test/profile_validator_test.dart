import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/challenge/utils/profile_validator.dart';

// Hasil yang diharapkan diambil dari menjalankan challenge/profile_rules.py (versi web),
// supaya aturan di aplikasi dan di server terbukti sama.
void main() {
  group('validateName', () {
    test('nama biasa lolos', () {
      expect(validateName('Annisa'), isNull);
      expect(validateName('Budi Santoso'), isNull);
    });

    test('kosong dan spasi saja', () {
      expect(validateName('  '), 'Namanya belum diisi nih, isi dulu ya.');
    });

    test('terlalu pendek atau tanpa huruf', () {
      expect(validateName('A'), 'Namanya kependekan, minimal 2 huruf atau angka ya.');
      expect(validateName('1'), 'Tambahin minimal satu huruf ya, biar namamu kebaca.');
      expect(validateName('\u{1F44D}\u{1F44D}'), 'Tambahin minimal satu huruf ya, biar namamu kebaca.');
    });

    test('nama yang dipakai sistem, termasuk variasi leet', () {
      const msg = 'Nama itu dipakai sistem, coba nama lain ya.';
      expect(validateName('Admin'), msg);
      expect(validateName('4dm1n'), msg);
      expect(validateName('Suap.in'), msg);
    });

    test('terlalu panjang, diulang, tanda < >, dan link', () {
      expect(validateName('x' * 25), 'Nama kepanjangan nih, maksimal 24 karakter ya.');
      expect(validateName('aaaaaaaa b'), 'Ada karakter yang diulang kebanyakan di Nama. Dikurangi dikit ya.');
      expect(validateName('Ann<isa>'), 'Nama belum bisa pakai tanda < atau >, ganti yang lain ya.');
      expect(validateName('www.contoh.com'), 'Nama belum boleh berisi link. Hapus dulu ya.');
    });

    test('huruf Kiril yang menyerupai huruf Latin', () {
      expect(
        validateName('\u0410nnisa'),
        'Ada huruf yang mirip tapi dari alfabet lain (misal Kiril). Pakai huruf biasa dulu ya.',
      );
    });
  });

  group('validateBio', () {
    test('kosong boleh, isi biasa lolos', () {
      expect(validateBio(''), isNull);
      expect(validateBio('Suka makan sehat'), isNull);
    });

    test('hanya tanda baca, tanda < >, terlalu panjang, link', () {
      expect(validateBio('!!!'), 'Bio-nya belum ada huruf atau angkanya. Tulis sesuatu yang kebaca ya.');
      expect(validateBio('<b>hai</b>'), 'Bio belum bisa pakai tanda < atau >, ganti yang lain ya.');
      expect(validateBio('x' * 81), 'Bio kepanjangan nih, maksimal 80 karakter ya.');
      expect(validateBio('cek bit.com ya'), 'Bio belum boleh berisi link. Hapus dulu ya.');
    });
  });
}
