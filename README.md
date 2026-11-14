# Gauge R&R Flutter Client

Aplikasi mobile Flutter untuk Gauge Repeatability and Reproducibility (Attribute Agreement Analysis / AAA). Aplikasi ini berkomunikasi dengan backend Laravel REST API sebagai satu-satunya sumber kebenaran (*single source of truth*) untuk aturan bisnis, autentikasi Sanctum, otorisasi peran, integritas data, dan perhitungan metrik evaluasi.

## 1. Tech Stack

- **Framework**: Flutter 3.x (Dart 3.x)
- **HTTP Client**: Dio (terpusat di `lib/utils/request.dart`)
- **State Management**: Provider (`ChangeNotifier` terpusat di `lib/store/`)
- **Lokalisasi**: Flutter gen-l10n dengan file ARB (`id_ID` default, `en_US`, `ko_KR`)
- **Asset Generation**: FlutterGen (`flutter_gen_runner` & `build_runner`)
- **Tipografi**: Pretendard
- **Grafik**: `fl_chart` (grafik batang agreement dan donut komposisi sesi)
- **Navigasi bawah**: `google_nav_bar` (`GNav` untuk menu inti sesuai peran, ditambah sidebar menu sekunder)
- **Desain UI**: Hybrid Material 3 (`ThemeData` dengan custom palette) dan Cupertino (dialog konfirmasi, action sheet, segmented control inspeksi)

## 2. Struktur Proyek

```text
lib/
├── api/                   # Deklarasi request API (auth, master data, dll.)
├── components/            # Komponen UI reusable yang business-agnostic
│   ├── buttons/           # Tombol aplikasi
│   ├── common/            # Shell merek: backdrop, top bar, hero, panel, dropdown bahasa
│   ├── dashboard/         # Kartu KPI, header seksi, state card, chip status
│   └── forms/             # Input teks aplikasi
├── constants/             # Konstanta global dan enum aplikasi
├── generated/
│   ├── assets/            # Kode asset hasil generate (FlutterGen)
│   └── localization/      # Kode lokalisasi hasil generate (gen-l10n)
├── l10n/                  # Sumber ARB (app_id.arb, app_en.arb, app_ko.arb)
├── model/                 # Typed model data (serialisasi JSON)
│   ├── auth/              # Login/register request dan sesi login
│   ├── user/              # User dan TeamSummary (UserResource)
│   ├── master_data/       # Plant, Team, PartType, Sample, SampleKeyHistory
│   ├── session/           # InspectionSession, SessionSample, Participant, Trial, Result
│   ├── report/            # SessionSummary, SessionAgreement, SessionEvaluationResult, EvaluationParticipant, GrrEvaluation
│   └── model_json.dart    # Helper parsing JSON toleran yang dipakai semua model
├── pages/                 # Halaman UI / routing
├── router/                # Konfigurasi router navigasi
├── store/                 # State management Provider
├── theme/                 # Sistem tema, palet warna, dan tipografi
├── utils/                 # Client Dio, AppConfig, storage, dan mapper error
├── bootstrap.dart
└── main.dart
```

### Batas Import

- `model/**` tidak boleh mengimpor `api/**`, `pages/**`, atau `store/**`.
- `api/**` tidak boleh mengimpor `pages/**`.
- `components/**` tidak boleh bergantung pada halaman bisnis.

## 3. Lapisan Model

Model Flutter disinkronkan dengan model Eloquent Laravel di `app/Models` dan `app/Http/Resources`:

| Model Flutter | Sumber Laravel | Identifier publik |
|---|---|---|
| `User` | `User` / `UserResource` | `id` (UUID) |
| `TeamSummary` | `UserResource.team` | `id` (integer) |
| `Plant` | `Plant` / `PlantResource` | `id` (integer) |
| `Team` | `Team` / `TeamResource` | `id` (integer) |
| `PartType` | `PartType` / `PartTypeResource` | `id` (integer) |
| `Sample` | `Sample` / `SampleResource` | `id` (integer) |
| `SampleKeyHistory` | `SampleKeyHistory` / `SampleKeyHistoryResource` | `id` (integer) |
| `SessionSummary` | daftar sesi `GET /sessions` | `id` (uuid) |
| `SessionEvaluationResult` | `SessionMetricsResource` | — |
| `EvaluationParticipant` | peserta pada `SessionMetricsResource` | `participant_id` |
| `SessionAgreement` | `SessionAgreementResult` | — |
| `SessionEvaluationSummary` | computed evaluation session summary | `id` (uuid) |
| `GrrEvaluation` | `GrrEvaluation` | belum ditetapkan kontrak |

