# Rencana Redesign Suap.in + Landing Page

Disusun 24 Desember 2026. Mencakup dua repo: `suapin` (Django, web) dan `suapin_mobile` (Flutter).
Status dokumen: usulan, menunggu persetujuan sebelum dikerjakan.

---

## 1. Apa yang sudah saya verifikasi

Semua di bawah ini saya buktikan sendiri dengan menjalankan kode, bukan dugaan. Yang masih dugaan saya tandai eksplisit di bagian 2.

### 1.1 Menu hilang saat layar kecil (keluhan dosen) — terbukti

Saya jalankan server lokal, buka di viewport 375x812, lalu ukur DOM-nya:

```
viewport        : 375 px
nav.scrollWidth : 550 px
document.scrollWidth : 375 px   <- tidak bisa di-scroll, jadi terpotong
```

Posisi tiap item menu di layar 375 px:

| Menu | x | Terjangkau? |
|---|---|---|
| Misi, Laporan, Notifikasi, Profil, Beranda, Scan Makanan | 12–340 | ya |
| Peringkat | 344 | terpotong |
| Community | 405 | tidak terlihat |
| Teman | 475 | tidak terlihat |
| Cerita | 522 | tidak terlihat |
| Tombol tema (terang/gelap) | 576 | tidak terlihat |

Penyebabnya ada di [`challenge/static/challenge/css/responsive.css`](../suapin/challenge/static/challenge/css/responsive.css): di bawah 820 px sidebar berubah jadi bar bawah dengan `justify-content: space-around`, tanpa `overflow-x` dan tanpa pengurangan jumlah item. Sepuluh menu dipaksa muat di satu baris. Di 375 px butuh 550 px, sisanya terpotong tanpa cara apa pun untuk mencapainya.

Tombol tema ada di `.side-foot`, elemen terakhir di bar itu, jadi dia yang paling jauh terdorong keluar. Ini persis yang kamu dan dosen lihat.

Tambahan: lebar satu item menu cuma 31 px. Target sentuh minimum yang layak 44 px, jadi di HP pun yang terlihat tetap susah dipencet.

### 1.2 Klaim streak freeze bisa dobel web vs aplikasi — terbukti dari kode

`challenge/views.py` baris 38–39:

```python
def _claimed_today(request):
    return request.session.get(FREEZE_SESSION_KEY) == timezone.localdate().isoformat()
```

Penjaga "sudah klaim hari ini" disimpan di **session**, bukan di database. Web punya session sendiri, aplikasi Flutter punya session sendiri (`m/claim-freeze/` di `challenge/urls.py` memanggil view yang sama). Jadi satu user bisa klaim sekali lewat web dan sekali lagi lewat aplikasi di hari yang sama. Batas yang benar-benar dijaga database cuma `MAX_CLAIMS_PER_WEEK = 2`, jadi jatah seminggu bisa habis dalam satu hari.

Pembanding: klaim misi (`claim_quest_view`) sudah benar, pakai tabel `QuestClaim` dengan unique constraint. Freeze tinggal diperlakukan sama.

### 1.3 Error di modul cerita 1v1 — terbukti dari kode

`story/challenge_services.py` melempar `PermissionDenied` kalau yang menekan bukan pihak yang ditantang. Tapi `story/views.py` baris 217–234 (`challenge_accept`) hanya menangkap `DoesNotExist` dan `ValidationError`. `PermissionDenied` lolos, Django balas 403 berisi HTML.

Lalu di `story/static/story/js/challenges.js`, respons non-OK dilempar ke `catch` dan ditampilkan sebagai:

> "Status belum bisa dimuat. Refresh halaman untuk mengecek hasilnya sebelum mencoba lagi."

Jadi pesan error-nya tidak menjelaskan apa-apa, dan user tidak tahu dia salah menekan tombol milik orang lain. `challenge_refresh` punya lubang yang sama.

### 1.4 Penyebab paling mungkin PWS kehabisan memori — ditemukan

`scanner/views.py` baris 97–100:

```python
photo.seek(0)
photo_b64 = base64.b64encode(photo.read()).decode('utf-8')
request.session['scan_photo'] = f"data:{content_type};base64,{photo_b64}"
```

Foto makanan utuh disimpan sebagai base64 di dalam session. Session backend Django default adalah database, dan session dibaca ulang **di setiap request**.

