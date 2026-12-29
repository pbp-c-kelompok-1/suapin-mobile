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

Seluruh data transaksi dan rekam jejak pengguna tersimpan secara terpusat di server backend Django yang saat ini di-deploy di Render dengan PostgreSQL Supabase, lalu disajikan secara asinkron ke aplikasi mobile Flutter.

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

Integrasi data antara aplikasi mobile Flutter dan backend web Django di Render berjalan menggunakan pola arsitektur Client-Server berbasis RESTful API:

```
[ Aplikasi Mobile Flutter ]
       │
       │  1. HTTP Request (GET / POST / PUT / DELETE)
       │     Header: Cookie Session / Token + JSON Body
       ▼
[ Django REST Framework (Render Web Service) ]
       │
       │  2. Serializer Validasi & ORM Query
       ▼
[ Database PostgreSQL (Supabase) ]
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
   Aplikasi Flutter mengirimkan request asinkron (`http` package / `pbp_django_auth`) ke endpoint web service Django yang di-host di Render.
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
| **Authentication** | `/auth/api/login/` | `POST` | Autentikasi dan masuk ke akun pengguna |
| | `/auth/api/register/` | `POST` | Pendaftaran akun baru pengguna |
| | `/auth/api/logout/` | `POST` | Keluar dari sesi login aktif |
| | `/auth/api/profile/` | `GET` | Mengambil profil pengguna yang sedang masuk |
| **Scanner** | `/scanner/api/scan/` | `POST` | Menganalisis foto makanan dengan AI dan mengembalikan estimasi emisi CO2 |
| | `/scanner/api/budget/` | `GET` | Mengambil data batas anggaran karbon harian & pemakaian |
| | `/scanner/api/items/` | `GET` | Mengambil daftar katalog emisi makanan |
| | `/scanner/api/logs/` | `GET` | Mengambil riwayat log makanan pengguna |
| | `/scanner/api/save/` | `POST` | Menyimpan catatan makanan ke log harian |
| | `/scanner/api/logs/<id>/update/` | `POST` | Memperbarui nama, emisi, dan catatan makanan; anggaran hari terkait ikut disesuaikan |
| | `/scanner/api/logs/<id>/delete/` | `POST` | Menghapus catatan log makanan dan memperbarui sisa kuota |
| **Gamification** | `/api/badges/` | `GET` | Mengambil seluruh daftar lencana yang tersedia |
| | `/api/user/badges/` | `GET` | Mengambil koleksi lencana milik pengguna |
| | `/api/user/game_profile/` | `GET` | Mengambil progres level, XP, dan status streak |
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
| **Challenge** | `/challenge/m/data/` | `GET` | Mengambil data Misi, Laporan, Notifikasi, dan Profil |
| | `/challenge/m/claim-quest/` | `POST` | Mengklaim hadiah XP misi harian |
| | `/challenge/m/claim-freeze/` | `POST` | Mengklaim streak freeze |
| | `/challenge/m/notifications/read/` | `POST` | Menandai satu atau semua notifikasi sebagai dibaca |
| | `/challenge/m/notifications/dismiss/` | `POST` | Menghapus notifikasi dari daftar |
| | `/challenge/m/profile/save/` | `POST` | Menyimpan perubahan profil misi |
| | `/challenge/m/duels/<uuid>/decline/` | `POST` | Menolak tantangan 1v1 dari notifikasi |
| **Story** | `/story/api/comics/` | `GET` | Mengambil daftar bab komik dan status levelnya |
| | `/story/api/comics/<bab>/` | `GET` | Membaca isi bab komik yang terbuka |
| | `/story/api/rewards/` | `GET` | Mengambil daftar milestone reward |
| | `/story/api/rewards/<id>/claim/` | `POST` | Mengklaim reward milestone |
| | `/story/api/challenges/` | `GET` | Mengambil daftar duel 1v1 dengan teman |
| | `/story/api/challenges/create/` | `POST` | Membuat tantangan 1v1 |
| | `/story/api/challenges/<uuid>/accept/` | `POST` | Menerima tantangan 1v1 |
| | `/story/api/challenges/<uuid>/cancel/` | `POST` | Membatalkan tantangan 1v1 yang dikirim |
| | `/story/api/challenges/<uuid>/refresh/` | `POST` | Memperbarui progres atau hasil duel |

---

## Logo Aplikasi Suap.in

<p align="center">
  <img src="assets/images/logo.png" width="150" alt="Logo Suap.in" />
</p>

Logo resmi **Suap.in** dibuat khusus oleh tim dengan tiga elemen utama:
1. **Daun Melingkar Membentuk Huruf S:** Melambangkan inisial Suap.in sekaligus siklus alami pangan yang berkelanjutan.
2. **Gradasi Hijau Daun:** Menggambarkan kesegaran bahan makanan alami dan komitmen menjaga emisi karbon tetap rendah.
3. **Tipografi `SUAP.IN SINCE 2026`:** Penegasan identitas platform pelacak jejak karbon makanan Indonesia yang mulai dikembangkan pada tahun 2026.

---

## Tautan Berkas APK (Rilis Aplikasi)

Aplikasi Suap.in Mobile dapat diunduh dan dipasang di Android Emulator maupun perangkat Android melalui tautan berikut:

- **[Unduh Suap.in Mobile APK Terbaru — GitHub Releases (Direct Download)](https://github.com/pbp-c-kelompok-1/suapin-mobile/releases/download/v1.0.0/suapin-mobile-release.apk)**
- **[Halaman Rilis GitHub (GitHub Releases)](https://github.com/pbp-c-kelompok-1/suapin-mobile/releases)**

---

## Tautan Video Demonstrasi Aplikasi

Video demonstrasi penggunaan aplikasi Suap.in Mobile (alur integrasi web hingga aplikasi Android) dapat diakses melalui tautan berikut:

- **[Tonton Video Demonstrasi Suap.in Mobile (YouTube)](https://youtu.be/hwfAkgMayJE?si=ZsLRIICZ44K7iOv1)**

---

## Tautan Desain Figma (UI/UX)

Rancangan antarmuka aplikasi Suap.in dapat diakses melalui tautan berikut:
- **[Desain Figma Suap.in](https://www.figma.com/design/mszscHVDXDGjBYLDDYCKmH/Suap.in-Lo-Fi?node-id=0-1&p=f&t=GTGm14cmdJaEurVJ-0)**

---

## Tautan Repositori & Deployment

- **Repositori Situs Web (Render):** [https://github.com/pbp-c-kelompok-1/suapin-render](https://github.com/pbp-c-kelompok-1/suapin-render)
- **Deployment Web Render:** [https://suapin-render-sp5t.onrender.com/](https://suapin-render-sp5t.onrender.com/)
- **Repositori Mobile (Flutter):** [https://github.com/pbp-c-kelompok-1/suapin-mobile](https://github.com/pbp-c-kelompok-1/suapin-mobile)

---

## AI Disclosure (Deklarasi Penggunaan AI)

### Deklarasi Utama Kelompok

Selama pengembangan **Suap.in Mobile** dan integrasinya dengan backend Django (`suap.in`), anggota kelompok memanfaatkan asisten AI (ChatGPT, Claude, dan Gemini) sebagai alat bantu teknis untuk mempercepat pengerjaan, berdiskusi soal struktur kode, mencari penyebab *error* (debugging), serta membantu menyusun kasus uji (*unit test*).

Seluruh keputusan desain, alur integrasi REST API dengan server Render, penyesuaian logika bisnis tiap modul, serta verifikasi langsung di browser dan emulator tetap dikerjakan, diperiksa, dan dipertanggungjawabkan oleh masing-masing anggota kelompok.

### Deklarasi Per Anggota

1. **Syahid Arkan Fashihurrohman (`authentication`, `scanner`)**
   - **Penggunaan AI:** Diskusi struktur serialisasi JSON untuk endpoint login, registrasi, profil, serta integrasi pengiriman gambar base64 dari Flutter ke layanan deteksi makanan AI di Django. AI juga membantu mengecek bug pada sinkronisasi `CarbonBudget` dan menulis unit test model `UserProfile` dan `FoodLogEntry`.
   - **Verifikasi:** Menguji langsung alur login/register, upload foto makanan, pencatatan log, dan penghapusan log serta memastikan `flutter analyze` bebas peringatan.

2. **Muhammad Ziad Ayyash (`gamification`)**
   - **Penggunaan AI:** Bantuan dalam menyusun model Dart (`GameProfile`, `StreakInfo`, `LevelInfo`, `BadgeInfo`), penyesuaian tampilan dashboard agar konsisten dengan versi web, serta penyusunan unit test gamifikasi.
   - **Verifikasi:** Memeriksa kecocokan data XP, level, streak, dan badge antara response backend Django dan tampilan aplikasi mobile.

3. **Muhammad Iqbal (`social`)**
   - **Penggunaan AI:** Diskusi implementasi komponen peta OpenStreetMap (`flutter_map`), pengambilan lokasi GPS (`geolocator`), konversi foto ke base64 untuk fitur *Community*, serta penulisan widget test dengan mock API.
   - **Verifikasi:** Menguji filter Leaderboard, Campus War, manajemen pertemanan, dan unggah/hapus foto kantin pada tab Community.

4. **Annisa Saskya Aulia (`challenge`)**
   - **Penggunaan AI:** Bantuan dalam memetakan model data misi harian, laporan mingguan, notifikasi, dan validasi input profil di Flutter agar mengikuti aturan validasi yang sama dengan web, serta debugging konflik dependency.
   - **Verifikasi:** Memastikan klaim hadiah misi harian, tampilan grafik mingguan, dan penyimpanan profil tersinkronisasi dengan backend.

5. **Nasywa Namira Suhendro (`story`)**
   - **Penggunaan AI:** Diskusi kontrak API DRF untuk daftar komik, detail halaman cerita, klaim *milestone rewards*, serta penyusunan layout responsif untuk pembaca komik dan daftar duel 1v1.
   - **Verifikasi:** Menguji pembacaan bab terbuka/terkunci, klaim reward, serta aksi tantangan 1v1 terhadap endpoint Django.

---

*Disusun untuk memenuhi Tugas Kelompok Proyek Akhir Semester (PAS) — Pemrograman Berbasis Platform Gasal 2026/2027.*