Aturan yang dijaga oleh lapisan model:

- Nilai enum dari backend yang tidak dikenal tidak pernah membuat aplikasi crash; nilainya dipetakan ke `null` (status "tidak diketahui").
- Metrik desimal (`decimal:2` di Laravel) diterima sebagai string maupun angka, lalu di-parse menjadi `double?`. `null` berarti "tidak tersedia".
- `Verdict` tetap `good`/`defect`; label terjemahan hanya untuk tampilan.
- ID internal (bigint) pada model tidak pernah dipakai sebagai identifier publik; resource memakai `id` (UUID) atau `participant_id`.
- Serialisasi mengikuti nama field kontrak, termasuk `agreement`, `participants`, dan hitungan metrik evaluasi.

## 4. Konfigurasi Lingkungan

Konfigurasi runtime diinjeksi saat build menggunakan `--dart-define` melalui `AppConfig`:

| Key | Default | Deskripsi |
|---|---|---|
| `API_BASE_URL` | `http://10.0.2.2:8000/api/v1` | URL basis API Laravel (termasuk prefix `/api/v1`) |
| `ENABLE_NETWORK_LOGS` | `false` (aktif di debug) | Mengaktifkan logging ringkas request Dio |

Contoh build dengan URL kustom:
```bash
flutter build apk --dart-define=API_BASE_URL=https://api.domain-anda.com/api/v1
```

Catatan Android:

- Izin `INTERNET` sudah dideklarasikan di manifest utama.
- HTTP cleartext hanya diizinkan pada build `debug` dan `profile` agar dapat terhubung ke backend lokal. Build `release` tetap memblokir cleartext; gunakan HTTPS untuk rilis.

## 5. Integrasi API

Semua request melewati satu instance Dio di `lib/utils/request.dart`:

- Base URL, timeout, header JSON, dan penanganan error dikonfigurasi terpusat.
- Token Sanctum dilampirkan melalui interceptor; token tidak pernah dicatat atau ditampilkan.
- Error dipetakan berdasarkan field `code`, bukan `message`.

### Endpoint yang tersedia

| Method | Path | Keterangan |
|---|---|---|
| `POST` | `/login` | Login dengan `employee_code` dan password |
| `POST` | `/register` | Registrasi akun inspector (selalu `pending`) |
| `GET` | `/user` | Profil pengguna saat ini |
| `POST` | `/logout` | Mencabut token aktif |
| `POST` | `/password` | Mengubah password |
| `GET` | `/sessions` | Daftar sesi inspeksi untuk dashboard |
| `POST` | `/sessions/{session}/close` | Menutup paksa sesi `in_progress` (Admin) |
| `GET` | `/sessions/{session}/evaluation` | Menghitung dan mengembalikan evaluasi atribusi (Admin, Manager) |
| `GET` | `/plants` | Daftar plant; filter `?search=` pada kode dan nama |
| `POST` | `/plants` | Membuat plant (Admin) |
| `PATCH` | `/plants/{plant}` | Mengubah plant (Admin) |
| `DELETE` | `/plants/{plant}` | Menghapus plant (Admin) |
| `GET` | `/part-types` | Daftar tipe part; filter `?search=` pada nama |
| `POST` | `/part-types` | Membuat tipe part (Admin) |
| `PATCH` | `/part-types/{part_type}` | Mengubah tipe part (Admin) |
| `DELETE` | `/part-types/{part_type}` | Menghapus tipe part (Admin) |
| `GET` | `/teams` | Daftar tim; filter `?plant_id=` dan `?search=` pada nama |
| `POST` | `/teams` | Membuat tim (Admin) |
| `PATCH` | `/teams/{team}` | Mengubah tim (Admin) |
| `DELETE` | `/teams/{team}` | Menghapus tim (Admin) |
| `GET` | `/samples` | Daftar sampel; filter `?part_type_id=` dan `?search=` pada kode |
| `POST` | `/samples` | Membuat sampel beserta answer key (Admin) |
| `PATCH` | `/samples/{sample}` | Mengubah sampel (Admin) |
| `DELETE` | `/samples/{sample}` | Menghapus sampel (Admin) |
| `GET` | `/samples/{sample}/key-histories` | Riwayat perubahan answer key (Admin, Manager) |