Artinya: setelah satu user scan foto 3 MB, base64-nya jadi sekitar 4 MB, dan 4 MB itu ditarik dari Postgres lalu di-parse ke memori Python setiap kali user itu membuka halaman apa pun. Dengan `--threads 4` di Procfile, empat request bersamaan bisa menambah belasan MB sekaligus, di atas baseline Django yang sudah 80–120 MB.

Ditambah `request.session['scan_raw']` yang menyimpan respons mentah dari model AI, dan `encode_image_to_base64` yang menahan file asli plus salinan base64-nya sekaligus saat memanggil Groq tanpa resize dulu.

Ini cocok dengan gejala yang kamu alami: normal kalau sepi, mati atau sangat lambat begitu ada beberapa orang membuka bersamaan, misalnya saat demo.

Catatan: saat saya cek barusan, `https://syahid-arkan-suapin.pws.cs.ui.ac.id/` balas 200 dalam 171 ms. Jadi servernya sehat sekarang. Masalahnya muncul di bawah beban, bukan terus-menerus.

### 1.5 Tes lulus semua, tapi tidak menangkap satu pun bug di atas

```
Ran 350 tests in 163.211s
OK
```

`flutter analyze`: `No issues found!`

Jadi "tes hijau" di proyek ini bukan bukti aplikasinya benar. Tiga bug di atas tidak punya tes yang relevan. Ini yang perlu diperbaiki cara kerjanya, bukan cuma bug-nya.

### 1.6 Batasan PWS yang mengikat keputusan teknis

Dari dokumentasi resmi PWS (`docs.pws.cs.ui.ac.id/docs/getting-started/prerequisite`), kalimat persisnya:

> "Ensure there is no `package.json` or `package-lock.json` in your repository and project folder."

Konsekuensinya: **tidak boleh ada npm, Vite, webpack, atau build step JavaScript di repo web.** Ini langsung membatasi pilihan teknologi landing page. Semua library harus di-vendor sebagai file statis yang di-commit.

Dokumentasi PWS juga menyebut hanya mendukung satu container, bukan microservice. Angka batas memori tidak dipublikasikan di dokumentasi mana pun yang saya baca, jadi angka 200 MB yang kamu dengar belum bisa saya konfirmasi dari sumber resmi. Saya pakai sebagai asumsi kerja saja.

### 1.7 Soal landing page

Saat ini `/` langsung ke `gamification.dashboard`. Untuk guest ada hero kecil di dalam dashboard, bukan halaman tersendiri. Dan sidebar penuh berisi sepuluh menu aplikasi tetap tampil ke pengunjung yang belum login, padahal semua menu itu akan melempar ke halaman login.

Di halaman login dan daftar, placeholder-nya masih bahasa Inggris ("Enter your email or username", "Confirm password") sementara labelnya bahasa Indonesia.

---

## 2. Yang belum saya cek

Supaya jelas batas antara temuan dan dugaan:

- **Halaman setelah login belum saya uji di berbagai lebar layar.** Untuk masuk saya harus membuat user, dan `.env` repo web menunjuk ke database Neon produksi. Saya tidak mau menulis data ke database asli kalian. Langkah pertama pengerjaan nanti adalah menyiapkan database lokal terpisah, baru semua halaman diuji satu per satu.
- **Angka batas memori PWS** belum terkonfirmasi dari dokumentasi.
- **Error modul lain yang kamu sebut tapi lupa detailnya** belum saya temukan. Itu butuh penelusuran dengan akun login di setiap modul.
- **Aplikasi Flutter belum saya jalankan di emulator.** Baru dianalisis statis.

---

## 3. Arah desain

### 3.1 Masalah tampilan sekarang

Gaya yang dipakai sekarang neumorphism: latar mint, semua kartu putih mengambang dengan bayangan lembut, semua sudut 26 px, font Fredoka + Nunito. Ini bukan jelek, tapi anonim. Ganti logonya dengan logo aplikasi habit tracker mana pun, tidak ada yang berubah. Itu tes yang gagal.

Masalah konkretnya:

- Tidak ada hierarki kontras. Semua elemen punya berat visual yang sama karena semuanya kartu putih dengan bayangan serupa.
- Pola "hero + 3 kartu sejajar" di halaman guest persis template default.
- Styling inline bertebaran di template (`style="display:flex; flex-direction:row"` di dashboard), jadi responsif tidak bisa diatur dari CSS.
- Logo dan wordmark "Suap.in" muncul dua kali di layar yang sama: di sidebar dan di header konten.

