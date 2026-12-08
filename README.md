<p align="center">
  <img src="assets/images/logo.png" width="130" alt="Logo Suap.in" />
</p>

# Suap.in Mobile

Aplikasi mobile berbasis Flutter untuk pelacakan jejak karbon (*carbon footprint*) makanan harian di Indonesia, terintegrasi langsung dengan platform web Suap.in melalui Django REST Framework.

Aplikasi ini merupakan bagian dari Proyek Akhir Semester (PAS) mata kuliah Pemrograman Berbasis Platform (CSGE602022), Fakultas Ilmu Komputer, Universitas Indonesia, Semester Gasal 2026/2027.

---

## 👥 Anggota Kelompok (PBP C - Kelompok 1)

| Nama Lengkap | NPM | Akun GitHub |
|---|:---:|:---:|
| Syahid Arkan Fashihurrohman | 2506632936 | [@syahidarkan](https://github.com/syahidarkan) |
| Muhammad Iqbal | 2506657075 | [@labqimm](https://github.com/labqimm) |
| Nasywa Namira Suhendro | 2506532196 | [@nasywanamira](https://github.com/nasywanamira) |
| Annisa Saskya Aulia | 2506537915 | [@annisasaskya3-art](https://github.com/annisasaskya3-art) |
| Muhammad Ziad Ayyash | 2506594364 | [@ziad-ayyash](https://github.com/ziad-ayyash) |

---

## 📖 Deskripsi Aplikasi

**Suap.in** adalah aplikasi pelacak jejak karbon makanan pertama yang dirancang khusus untuk konteks makanan Indonesia. Makanan menyumbang porsi signifikan dari emisi karbon global, namun masyarakat umumnya kesulitan mengetahui besaran dampak lingkungan dari menu yang dikonsumsi sehari-hari. 

Suap.in hadir menjawab kendala tersebut dengan memanfaatkan kebiasaan memotret makanan sebelum makan. Lewat aplikasi mobile ini, pengguna dapat:
1. Memindai foto makanan secara cepat dan memperoleh estimasi emisi karbon (gram CO₂) per porsi.
2. Memantau batas anggaran karbon harian (*daily carbon budget*) agar pola konsumsi tetap ramah lingkungan.
3. Mengembangkan avatar interaktif, mempertahankan *daily streak*, mengumpulkan XP, dan menaikkan level.
4. Bersaing secara positif dengan teman sekampus melalui Leaderboard mingguan dan ajang kompetisi antaruniversitas (*Campus War*).
5. Menyelesaikan misi ramah lingkungan serta membuka episode komik edukatif mengenai rantai pasok makanan.

Seluruh data transaksi dan rekam jejak pengguna tersimpan secara terpusat di server backend Django (PWS) dan disajikan secara asinkron ke aplikasi mobile Flutter.

---

## 🧩 Daftar Modul & Pembagian Kerja

Setiap anggota kelompok bertanggung jawab mengembangkan modul masing-masing secara *end-to-end* (menyediakan endpoint Django REST Framework di backend web serta membangun tampilan antarmuka dan interaksi di aplikasi mobile Flutter):

### 1. Autentikasi, Profil & Avatar (`authentication`)
- **Penanggung Jawab (PIC):** Syahid Arkan Fashihurrohman
- **Cakupan Fitur:**
  - Pendaftaran akun baru (*Register*) dan masuk sistem (*Login*) berbasis sesi/token.
  - Halaman profil pengguna yang memuat riwayat aktivitas, statistik emisi, dan status avatar.
  - Sistem avatar dinamis yang kondisinya merefleksikan kepedulian lingkungan pengguna berdasarkan capaian streak dan skor karbon.

### 2. FoodScan AI & Kalkulator Karbon (`scanner`)
- **Penanggung Jawab (PIC):** Syahid Arkan Fashihurrohman
- **Cakupan Fitur:**
  - Antarmuka pengambilan atau pengunggahan foto makanan dari galeri/kamera ponsel.
  - Visualisasi hasil deteksi item makanan beserta analogi emisi karbon (misal: setara sekian kilometer motor).
  - Penyimpanan log harian makanan (*daily food log*) dan pemantauan sisa anggaran karbon harian (*carbon budget tracker*).

### 3. Gamifikasi, XP, Level & Badge (`gamification`)
- **Penanggung Jawab (PIC):** Muhammad Ziad Ayyash
- **Cakupan Fitur:**
  - Dashboard ringkasan progres harian pengguna.
  - Pelacak *daily streak* beserta mekanisme *streak freeze* untuk menjaga konsistensi pencatatan.
  - Sistem akumulasi XP dan kenaikan tier level pengguna.
  - Galeri koleksi lencana (*badges*) ramah lingkungan yang berhasil diraih.

### 4. Leaderboard, Teman, Campus War & Community (`social`)
- **Penanggung Jawab (PIC):** Muhammad Iqbal
- **Cakupan Fitur:**
  - Papan peringkat emisi terendah (*Leaderboard*) dengan filter lingkup: lingkaran pertemanan, kampus, dan nasional.
  - Ajang kompetisi jejak karbon antarkampus (*Campus War*) beserta pemilihan kampus pengguna.
  - Manajemen pertemanan (mencari username, mengirim, menerima, menolak, membatalkan permintaan, dan menghapus teman).
  - Peta *Community* kantin kampus (OpenStreetMap): filter waktu & fakultas, galeri foto makanan per kantin, deteksi kantin terdekat lewat GPS, serta membagikan foto makanan dari log scan (kamera/galeri) dan menghapus foto milik sendiri.

### 5. Tantangan Harian & Laporan Mingguan (`challenge`)
- **Penanggung Jawab (PIC):** Annisa Saskya Aulia
- **Cakupan Fitur:**
  - Daftar tantangan harian (*Daily Quests*) otomatis berbasis kebiasaan makan pengguna.
  - Rekap laporan emisi mingguan (*Weekly Carbon Report*) yang memuat perbandingan performa minggu lalu dan proyeksi tahunan.
  - Pusat notifikasi terkait pengingat streak, hasil tantangan, dan perkembangan peringkat.

### 6. Story Progression & Duel 1v1 (`story`)
- **Penanggung Jawab (PIC):** Nasywa Namira Suhendro
- **Cakupan Fitur:**
  - Pembaca episode komik digital edukatif (*Story Progression*) yang terbuka bertahap seiring kenaikan level.
  - Klaim penghargaan atas pencapaian tertentu (*Milestone Rewards*).
  - Fitur tantangan tanding emisi satu lawan satu (*1v1 Friend Challenge*).

---

## 👤 Peran (Aktor) Pengguna Aplikasi

Aplikasi Suap.in memiliki dua peran utama pengguna:

1. **Guest (Tamu / Pengguna Belum Masuk)**
   - Dapat menjelajahi halaman pengenalan aplikasi (landing page) dan mempelajari informasi fitur serta edukasi jejak karbon.
   - Dapat mengakses antarmuka masuk (*Login*) dan pendaftaran akun baru (*Register*).

2. **Member (Mahasiswa / Pengguna Terdaftar)**
   - Dapat mengakses seluruh fitur utama aplikasi: memindai makanan, mencatat log harian, mengelola avatar, mengklaim XP, mengikuti tantangan harian, melihat komik cerita, dan berkompetisi di leaderboard teman serta antarkampus.

---

## 🔄 Alur Pengintegrasian Data (Flutter ↔ Web Django REST Framework)

Integrasi data antara aplikasi mobile Flutter dan backend web Django (PWS) berjalan menggunakan pola arsitektur Client-Server berbasis RESTful API:

```
[ Aplikasi Mobile Flutter ]
       │
       │  1. HTTP Request (GET / POST / PUT / DELETE)
       │     Header: Cookie Session / Token + JSON Body
       ▼
[ Django REST Framework (PWS Server) ]
       │
       │  2. Serializer Validasi & ORM Query
       ▼
[ Database PostgreSQL (PWS) ]
       │
       │  3. Data tersimpan / ter-update
       ▼
[ Django REST Framework Response ]
       │
       │  4. HTTP Response JSON (Status Code + Payload)
       ▼
[ Aplikasi Mobile Flutter ]
       │  5. Deserialisasi JSON ke Dart Model
       │  6. Pembaruan State & Tampilan Widget UI
```

### Rincian Tahapan Alur:
1. **Permintaan Data (HTTP Request):**
   Aplikasi Flutter mengirimkan request asinkron (`http` package / `pbp_django_auth`) ke endpoint web service Django yang di-host di PWS.
2. **Autentikasi & Keamanan:**
   Setiap interaksi pengguna yang memerlukan hak akses mengirimkan token atau cookie sesi yang tervalidasi pada backend Django untuk memastikan data pengguna aman dan terisolasi.
3. **Pemrosesan Backend (Django REST Framework):**
   Endpoint Django menerima request, memvalidasi data menggunakan *Serializers*, kemudian melakukan manipulasi data pada basis data PostgreSQL via Django ORM.
4. **Respon JSON (HTTP Response):**
   Backend mengembalikan data dalam format JSON standar beserta status HTTP (misalnya `200 OK`, `201 Created`, atau pesan error validasi `400 Bad Request`).
5. **Deserialisasi & Tampilan Antarmuka:**
   Aplikasi Flutter mengolah (*parse*) string respons JSON menjadi objek model Dart yang *type-safe*, kemudian memperbarui *state* aplikasi sehingga antarmuka widget (Material 3) menampilkan data terbaru secara instan kepada pengguna.

### 🌐 Daftar Endpoint Django REST Framework per Modul

Berikut daftar endpoint API backend Django yang diintegrasikan oleh aplikasi mobile Suap.in:

| Modul | Endpoint | Method | Keterangan Fungsi |
|---|---|:---:|---|
| **Authentication** | `/auth/login/` | `POST` | Autentikasi dan masuk ke akun pengguna |
| | `/auth/register/` | `POST` | Pendaftaran akun baru pengguna |
| | `/auth/logout/` | `POST` | Keluar dari sesi login aktif |
| | `/auth/profile/<username>/` | `GET` | Mengambil data profil dan avatar pengguna |
| **Scanner** | `/scanner/api/budget/` | `GET` | Mengambil data batas anggaran karbon harian & pemakaian |
| | `/scanner/api/items/` | `GET` | Mengambil daftar katalog emisi makanan |
| | `/scanner/api/logs/` | `GET` | Mengambil riwayat log makanan pengguna |
| | `/scanner/save/` | `POST` | Menyimpan catatan makanan ke log harian |
| **Gamification** | `/api/badges/` | `GET` | Mengambil seluruh daftar lencana yang tersedia |
| | `/api/user/badges/` | `GET` | Mengambil koleksi lencana milik pengguna |
| | `/api/user/game_profile` | `GET` | Mengambil progres level, XP, dan status streak |
| **Social** | `/social/api/leaderboard/` | `GET` | Mengambil peringkat emisi (filter teman/fakultas/kampus) |
| | `/social/api/campus-war/` | `GET` | Mengambil klasemen perolehan skor Campus War |
| | `/social/api/friends/` | `GET` | Mengambil daftar teman dan pencarian akun |
| | `/social/api/friends/request/` | `POST` | Mengirim permintaan pertemanan baru |
| | `/social/api/friends/<pk>/respond/` | `POST` | Menerima atau menolak permintaan pertemanan |
| | `/social/api/friends/<pk>/delete/` | `POST` | Membatalkan permintaan atau menghapus teman |
| | `/social/api/universities/` | `GET` | Mengambil daftar kampus untuk Campus War |
| | `/social/api/campus/` | `POST` | Memilih / mengganti kampus pengguna |
| | `/social/api/community/canteens/` | `GET` | Mengambil pin kantin di peta (filter `range` & `faculty`) |
| | `/social/api/community/canteens/<pk>/posts/` | `GET` | Mengambil galeri foto makanan satu kantin (per halaman) |
| | `/social/api/community/nearest/` | `POST` | Mencari kantin terdekat dari koordinat GPS |
| | `/social/api/community/my-logs/` | `GET` | Mengambil log scan 7 hari terakhir yang bisa dibagikan |
| | `/social/api/community/share/` | `POST` | Membagikan foto makanan (base64) ke Community |
| | `/social/api/community/posts/<pk>/delete/` | `POST` | Menghapus foto Community milik sendiri |
| **Challenge** | `/challenge/api/daily/` | `GET` | Mengambil daftar misi harian (Daily Quests) |
| | `/challenge/claim-quest/` | `POST` | Mengklaim hadiah XP misi harian yang selesai |
| | `/challenge/api/data/` | `GET` | Mengambil ringkasan progres dan status tantangan |
| | `/challenge/report/` | `GET` | Mengambil ringkasan laporan jejak karbon mingguan |
| **Story** | `/story/` | `GET` | Mengambil daftar bab komik edukatif dan status terbukanya |
| | `/story/<bab>/` | `GET` | Membaca isi bab komik edukasi per level |
| | `/story/challenges/` | `GET` | Mengambil daftar duel 1v1 dengan teman |

---

## 🎨 Logo Aplikasi Suap.in

<p align="center">
  <img src="assets/images/logo.png" width="120" alt="Logo Suap.in" />
</p>

Logo resmi **Suap.in** dirancang secara orisinal dengan menggabungkan tiga filosofi visual utama:
1. **Piring Lingkaran (*The Mindful Plate*):** Merepresentasikan piring saji makan harian masyarakat Indonesia yang menjadi titik awal kesadaran lingkungan.
2. **Daun Hijau & Sendok (*Eco Spoon & Leaf*):** Siluet daun bertunas di tengah piring yang berpadu dengan ujung sendok, melambangkan setiap suapan makan yang berkontribusi menjaga kelestarian bumi.
3. **Warna Hijau Zamrud (*Emerald Green #16A34A*):** Memberikan identitas segar, ramah lingkungan, dan keberlanjutan yang sejalan dengan misi dekarbonisasi rantai pasok makanan.

---

## 📥 Tautan Berkas APK (Rilis Aplikasi)

Aplikasi Suap.in Mobile dapat langsung diunduh dan dipasang pada perangkat Android melalui tautan berkas APK berikut:

- 🚀 **[Unduh Suap.in Mobile APK v1.0.0 (Direct Download)](https://github.com/pbp-c-kelompok-1/suapin-mobile/releases/download/v1.0.0/suapin-mobile-release.apk)**
- 📦 **[Halaman Rilis GitHub (GitHub Releases)](https://github.com/pbp-c-kelompok-1/suapin-mobile/releases)**

---

## 🎬 Tautan Video Demonstrasi Aplikasi

Video demonstrasi alur integrasi end-to-end aplikasi Suap.in Mobile (Autentikasi, FoodScan AI, Gamifikasi, Leaderboard Social, Misi Challenge, dan Story Progression) dapat disaksikan melalui tautan berikut:

- 📺 **[Tonton Video Demonstrasi Suap.in Mobile di YouTube]()**
- 📁 **[Tautan Alternatif Video Demonstrasi (Google Drive)]()**

---

## 📱 Integrasi Story pada Flutter

Kartu **Story Progression & Duel 1v1** pada Home membuka daftar komik dari API. Bab terkunci menampilkan syarat level dan tidak dapat dibuka. Bab terbuka menuju halaman detail yang mengambil narasi, dialog, pelajaran, ajakan, dan sumber dari API. Tombol **Duel 1v1** di kanan atas membuka daftar duel. Ketiga halaman menyediakan loading, pesan kosong, pesan kegagalan dan tombol coba lagi; tarik daftar ke bawah untuk memuat ulang.

`lib/main.dart` menyediakan satu `CookieRequest` melalui Provider untuk seluruh aplikasi. `lib/modules/story/services/story_service.dart` memakai instance itu untuk semua permintaan. Model Dart mengikuti respons JSON backend dalam `lib/modules/story/models/story_models.dart`.

```powershell
flutter pub get
flutter run
```

Default koneksi Android emulator adalah `http://10.0.2.2:8000`. Untuk HP fisik, ganti alamat dengan IP LAN komputer yang menjalankan Django, misalnya `flutter run --dart-define=SUAPIN_API=http://192.168.1.10:8000`. Django harus mendengarkan pada jaringan yang sama dan mengizinkan host tersebut. Untuk backend HTTPS yang sudah menyediakan endpoint Story, gunakan `flutter run --dart-define=SUAPIN_API=https://alamat-backend`. Konfigurasi berada di `lib/modules/story/story_config.dart`; HTTP lokal diizinkan pada build Android debug.

Login mobile belum diimplementasikan pada kode autentikasi yang tersedia. Story menampilkan pesan sesi login bila server menolak akses. Setelah modul autentikasi menyediakan login JSON, gunakan instance `CookieRequest` dari Provider yang sama dan origin backend yang sama. Login di browser komputer tidak otomatis membuat sesi di aplikasi Android. Jika menjalankan Flutter web, backend juga perlu CORS yang mengizinkan origin Flutter dan cookie credentials; konfigurasi tersebut belum tersedia pada backend yang diperiksa.

## 🌐 Endpoint Django REST Framework — Modul Story

Implementasi endpoint berada di repo Django `suap.in`, pada `story/api_views.py`, `story/serializers.py`, dan `story/urls.py`.

| Modul | Endpoint | Method | Keterangan Fungsi |
|---|---|:---:|---|
| **Story** | `/story/api/comics/` | `GET` | Mengambil daftar bab komik yang sudah terbit dan memiliki halaman, level pengguna, serta status terbukanya. Mendukung pencarian `q` dan filter `status=all`, `unlocked`, atau `locked`. |
| | `/story/api/comics/<bab>/` | `GET` | Mengambil detail bab dan seluruh halaman cerita sesuai urutan. `<bab>` adalah nomor bab. Server memeriksa level pengguna; staf dapat meninjau draft sesuai aturan website. |
| | `/story/api/challenges/` | `GET` | Mengambil daftar duel 1v1 yang melibatkan pengguna yang sedang login, peserta, status, waktu, pemenang, dan skor dari service website. |

Ketiganya menggunakan serializer dan `Response` DRF, menghasilkan JSON, serta memerlukan cookie sesi login Django (`sessionid`). Respons tanpa sesi login adalah `403`; detail bab terkunci menghasilkan `403`, sedangkan bab yang tidak tersedia menghasilkan `404`. Daftar komik dibungkus dalam `comics`, detail dalam `comic`, dan daftar duel dalam `challenges`. Daftar dan detail komik juga memuat `user_level`. Daftar kosong tetap menghasilkan `200` dengan array kosong.

Pada daftar duel, tantangan aktif yang sudah berakhir diselesaikan melalui service yang sama dengan website. Skor akhir menggunakan `result_snapshot` tersimpan. Data lama yang tidak lengkap menyertakan pesan `error`. Endpoint daftar duel ini hanya menerima `GET`; pembuatan dan aksi duel bukan bagian dari ketiga endpoint di tabel.

Route `/story/`, `/story/<bab>/`, dan `/story/challenges/` tetap merupakan halaman website. Gunakan URL `/story/api/...` di tabel untuk mengambil JSON DRF.

### Menjalankan dan memeriksa endpoint Story

Jalankan dari folder backend Django `suap.in`:

```powershell
.\env\Scripts\python.exe -m pip install -r requirements.txt
.\env\Scripts\python.exe manage.py migrate
.\env\Scripts\python.exe manage.py test story
.\env\Scripts\python.exe manage.py runserver
```

Untuk pemeriksaan manual, login melalui `http://127.0.0.1:8000/auth/login/`, lalu buka `http://127.0.0.1:8000/story/api/comics/`, detail nomor bab yang tersedia, dan `http://127.0.0.1:8000/story/api/challenges/` pada browser yang sama. Gunakan host yang sama saat login dan mengakses API agar cookie sesi ikut terkirim.

Pengujian otomatis mencakup akses berdasarkan level, draft, urutan konten, pembatasan duel per pengguna, skor akhir, serta HTTP lokal dengan login website dan cookie sesi. Pengujian lokal tidak membuktikan endpoint sudah terpasang di PWS. Endpoint login JSON untuk Flutter belum tersedia pada backend yang diperiksa; form login website saat ini mengembalikan HTML/redirect.

---

## 🎨 Tautan Desain Figma (UI/UX)

Rancangan antarmuka aplikasi Suap.in dapat diakses melalui tautan berikut:  
🔗 **[Desain Figma Suap.in](https://www.figma.com/design/mszscHVDXDGjBYLDDYCKmH/Suap.in-Lo-Fi?node-id=0-1&p=f&t=GTGm14cmdJaEurVJ-0)**

---

## 📦 Tautan Repositori & Deployment

- **Repositori Situs Web (Django PTS):** [https://github.com/pbp-c-kelompok-1/suap.in](https://github.com/pbp-c-kelompok-1/suap.in)
- **Deployment Web PWS:** [https://syahid-arkan-suapin.pws.cs.ui.ac.id/](https://syahid-arkan-suapin.pws.cs.ui.ac.id/)
- **Repositori Mobile (Flutter):** [https://github.com/pbp-c-kelompok-1/suapin-mobile](https://github.com/pbp-c-kelompok-1/suapin-mobile)

---

*Disusun untuk memenuhi Tugas Kelompok Proyek Akhir Semester (PAS) — Pemrograman Berbasis Platform Gasal 2026/2027.*