### Kode error yang ditangani

| `code` | Perilaku klien |
|---|---|
| `unauthenticated` | Hapus sesi dan kembali ke login |
| `invalid_credentials` | Tampilkan pesan kredensial salah |
| `account_pending` | Tampilkan status menunggu persetujuan |
| `account_inactive` | Tampilkan status akun nonaktif |
| `password_change_required` | Arahkan ke alur ubah password |
| `forbidden` | Tampilkan pesan akses ditolak |
| `not_found` | Tampilkan pesan data tidak ditemukan |
| `method_not_allowed` | Tampilkan pesan tidak didukung |
| `validation_failed` | Tampilkan error per field dari `errors` |
| `too_many_requests` | Minta pengguna menunggu |
| `http_error` | Tampilkan pesan error tak terduga |

### Batasan kontrak saat ini

`docs/api-contract.md` (revisi 14) sudah mendefinisikan endpoint sesi dan evaluasi. Bagian berikut masih belum dipublikasikan atau belum final di backend:

- Kriteria judgement dan ambang batasnya; backend hanya mengirim nilai `judgement` sesi.
- Repeatability.
- Evaluasi yang dipersistensi dan report/export.

Selain itu, klien belum mengimplementasikan alur pembuatan sesi (`POST /sessions`), mulai sesi, dan menjalankan inspeksi (`start-run`, `current-sample`); aksi Inspector saat ini hanya menampilkan pemberitahuan.

Evaluasi sesi kini menampilkan `agreement.between_agreement` dan `agreement.all_vs_standard` (string desimal atau `null`) bersama konteks `participants_compared`, `compared_samples` dan `excluded_samples`, serta metrik bagi-partisipan (`effectiveness`, `miss_rate`, `false_alarm_rate`) dan hitungan mentah (`decisions`, `correct_decisions`, `defect_decisions`, `good_decisions`, `missed_defects`, `false_alarms`, `timed_out_samples`). Flutter tidak pernah menghitung nilai ini; backend tetap satu-satunya sumber perhitungan. Perubahan kontrak harus disertai pembaruan salinan di `docs/api-contract.md` dan model/tes terkait.

## 6. Autentikasi

- Login memakai `employee_code` dan password.
- Registrasi mandiri selalu membuat akun `inspector` berstatus `pending`; role tidak pernah dikirim dari klien.
- Selama `must_change_password` aktif, `AuthGate` hanya menampilkan halaman **Ubah kata sandi**; profil dan logout tetap tersedia dari halaman itu. Laravel juga menolak endpoint lain dengan `403 password_change_required`.
- Halaman ubah kata sandi meminta kata sandi saat ini, kata sandi baru minimal 8 karakter, dan konfirmasi; setelah berhasil, flag `must_change_password` dibersihkan di sesi tersimpan tanpa mengubah token. Halaman yang sama dapat dibuka secara sukarela dari **Pengaturan → Keamanan**.
- Sesi disimpan melalui storage aman; password dan kata sandi sementara tidak pernah disimpan atau dicatat.
- Peran `admin`, `manager`, dan `inspector` hanya memengaruhi tampilan. Otorisasi tetap ditentukan Laravel Policy; aplikasi menangani `401` dan `403` dengan benar.

## 7. Dashboard Berbasis Peran

`DashboardPage` memakai shell visual yang sama dengan halaman login: backdrop gradien gelap, top bar merek, hero, dan panel konten melengkung. `GNav` di bagian bawah hanya memuat menu inti: **Dasbor** dan **Sesi** untuk semua peran, ditambah **Master Data** khusus Admin. Menu sekunder berada di sidebar yang dibuka dari top bar: Admin mendapat tautan cepat setiap seksi master data, dan semua peran mendapat **Pengaturan**, **Muat ulang**, dan **Keluar**. Daftar sesi dimuat sekali dari `GET /api/v1/sessions` melalui `DashboardSessionsStore` dan dipakai bersama oleh tab Dasbor dan Sesi. Manager memuat evaluasi sesi selesai terbaru melalui `DashboardMetricsStore`.