### 3.2 Arah desain: tetap dashboard, detailnya yang dibenahi

**Direvisi 24 Desember 2026 atas keputusanmu.** Usulan awal saya mengganti
base-nya jadi “laporan lapangan”. Itu dibatalkan. Base-nya tetap dashboard dan
tetap SaaS; struktur halaman, sidebar, dan alur yang sudah ada tidak dibongkar.

Yang dikerjakan: detail, layout, penempatan, fleksibilitas, warna, dan
penambahan page atau section baru. Perubahan bersifat bertahap, bukan tulis
ulang.

**Warna.** Dua inti plus satu aksen, masing-masing punya alasan:

| Peran | Warna | Alasan |
|---|---|---|
| Inti gelap | hijau tua pekat | jangkar brand, sudah jadi identitas Suap.in |
| Inti terang | putih hangat kekuningan, bukan putih murni | makanan difoto di atas kertas/meja, bukan di atas layar |
| Aksen | oranye bara | melambangkan biaya karbon |

Ketegangannya jelas: hijau berarti baik, oranye berarti ongkos. Jadi warna membawa arti, bukan dekorasi. Tidak ada gradien ungu, tidak ada glow, tidak ada glassmorphism.

**Tipografi.** Fredoka diganti. Usulan:

- Display: serif editorial berkarakter (Instrument Serif atau Fraunces)
- Antarmuka: sans netral (Inter atau Geist)
- Angka: monospace dengan tabular figures (JetBrains Mono atau Geist Mono)

Angka CO₂ pakai monospace supaya digit sejajar saat berubah dan terbaca seperti pembacaan alat ukur. Serif untuk display memberi karakter yang tidak dimiliki Fredoka.

Semua font **di-host sendiri**, tidak lewat Google Fonts CDN. Alasannya dua: demo kalian mati karena masalah jaringan, dan CDN font menambah satu titik gagal plus masalah privasi.

**Bentuk.** Radius turun dari 26 px ke 2–3 tingkat yang beda fungsi. Bayangan neumorphic diganti garis, kontras latar, dan spasi. Ini juga yang membuat halaman jadi ringan.

### 3.3 Tes akhir desain

Sebelum dianggap selesai: tutup logo dan nama Suap.in, lalu tanya apakah halaman itu masih punya karakter. Kalau jawabannya tidak, belum selesai.

---

## 4. Landing page

### 4.1 Alur cerita saat scroll

Enam babak. Satu ide per babak.

| Babak | Isi | Teknik |
|---|---|---|
| 0. Diam | Sepiring makanan Indonesia nyata memenuhi layar. Satu kalimat. Belum ada animasi. | gambar statis |
| 1. Putar | Piring berputar mengikuti scroll. Tiap item makanan dapat label yang menunjuk ke makanannya (nasi, ayam, telur) | sequence scrub + garis anotasi SVG |
| 2. Pindai | HP masuk frame, membingkai piring, garis pindai menyapu | sequence scrub + UI HP dari DOM asli |
| 3. Hasil | Angka muncul dan menghitung naik. Rincian per item. Saran alternatif | DOM, angka monospace |
| 4. Akibat | Angka itu diterjemahkan jadi sesuatu yang terasa: setara sekian km motor, sekian liter air | DOM, tipografi besar |
| 5. Balik lagi | XP keluar, streak menyala, avatar tumbuh. Lingkaran kebiasaan tertutup | DOM + SVG |

Babak 4 yang paling penting dan paling sering dilewatkan orang. Di situ angka berubah jadi perasaan. Kalau cuma menampilkan "320 g CO₂" pembaca tidak merasakan apa-apa.

Setelah itu baru bagian penjelasan modul, lalu ajakan daftar.

### 4.2 Soal "jangan pakai card"

Yang menggantikan kartu:

- **Garis anotasi** yang menunjuk langsung ke objek, seperti diagram di buku panduan. Teks menempel pada benda, bukan di dalam kotak.
- **Tipografi full-bleed** untuk pernyataan besar. Tidak ada wadah sama sekali.
- **Garis pemisah terukur** sebagai ganti batas kartu.
- Satu tempat yang memang perlu wadah adalah hasil scan, dan itu dibuat terlihat seperti **struk atau pembacaan alat**, bukan seperti kartu rounded.