| Peran | Isi tab Dasbor | Sumber data |
|---|---|---|
| `inspector` | KPI sesi aktif/selesai/total, donut komposisi status sesi, dan daftar sesi aktif miliknya | `GET /sessions` |
| `manager` | KPI `agreement.all_vs_standard` + `judgement`, `between_agreement`, jumlah sesi selesai, grafik batang agreement, dan kartu evaluasi terbaru | `GET /sessions`, `GET /sessions/{session}/evaluation` |
| `admin` | KPI jumlah sesi, donut komposisi status sesi, dan daftar sesi `in_progress` dengan aksi tutup paksa | `GET /sessions` |

Tab **Sesi** menampilkan seluruh sesi yang dikembalikan backend dengan filter status di sisi klien (tanpa request tambahan). Aksi per baris mengikuti peran: Admin dapat menutup paksa sesi `in_progress`, Admin/Manager dapat membuka evaluasi sesi `completed`, dan Inspector mendapat pemberitahuan bahwa alur inspeksi belum tersedia. **Pengaturan** dibuka dari sidebar sebagai halaman mandiri dan menampilkan pilihan bahasa yang sama.

Aturan tampilan:

- Semua persentase, hitungan, dan `judgement` berasal dari backend; Flutter tidak menghitung atau menyimpulkan nilai apa pun.
- Metrik `null` ditampilkan sebagai "tidak tersedia" (`N/A`), bukan `0.00`; grafik melewatkan batang untuk nilai `null` alih-alih menggambarnya sebagai nol.
- Grafik komposisi sesi (Admin/Inspector) dan grafik agreement (Manager) berada di awal panel Dasbor agar terlihat tanpa menggulir pada layar ponsel; kartu KPI dan daftar rincian mengikuti di bawahnya. Grafik hanya tampil bila datanya ada: daftar sesi tidak kosong, atau sesi selesai terbaru memiliki nilai agreement.
- Warna `judgement`: `acceptable` hijau, `marginal` kuning, `unacceptable` merah.
- Inspector tidak pernah memanggil endpoint evaluasi; akses tersebut akan ditolak dengan `403 forbidden`.
- Tutup paksa hanya tersedia untuk Admin pada sesi `in_progress` dan memakai dialog konfirmasi Cupertino.
- Muat ulang tersedia lewat tarik-untuk-menyegarkan dan menu aksi pada top bar; menu yang sama memuat aksi keluar.
- Komponen dashboard yang business-agnostic berada di `lib/components/dashboard/`; widget khusus fitur (kartu sesi, badge judgement, grafik, aksi sesi) berada di `lib/pages/dashboard/`.

### 7.1 Master Data (Admin)

Tab **Master Data** hanya muncul untuk Admin dan mengelola empat seksi melalui `MasterDataStore`:

- **plant**: kode, nama, dan status aktif.
- **Tipe part**: nama.
- **Tim**: nama dan plant induk, dengan filter per plant.
- **Sampel**: kode, tipe part, dan answer key `good`/`defect`, dengan filter per tipe part dan akses ke riwayat answer key.

Perilaku yang dijaga:

- Daftar, pencarian, filter, pembuatan, perubahan, dan penghapusan memakai endpoint master data di atas; Laravel tetap menjadi otoritas validasi, keunikan, dan otorisasi. Klien hanya menampilkan hasil backend.
- Form memakai bottom sheet Material; dialog konfirmasi hapus dan pemilih satu nilai memakai kontrol Cupertino. Nilai `good`/`defect` dikirim apa adanya, tanpa diterjemahkan.
- Nama dan kode plant (misalnya "Plant A", "Warehouse B") adalah data dari API dan tidak pernah diterjemahkan.
- Setelah perubahan answer key, riwayat diambil dari `GET /samples/{sample}/key-histories`; klien tidak menyusun riwayat sendiri.
- Manager hanya memiliki akses baca ke master data melalui API; UI master data saat ini hanya ditampilkan untuk Admin. Inspector menerima `403 forbidden` dari backend.
- Pagination mengikuti kontrak: klien mengirim `?page=N` dan membaca `meta` (`current_page`, `last_page`, `per_page`, `total`). Ukuran halaman ditetapkan server (50), klien tidak pernah mengirim `per_page`. Tombol **Muat lebih banyak** mengambil halaman berikutnya dan menambahkan barisnya tanpa mengganti data yang sudah tampil; pencarian, filter, atau tarik-untuk-menyegarkan kembali ke halaman pertama. Setelah simpan atau hapus, halaman yang sudah dicapai dimuat ulang agar daftar tetap konsisten.