### 4.3 Keputusan teknis 3D (ini yang perlu kamu putuskan)

Kamu menyebut Three.js, Blender, Forma, atau Remotion. Ini penilaian jujur saya atas tiga jalur:

**Jalur A — Three.js real-time dengan model glTF.**
Piring, makanan, dan HP dimodelkan sebagai objek 3D nyata, dirender di browser, kamera bergerak mengikuti scroll.
- Plus: 3D sungguhan, bisa orbit bebas.
- Minus: kalian belum punya aset 3D-nya. Makanan adalah objek tersulit untuk dimodelkan supaya terlihat menggugah, dan makanan Indonesia tidak ada di library model gratis mana pun. Beban GPU paling berat, justru di HP kelas menengah dan di kontainer PWS yang sudah sempit. Risikonya persis kegagalan yang baru kalian alami: lag saat demo.
- Perkiraan: paling lama, hasil paling tidak pasti.

**Jalur B — sequence scrub (teknik yang dipakai Apple).**
Adegan dirender sekali di luar browser jadi 120–180 frame WebP, lalu frame-nya diputar di canvas mengikuti posisi scroll.
- Plus: terlihat seperti 3D sungguhan karena memang hasil render 3D. Performanya bisa diprediksi, 60 fps di HP apa pun, tidak ada WebGL yang bisa gagal. Tidak ada risiko crash GPU.
- Minus: kamera tidak bisa bebas, hanya mengikuti jalur yang sudah dirender. Berat file sekitar 1,5–3 MB untuk sequence terkompresi dengan baik.
- Perkiraan: usaha pindah ke proses render, bukan ke engineering runtime.

**Jalur C — hibrida (rekomendasi saya).**
- Piring berputar dan adegan pindai: sequence scrub (jalur B).
- HP dan isi layarnya: DOM dan SVG asli, bukan gambar. Jadi teksnya tajam di layar retina, bisa dibaca screen reader, dan bisa diterjemahkan.
- Angka, XP, avatar, anotasi: DOM dan SVG yang dianimasikan.
- Three.js disisakan untuk nanti, kalau memang ada elemen yang butuh orbit bebas.

Rekomendasi saya jalur C. Alasannya: yang membuat halaman seperti ini terasa mahal bukan WebGL-nya, tapi koreografi dan tipografinya. Jalur C memberi 90 persen efeknya dengan sebagian kecil risikonya, dan tidak mempertaruhkan demo berikutnya.

**Soal sumber gambar makanan.** Ini perlu kamu putuskan juga. Pilihannya: foto makanan asli yang kalian potret sendiri (paling jujur, paling sesuai produk, dan tidak berisiko lisensi), atau render 3D. Saya tidak akan memakai foto stok atau gambar yang dibuat AI tanpa persetujuanmu, karena untuk produk yang mau didaftarkan HAKI, asal-usul aset harus jelas.

### 4.4 Teknologi yang dipakai

Dibatasi aturan PWS "tidak boleh ada package.json":

| Kebutuhan | Pilihan | Alasan |
|---|---|---|
| Orkestrasi scroll | GSAP ScrollTrigger, di-vendor ke `static/vendor/` | pin dan scrub yang andal; tidak butuh build step. Lisensi dicek ulang sebelum rilis |
| Smooth scroll | tidak dipakai | scroll hijacking menyusahkan keyboard dan mengganggu aksesibilitas |
| Playback sequence | canvas 2D, vanilla JS | tidak ada dependensi |
| Animasi kecil | CSS | lebih murah dari JS |
| Font | self-host woff2 | tanpa CDN |

Tanpa npm, tanpa bundler, tanpa CDN. Semua aset ikut ter-deploy bersama repo.

### 4.5 Syarat yang tidak bisa ditawar

- Tiap babak harus terbaca sebagai halaman statis biasa kalau JavaScript mati atau sequence gagal dimuat. Ini sekaligus asuransi demo: kalau jaringan jelek lagi, halaman tetap menjelaskan produknya.
- `prefers-reduced-motion` dihormati. Animasi mati, isi tetap lengkap.
- Bisa dioperasikan keyboard penuh, fokus terlihat.
- Kontras WCAG AA.
- Di bawah 768 px, pinned sequence diganti versi lebih ringan. Bukan dimatikan, disesuaikan.
- Sidebar aplikasi tidak muncul di landing page. Guest punya navigasi sendiri.

---

## 5. Urutan pengerjaan

Sengaja landing page tidak di urutan pertama. Membangun halaman cantik di atas server yang bisa mati tidak menyelesaikan masalah yang kamu alami kemarin.

**Fase 0 — Lingkungan uji yang aman**
Database lokal terpisah dari Neon produksi, data contoh, akun uji per modul. Tanpa ini saya tidak bisa menguji halaman setelah login tanpa menyentuh data asli kalian. Ini prasyarat untuk semua fase berikutnya.

**Fase 1 — Hentikan masalah memori PWS**
- Foto tidak lagi disimpan di session. Diganti referensi singkat, isinya disimpan di tempat yang tepat.
- Foto di-resize sebelum dikirim ke model AI, bukan dikirim resolusi penuh.
- `scan_raw` tidak disimpan di session.
- `selenium` dan `coverage` dipindah ke requirements khusus pengembangan, tidak ikut terpasang di server.
- Parameter gunicorn disesuaikan dengan hasil pengukuran, bukan dengan tebakan.
- Pengukuran RSS sebelum dan sesudah, dilaporkan apa adanya.

**Fase 2 — Perbaiki bug yang terbukti**
- Klaim freeze dipindah ke penjaga database, bukan session. Tambah tes yang membuktikan web dan aplikasi tidak bisa klaim dobel.
- `PermissionDenied` ditangani di modul cerita, dengan pesan yang menjelaskan masalahnya.
- Penelusuran menyeluruh: login, buka tiap halaman tiap modul, klik tiap tombol, catat semua yang rusak, lalu perbaiki. Termasuk error yang kamu lupa detailnya.

**Fase 3 — Sistem desain**
Token warna, tipografi, spasi, komponen. Neumorphism dilepas. Styling inline di template dipindah ke CSS. Dikerjakan sebelum halaman disentuh supaya tidak menambal dua kali.

**Fase 4 — Responsif menyeluruh**
- Navigasi dirombak: di layar sempit, menu utama tetap terjangkau dan sisanya masuk ke satu tempat yang bisa dibuka, bukan dipotong.
- Tombol tema, profil, dan keluar punya tempat tetap di semua lebar layar.
- Target sentuh minimal 44 px.
- Tiap halaman diuji di 320, 375, 414, 768, 1024, dan 1440 px dengan bukti tangkapan layar, bukan klaim.

**Fase 5 — Landing page**
Setelah sistem desain jadi dan aplikasinya stabil.

**Fase 6 — Aplikasi Flutter**
Disamakan dengan sistem desain baru, perilaku klaim freeze disesuaikan dengan perbaikan backend, dijalankan di emulator dan diuji fungsinya satu per satu.

**Fase 7 — Verifikasi sebelum disebut selesai**
Setiap tombol ditekan, setiap alur dijalani sampai tuntas, di web dan di aplikasi, di tiap ukuran layar. Yang tidak sempat diuji saya sebutkan terus terang, tidak ditutupi.

---

## 6. Catatan untuk rencana HAKI

Beberapa hal yang perlu beres sebelum ini layak disebut produksi, di luar urusan tampilan:

- Lisensi semua aset harus jelas: font, library, gambar makanan, model 3D kalau ada. Untuk pendaftaran HAKI, aset yang tidak jelas asalnya jadi masalah.
- Aplikasi memakai AI (Groq) untuk mendeteksi makanan. Hasilnya perlu diberi keterangan bahwa itu estimasi dari AI, bukan pengukuran pasti. Ini soal kejujuran ke pengguna, dan juga soal kepatuhan.
- Sudah bagus: `.env` tidak ter-commit, `DEBUG` mati di produksi, halaman 404 bersih.

---

## 7. Yang saya butuhkan darimu

1. Setuju atau tidak dengan arah desain di bagian 3 (laporan lapangan, hijau + putih hangat + oranye bara, serif display + mono untuk angka).
2. Jalur 3D mana: A, B, atau C. Rekomendasi saya C.
3. Sumber gambar makanan: foto asli yang kalian potret, atau render 3D.
4. Boleh atau tidak saya menyiapkan database lokal terpisah di Fase 0. Saya tidak akan menulis apa pun ke Neon produksi tanpa izinmu.