### 7.2 Manajemen Pengguna (Admin)

Menu **Pengguna** dibuka khusus Admin melalui seksi **Administrasi** di sidebar (`/users`) dan dikelola melalui `UsersStore`:

- **Filter**: filter status (`pending`, `active`, `inactive`) dan peran (`admin`, `manager`, `inspector`) dikirim ke `GET /users?status=&role=`. Ukuran halaman ditetapkan server (20).
- **Pembuatan Akun**: admin membuat akun melalui form sheet `POST /users` (dengan pilihan peran dan tim opsional). Response mengembalikan `temporary_password` persis satu kali, yang ditampilkan sekali saja melalui dialog konfirmasi dengan tombol salin dan tidak pernah disimpan atau dicatat di log.
- **Persetujuan Akun (`pending`)**: `POST /users/{user}/approve` mewajibkan tim sebelum mengaktifkan akun.
- **Atur Ulang Kata Sandi**: `POST /users/{user}/reset-password` menghasilkan kata sandi sementara baru, mengakhiri semua sesi target, dan menampilkan kata sandi baru persis satu kali. Aksi self-targeting disembunyikan di UI (backend menolak dengan `403 forbidden`).
- **Aktifkan Kembali / Nonaktifkan**: `POST /users/{user}/reactivate` (mewajibkan tim bila akun tidak memiliki tim) dan `POST /users/{user}/deactivate`.
- **Ubah Profil**: `PATCH /users/{user}` mengubah nama dan tim. Saat admin mengubah akunnya sendiri, pemilih tim disembunyikan karena backend melarang perubahan tim mandiri.
- **Hapus Akun**: `DELETE /users/{user}` dengan dialog konfirmasi Cupertino. Self-deletion disembunyikan.

## 8. Lokalisasi

- Bahasa: `id_ID` (default), `en_US`, dan `ko_KR`.
- Preferensi bahasa disimpan dan dipulihkan saat startup. Bahasa Indonesia dipakai bila belum ada preferensi; locale perangkat tidak menimpa preferensi eksplisit.
- Semua teks antarmuka berasal dari ARB. Nama field API, nilai enum, status, verdict, UUID, dan `code` error tidak pernah diterjemahkan.
- Format tanggal, angka, dan persentase mengikuti locale tanpa mengubah nilai dasarnya.

## 9. Perintah Pengembangan

### Instalasi Dependensi
```bash
flutter pub get
```

### Generasi Kode Asset (FlutterGen)
Jalankan setelah menambah atau memperbarui asset di `pubspec.yaml`:
```bash
dart run build_runner build
```

### Generasi Kode Lokalisasi (l10n)
Jalankan setelah memperbarui file ARB di `lib/l10n/`:
```bash
flutter gen-l10n
```

### Analisis Kode dan Format
```bash
flutter analyze
dart format .
```

### Menjalankan Pengujian
```bash
flutter test
```

### Build APK / App Bundle
```bash
flutter build apk
flutter build appbundle
```

## 10. Sumber Kontrak API & Pedoman

- **API Contract**: [docs/api-contract.md](docs/api-contract.md)
- **Pedoman Pengembang**: [AGENTS.md](AGENTS.md)

## 11. Glosarium: plant

`Plant` adalah bangunan produksi atau gudang milik pabrik (BCP, UCP, Plant A-G, Warehouse A-G), bukan tanaman.

- Identifier kode (`Plant`, `plants`, `plant_id`) dan field API tidak pernah berubah.
- Label UI: Indonesia dan Inggris "plant", Korea "공장" (menunggu konfirmasi penutur asli; tidak pernah 식물).
- Nama dan kode plant berasal dari API dan tidak diterjemahkan.
- Ikon memakai bangunan (`Icons.factory_outlined` untuk konsep plant), bukan ikon tanaman atau daun.
