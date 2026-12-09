# Attribute Agreement Analysis Flutter Client

Aplikasi mobile Flutter untuk Attribute Agreement Analysis (AAA). Aplikasi ini berkomunikasi dengan backend Laravel REST API sebagai satu-satunya sumber kebenaran (*single source of truth*) untuk aturan bisnis, autentikasi Sanctum, otorisasi peran, integritas data, dan perhitungan metrik evaluasi.

## 1. Tech Stack

- **Framework**: Flutter 3.x (Dart 3.x)
- **HTTP Client**: Dio (terpusat di `lib/utils/request.dart`)
- **State Management**: Provider (`ChangeNotifier` terpusat di `lib/store/`)
- **Lokalisasi**: Flutter gen-l10n dengan file ARB (`id_ID` default, `en_US`, `ko_KR`)
- **Asset Generation**: FlutterGen (`flutter_gen_runner` & `build_runner`)
- **Ikon launcher Android**: `flutter_launcher_icons` (adaptive + fallback)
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
│   ├── common/            # Shell merek: backdrop, top bar, hero, panel, toggle tema, dropdown bahasa, skeleton dasar
│   ├── dashboard/         # Kartu KPI, skeleton dasbor, header seksi, state card, chip status
│   └── forms/             # Input teks aplikasi
├── constants/             # Konstanta global dan enum aplikasi
├── generated/
│   ├── assets/            # Kode asset hasil generate (FlutterGen)
│   └── localization/      # Kode lokalisasi hasil generate (gen-l10n)
├── l10n/                  # Sumber ARB (app_id.arb, app_en.arb, app_ko.arb)
├── model/                 # Typed model data (serialisasi JSON)
│   ├── auth/              # Login/register request dan sesi login
│   ├── user/              # User, TeamSummary, UserImport template/preview/confirm models
│   ├── master_data/       # Plant, Line, Team, PartType, Sample, SampleKeyHistory
│   ├── session/           # InspectionSession, SessionSample, Participant, Result
│   ├── report/            # SessionSummary, SessionAgreement, SessionEvaluationResult,
│   │                      # EvaluationParticipant, ParticipantMetrics, ReportExport
│   └── model_json.dart    # Helper parsing JSON toleran yang dipakai semua model
├── pages/                 # Halaman UI / routing
├── router/                # Konfigurasi router navigasi
├── store/                 # State management Provider
├── theme/                 # Sistem tema, palet warna, dan tipografi
├── utils/                 # Client Dio, AppConfig, storage, file service, dan mapper error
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
| `Line` | `Line` / `LineResource` | `id` (integer) |
| `Team` | `Team` / `TeamResource` | `id` (integer) |
| `PartType` | `PartType` / `PartTypeResource` | `id` (integer) |
| `Sample` | `Sample` / `SampleResource` | `id` (integer) |
| `SampleKeyHistory` | `SampleKeyHistory` / `SampleKeyHistoryResource` | `id` (integer) |
| `SessionSummary` | daftar sesi `GET /sessions` | `id` (uuid) |
| `SessionEvaluationResult` | `SessionMetricsResource` | — |
| `EvaluationParticipant` | peserta pada `SessionMetricsResource` | `participant_id` |
| `SessionAgreement` | `agreement` pada evaluasi sesi | — |
| `SessionReportSummary` | shared evaluation/results session header | `id` (uuid) |
| `ParticipantMetrics` | `participants[].metrics` pada evaluasi sesi | — |
| `UserImportTemplateDownload` | `GET /users/import/template` | — |
| `UserImportPreview`, `UserImportConfirmation` | `POST /users/import/*` | `id` / `import_batch_id` |
| `ReportExport` | `POST /sessions/{session}/exports`, `GET /exports/{export}` | `id` (uuid) |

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
- Template impor diunduh lewat Dio client bersama (memakai header Bearer), lalu disimpan oleh `PlatformImportTemplateFileService` di direktori privat `files/import_templates/` (`path_provider`). `FileProvider` dengan authority `${applicationId}.fileprovider` dan `res/xml/file_paths.xml` memberi izin baca sementara. MethodChannel `com.taekwang.aaa/template_file` (`openFile`) membuka berkas melalui `ACTION_VIEW` dengan `FLAG_GRANT_READ_URI_PERMISSION`; `url_launcher` tidak dipakai untuk URI `content://` karena tidak menambahkan flag tersebut. Manifest mendeklarasikan `queries` untuk MIME `text/csv` dan XLSX agar aplikasi pengolah berkas tetap terlihat pada Android 11+.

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
| `GET` | `/users` | Daftar pengguna; filter `?status=` dan `?role=` (Admin) |
| `POST` | `/users` | Membuat akun; mengembalikan `temporary_password` sekali (Admin) |
| `GET` | `/users/import/template?format=xlsx\|csv` | Mengunduh templat impor kosong; `format` default `xlsx` (Admin) |
| `POST` | `/users/import/preview` | Mengurai CSV/XLSX menjadi tinjauan tanpa mengubah akun (multipart, Admin) |
| `POST` | `/users/import/{batch}/confirm` | Menerapkan tinjauan; mengembalikan kata sandi sementara sekali (Admin) |
| `GET` | `/users/{user}` | Detail satu pengguna (Admin atau diri sendiri) |
| `PATCH` | `/users/{user}` | Mengubah nama; `team_id` hanya untuk Admin |
| `POST` | `/users/{user}/approve` | Menyetujui akun `pending` dan menetapkan tim (Admin) |
| `POST` | `/users/{user}/reset-password` | Mengatur ulang kata sandi; mencabut semua token (Admin, bukan diri sendiri) |
| `POST` | `/users/{user}/reactivate` | Mengaktifkan kembali akun `inactive` (Admin) |
| `POST` | `/users/{user}/deactivate` | Menonaktifkan akun dan mencabut tokennya (Admin) |
| `DELETE` | `/users/{user}` | Menghapus akun secara lunak (Admin) |
| `GET` | `/sessions` | Daftar sesi; filter `?status=`, `?team_id=`, `?part_type_id=` |
| `POST` | `/sessions` | Membuat sesi `draft` beserta sampel dan peserta (Admin) |
| `GET` | `/sessions/{session}` | Detail sesi: sampel, peserta, status, dan batas waktu |
| `PATCH` | `/sessions/{session}` | Mengubah sebagian sesi `draft` (Admin) |
| `POST` | `/sessions/{session}/start` | Mengubah sesi `draft` menjadi `in_progress` (Admin) |
| `POST` | `/sessions/{session}/close` | Menutup paksa sesi `in_progress` (Admin) |
| `DELETE` | `/sessions/{session}` | Menghapus sesi `draft` (Admin) |
| `GET` | `/sessions/{session}/evaluation` | Menghitung dan mengembalikan evaluasi atribusi (Admin, Manager) |
| `POST` | `/sessions/{session}/exports` | Membuat antrean ekspor evaluasi `xlsx`/`csv` (Admin, Manager) |
| `GET` | `/exports/{export}` | Memantau status ekspor hingga terminal (Admin, Manager) |
| `GET` | `/exports/{export}/download` | Mengunduh berkas ekspor yang sudah selesai (Admin, Manager) |
| `GET` | `/sessions/{session}/results` | Hasil tersimpan per peserta (Admin, Manager; Inspector hanya barisnya sendiri) |
| `POST` | `/sessions/{session}/start-run` | Memulai/melanjutkan inspeksi Inspector dan mengembalikan sampel berikutnya |
| `GET` | `/sessions/{session}/current-sample` | Sampel berikutnya yang wajib dijawab Inspector, atau `null` bila selesai |
| `POST` | `/sessions/{session}/results` | Menyimpan satu hasil (`answered`/`timed_out`) untuk sampel aktif (Inspector) |
| `GET` | `/plants` | Daftar plant; filter `search`, `code`, `is_active` (satu atau beberapa nilai) |
| `POST` | `/plants` | Membuat plant (Admin) |
| `PATCH` | `/plants/{plant}` | Mengubah plant (Admin) |
| `DELETE` | `/plants/{plant}` | Menghapus plant (Admin) |
| `GET` | `/lines` | Daftar lini produksi; filter `plant_id`, `search`, `code`, `is_active` (satu atau beberapa nilai) |
| `POST` | `/lines` | Membuat lini produksi (Admin) |
| `PATCH` | `/lines/{line}` | Mengubah lini produksi (Admin) |
| `DELETE` | `/lines/{line}` | Menghapus lini produksi (Admin) |
| `GET` | `/part-types` | Daftar tipe part; filter `search`, `name` (satu atau beberapa nilai) |
| `POST` | `/part-types` | Membuat tipe part (Admin) |
| `PATCH` | `/part-types/{part_type}` | Mengubah tipe part (Admin) |
| `DELETE` | `/part-types/{part_type}` | Menghapus tipe part (Admin) |
| `GET` | `/teams` | Daftar tim; filter `plant_id`, `search`, `name` (satu atau beberapa nilai) |
| `POST` | `/teams` | Membuat tim (Admin) |
| `PATCH` | `/teams/{team}` | Mengubah tim (Admin) |
| `DELETE` | `/teams/{team}` | Menghapus tim (Admin) |
| `GET` | `/samples` | Daftar sampel; filter `part_type_id`, `search`, `code`, `answer_key` (satu atau beberapa nilai) |
| `POST` | `/samples` | Membuat sampel beserta answer key (Admin) |
| `PATCH` | `/samples/{sample}` | Mengubah sampel (Admin) |
| `DELETE` | `/samples/{sample}` | Menghapus sampel (Admin) |
| `GET` | `/samples/{sample}/key-histories` | Riwayat perubahan answer key (Admin, Manager) |
| `GET` | `/activity-logs` | Log aktivitas administratif terbaru, hanya-baca (Admin) |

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
| `too_many_requests` | Minta pengguna menunggu; bila backend mengirim header `Retry-After`, pesan menampilkan jumlah detiknya |
| `http_error` | Tampilkan pesan error tak terduga |

### Batasan kontrak saat ini

`docs/api-contract.md` (revisi 28) sudah mendefinisikan endpoint sesi, evaluasi, ekspor, impor pengguna (termasuk unduh templat, `line_code`, `line_id`, issue `line_not_found`), dan log aktivitas. Bagian berikut masih belum dipublikasikan atau belum final di backend dan sengaja tidak dipanggil klien:

- Judgement dan ambang batas per partisipan. Backend mengirim `agreement.judgement` tingkat sesi (`acceptable`, `marginal`, `unacceptable`, atau `null`) dari `all_vs_standard`, tetapi tidak mengirim ambang batas sebagai data.
- Repeatability.
- Evaluasi yang dipersistensi di server; endpoint evaluasi dihitung ulang setiap kali dipanggil dan bersifat hanya-baca.

Kontrak revisi 25 mempertahankan `PUT`/`PATCH /sessions/{session}` untuk mengubah sebagian sesi `draft` (`session_date`, `response_time_limit_ms`, `sample_ids`, `participant_ids`; `team_id` dan `part_type_id` sesi immutable). Klien memakai `PATCH` melalui aksi **Ubah sesi** pada detail draft; untuk mengubah tim atau `part_type_id` sesi, draft harus dihapus dan dibuat ulang. Tipe part lain dari sesi tidak immutable: Admin dapat menambah atau menghapusnya pada draf lewat `sample_ids`.

Klien sudah mengimplementasikan pembuatan sesi (`POST /sessions`), edit draft (`PATCH /sessions/{session}`), detail sesi, mulai sesi (`POST /sessions/{session}/start`), tutup paksa, hapus `draft`, daftar hasil tersimpan (`GET /sessions/{session}/results`), dan alur inspeksi Inspector (`start-run`, `current-sample`, pengiriman hasil).

Evaluasi sesi menampilkan `agreement.between_agreement`, `agreement.all_vs_standard`, dan `agreement.judgement` (string desimal/`null` untuk dua pertama; enum backend untuk judgement) bersama konteks `participants_compared`, `compared_samples` dan `excluded_samples`, serta metrik bagi-partisipan (`effectiveness`, `miss_rate`, `false_alarm_rate`) dan hitungan mentah (`decisions`, `correct_decisions`, `defect_decisions`, `good_decisions`, `missed_defects`, `false_alarms`, `timed_out_samples`). Flutter tidak pernah menghitung nilai ini; backend tetap satu-satunya sumber perhitungan. Dari halaman evaluasi, Admin dan Manager dapat membuka sheet **Ekspor evaluasi** untuk membuat berkas `xlsx` atau `csv`, memantau status hingga terminal, lalu mengunduh berkas lewat endpoint unduh backend dengan Dio terautentikasi (bearer Sanctum) dan membukanya dari penyimpanan privat aplikasi. Inspector tidak menerima aksi ekspor. Klien tidak membuka `download_url` di browser karena browser tidak mengirim header auth. Polling dihentikan lebih awal jika backend mengirim status yang tidak dikenal atau batas poll tercapai; pengguna dapat memakai **Perbarui status** untuk mencoba lagi. Ini hanya pengaman klien terhadap permintaan tanpa henti dan tidak mengubah status atau aturan backend. Perubahan kontrak harus disertai pembaruan salinan di `docs/api-contract.md` dan model/tes terkait.

Satu sesi dapat memuat beberapa tipe part. Sheet pembuatan/edit menampilkan seluruh sampel dari semua tipe part yang dikelompokkan per tipe part (utama lebih dulu); minimal satu sampel harus berasal dari tipe part utama, dan urutan inspeksi mengikuti urutan pemilihan sampel. Backend yang memvalidasi aturan tersebut; klien hanya mencegah pengiriman yang jelas-jelas tidak memenuhi syarat.

Revisi 25 menambahkan `part_types` pada respons evaluasi: setiap entri memuat `part_type_id`, `part_type_name` (snapshot dari sampel sesi), `is_primary`, `samples_count`, `participants`, dan `agreement` dengan bentuk yang sama seperti total sesi. Klien menampilkannya di bawah **Evaluasi per tipe part** untuk Admin/Manager; penilaian tetap hanya dari `agreement.judgement` backend, dan tidak ada judgement per tipe part yang dihitung sendiri. Detail sesi juga memuat `part_type_ids`/`part_types`, sedangkan tiap sampel sesi menyimpan snapshot `part_type_id`/`part_type_name` agar sejarah tidak berubah saat master data diubah. Semua nilai tersebut diparsing apa adanya.

Berkas ekspor revisi 25 menggunakan `record_type` (`session`, `participant`, `part_type`, `part_type_participant`) dan menambahkan kolom `part_type_id`, `part_type_name`, `is_primary`, serta `samples_count`. Klien hanya mengunduh dan membuka berkas dari `download_url` backend; ia tidak mengurai isi CSV/XLSX, tidak menurunkan judgement atau ambang batas, dan tidak mengubah format kolom.

## 6. Autentikasi

- Login memakai `employee_code` dan password.
- Registrasi mandiri selalu membuat akun `inspector` berstatus `pending`; role tidak pernah dikirim dari klien.
- Selama `must_change_password` aktif, `AuthGate` hanya menampilkan halaman **Ubah kata sandi**, dan router mengalihkan semua rute bernama lain ke halaman itu. Profil (`GET /user`) dan logout tetap tersedia. Bila endpoint lain menjawab `403 password_change_required`, klien menandai sesi dan langsung mengunci navigasi. Saat dasbor dibuka, profil disegarkan sekali dari `GET /user` agar perubahan peran, status, tim, atau flag kata sandi dari backend segera tercermin.
- Halaman ubah kata sandi meminta kata sandi saat ini, kata sandi baru minimal 8 karakter, dan konfirmasi; setelah berhasil, flag `must_change_password` dibersihkan di sesi tersimpan tanpa mengubah token. Halaman yang sama dapat dibuka secara sukarela dari **Pengaturan → Keamanan**.
- Sesi disimpan melalui storage aman; password dan kata sandi sementara tidak pernah disimpan atau dicatat.
- Peran `admin`, `manager`, dan `inspector` hanya memengaruhi tampilan. Otorisasi tetap ditentukan Laravel Policy; aplikasi menangani `401` dan `403` dengan benar.

## 7. Dashboard Berbasis Peran

`DashboardPage` memakai shell visual yang sama dengan halaman login: backdrop gradien gelap, hero, dan panel konten melengkung. Top bar dasbor hanya berisi tombol menu sidebar dan **toggle terang/gelap**; logo, nama perusahaan, dan "Digital AAA System" tidak ditampilkan lagi di dasbor tetapi tetap ada di login/register. Dropdown bahasa hanya tersedia di halaman login/register dan Pengaturan. `GNav` di bagian bawah hanya memuat menu inti: **Dasbor** dan **Sesi** untuk semua peran, ditambah **Master Data** untuk Admin dan Manager (Manager hanya-baca). Menu sekunder berada di sidebar yang dibuka dari top bar: Admin mendapat tautan cepat manajemen pengguna, log aktivitas, pembuatan sesi, dan setiap seksi master data, sedangkan semua peran mendapat **Pengaturan**, **Muat ulang**, dan **Keluar**. Daftar sesi dimuat sekali dari `GET /api/v1/sessions` melalui `DashboardSessionsStore` dan dipakai bersama oleh tab Dasbor dan Sesi. Manager memuat evaluasi sesi selesai terbaru melalui `DashboardMetricsStore`.

| Peran | Isi tab Dasbor | Sumber data |
|---|---|---|
| `inspector` | KPI sesi aktif/selesai/total, donut komposisi status sesi, dan daftar sesi aktif miliknya | `GET /sessions` |
| `manager` | KPI `agreement.all_vs_standard` + `judgement`, `between_agreement`, jumlah sesi selesai, grafik batang agreement, dan kartu evaluasi terbaru | `GET /sessions`, `GET /sessions/{session}/evaluation` |
| `admin` | KPI jumlah sesi, donut komposisi status sesi, dan daftar sesi `in_progress` dengan aksi tutup paksa | `GET /sessions` |

Tab **Sesi** menampilkan seluruh sesi yang dikembalikan backend. Filter status diterapkan di sisi klien, sedangkan filter **Tim** dan **Tipe part** dikirim ke backend sebagai `?team_id=` dan `?part_type_id=` melalui `DashboardSessionsStore`. Aksi per baris mengikuti peran: Admin dapat membuat sesi baru, menutup paksa sesi `in_progress`, dan membuka detail setiap sesi; Admin/Manager dapat membuka evaluasi sesi `completed`; Inspector dapat membuka detail sesinya dan memulai inspeksi pada sesi `in_progress`.

Halaman detail sesi juga menyediakan **Lihat hasil** untuk sesi yang sudah dimulai. Halaman hasil menampilkan setiap peserta beserta hasil tersimpan per sampel (`answered`/`timed_out`, verdict, waktu respons, dan waktu jawab) sesuai urutan `position` dari backend. Inspector hanya menerima baris pesertanya sendiri; Admin/Manager melihat semua peserta dan answer key. Klien tidak menghitung ulang metrik apa pun dan tidak pernah menampilkan verdict untuk baris `timed_out`.

Alur pembuatan sesi dibuka dari tombol **Buat sesi baru** di tab Sesi, tautan sidebar Admin, atau aksi pada keadaan kosong. Sheet meminta tanggal, tim, satu atau beberapa tipe part, sampel dari setiap tipe part yang dipilih (minimal satu), batas waktu respons, dan menghitung peserta dari seluruh inspektur aktif tim yang dipilih (semua halaman `GET /users?status=active&role=inspector`, di-cache terpisah dari daftar manajemen pengguna). Sheet memuat sendiri tim, tipe part, dan seluruh sampel melalui `ensureSectionLoaded`, tanpa memakai pencarian atau filter yang tersisa dari layar Master Data. Tipe part dipilih lewat chip multi-pilih tanpa hierarki utama/bawahan: satu sesi dapat memuat sampel dari beberapa tipe part sekaligus. Sampel baru muncul setelah setidaknya satu tipe part dipilih, dan menghapus tipe part juga menghapus sampelnya dari pilihan. Kontrak masih menyimpan satu `part_type_id` per sesi, jadi saat membuat sesi klien mengirim tipe part pertama yang dipilih dan memiliki sampel terpilih. Bila tim, tipe part, atau inspektur belum tersedia, sheet menampilkan pemberitahuan data referensi. Setelah `POST /sessions` berhasil, pengguna diarahkan ke halaman detail sesi baru. Halaman detail menampilkan status, tanggal, tim, tipe part (berupa daftar bila lebih dari satu), batas waktu, daftar sampel, dan daftar peserta. Answer key hanya ditampilkan untuk Admin/Manager: backend tidak mengirimkannya kepada Inspector dan klien tetap menyaringnya berdasarkan peran. Aksi **Ubah sesi**, **Mulai sesi**, dan **Hapus sesi** tersedia untuk `draft` pada Admin, sedangkan **Tutup paksa** tersedia untuk `in_progress`. **Ubah sesi** membuka sheet yang sama dengan pembuatan tetapi tanggal, batas waktu, sampel, dan peserta sudah terisi dari detail sesi; tim ditampilkan dalam keadaan terkunci karena immutable menurut kontrak; chip tipe part asal sesi juga terkunci dan minimal satu sampelnya harus tetap dipilih, sedangkan tipe part lain dapat ditambah atau dihapus beserta sampelnya, dan peserta draft dapat dipilih satu per satu. Sheet hanya mengirim field yang benar-benar berubah dalam `PATCH /sessions/{session}`; bila tidak ada perubahan, tidak ada request. Sheet menyediakan kolom pencarian kode sampel dan pencarian inspektur (nama atau TT ID); keduanya hanya menyaring daftar yang sudah dimuat di klien, tidak mengubah filter layar Master Data, dan tidak menambah request. Pada mode buat, seluruh inspektur aktif tim otomatis terpilih dan Admin dapat melepas centang inspektur tertentu; pencarian hanya menyembunyikan chip tanpa mengubah pilihan. Pada mode ubah, pencarian itu menyaring daftar peserta yang dapat dicentang. Setelah `PATCH` berhasil, detail dimuat ulang dari backend. Aksi **Mulai sesi** dan **Hapus sesi** memakai dialog konfirmasi Cupertino; semua aksi hasilnya dimuat ulang dari backend.

**Alur inspeksi Inspector** dibuka dari kartu sesi `in_progress` di tab Sesi/Dasbor atau dari tombol **Mulai inspeksi** pada detail sesi. Halaman `/sessions/{session}/run` memanggil `POST /sessions/{session}/start-run` sekali, lalu hanya menampilkan `current_sample` yang dikembalikan backend sehingga urutan `position` tidak pernah dipilih klien. Setiap jawaban mengirim `session_sample_id`, `outcome`, `verdict` (dihilangkan untuk `timed_out`), `response_time_ms` dari stopwatch perangkat, dan `answered_at`. Saat batas waktu sesi tercapai, halaman otomatis mengirim `timed_out` dengan `response_time_ms` sebesar batas tersebut; jawaban yang dikirim setelah batas juga dicatat sebagai `timed_out`, bukan `answered` yang terlambat. Pengiriman ulang memakai payload identik agar idempoten di backend: kegagalan menampilkan aksi **Kirim ulang** dan **Muat ulang sampel** tanpa mengganti jawaban. Klien tidak menyimpan antrean offline persisten; bila sesi ditutup paksa, `current_sample` menjadi `null` dan halaman menampilkan keadaan selesai/ditutup tanpa mengarang verdict atau timeout. Inspector tidak pernah menerima answer key pada alur ini.

**Pengaturan** dibuka dari sidebar sebagai halaman mandiri dan menjadi satu-satunya pemilih bahasa di dalam aplikasi setelah login. Pengaturan juga menyediakan pilihan tema **Ikuti sistem**, **Terang**, dan **Gelap**. Toggle di top bar dasbor membalik antara terang dan gelap; ikonnya menunjukkan tema yang sedang aktif, termasuk hasil resolusi tema sistem Android. Preferensi tema disimpan dan dipulihkan saat startup dengan **Ikuti sistem** sebagai default.

Aturan tampilan:

- Semua persentase, hitungan, dan `judgement` berasal dari backend; Flutter tidak menghitung atau menyimpulkan nilai apa pun.
- Metrik `null` ditampilkan sebagai "tidak tersedia" (`N/A`), bukan `0.00`; grafik melewatkan batang untuk nilai `null` alih-alih menggambarnya sebagai nol.
- Grafik komposisi sesi (Admin/Inspector) dan grafik agreement (Manager) berada di awal panel Dasbor; kartu KPI dan daftar rincian mengikuti di bawahnya. Seluruh halaman dasbor—top bar, hero, dan panel—berada dalam satu area gulir, jadi hero ikut naik saat konten digulir. `GNav` tetap menempel di bawah. Grafik hanya tampil bila datanya ada: daftar sesi tidak kosong, atau sesi selesai terbaru memiliki nilai agreement.
- Saat daftar sesi atau evaluasi Manager belum tersedia, Dasbor dan tab Sesi menampilkan skeleton yang mengikuti bentuk kartu, KPI, dan daftar sesi. Skeleton hanya dipakai untuk pemuatan awal; spinner/progres deterministik tetap dipakai untuk aksi kirim dan pengiriman jawaban inspeksi. Halaman login/register tidak memakai skeleton ini.
- Warna `judgement`: `acceptable` hijau, `marginal` kuning, `unacceptable` merah.
- Inspector tidak pernah memanggil endpoint evaluasi; akses tersebut akan ditolak dengan `403 forbidden`.
- Tutup paksa hanya tersedia untuk Admin pada sesi `in_progress` dan memakai dialog konfirmasi Cupertino.
- Muat ulang tersedia lewat tarik-untuk-menyegarkan dan menu aksi pada top bar; menu yang sama memuat aksi keluar.
- Komponen dashboard yang business-agnostic berada di `lib/components/dashboard/`; widget khusus fitur (kartu sesi, badge judgement, grafik, aksi sesi) berada di `lib/pages/dashboard/`.

### 7.1 Master Data (Admin, Manager hanya-baca)

Tab **Master Data** muncul untuk Admin dan Manager melalui `MasterDataStore`:

- **plant**: kode, nama, dan status aktif.
- **Lini produksi**: kode, nama, plant induk, dan status aktif, dengan filter kode, multi-filter plant, dan status aktif. Kode unik di antara lini produksi yang belum dihapus pada plant yang sama; keunikan itu tetap divalidasi backend.
- **Tipe part**: nama.
- **Tim**: nama dan plant induk, dengan filter nama dan multi-filter plant.
- **Sampel**: kode, tipe part, dan answer key `good`/`defect`, dengan filter kode, tipe part (multi-select), answer key, dan akses ke riwayat answer key.

Perilaku yang dijaga:

- Daftar, pencarian, filter, pembuatan, perubahan, dan penghapusan memakai endpoint master data di atas; Laravel tetap menjadi otoritas validasi, keunikan, dan otorisasi. Klien hanya menampilkan hasil backend.
- Tombol filter kompak berada di samping kanan kolom **Cari data master** dengan tooltip **Filter · <seksi>**. Badge angka pada tombol menampilkan jumlah filter aktif walaupun sheet tertutup (pembaca layar mendapatkan label misalnya "2 filter aktif"); mengetuknya membuka bottom sheet Material berisi kontrol filter. Perubahan filter langsung diterapkan ke daftar di belakang sheet; tombol **Tutup** menutup sheet. Filter yang tersedia mengikuti kontrak revisi 26: `search`, `code`, `name`, dan `is_active` pada daftar yang relevan; `plant_id` pada lines dan teams, serta `part_type_id` dan `answer_key` pada samples. Tiap filter menerima satu atau beberapa nilai (`?code=A` atau `?code[]=A&code[]=B`). Teks filter di-debounce; nilai backend (`good`/`defect`, `1`/`0`) dikirim apa adanya, hanya label yang dilokalisasi.
- Opsi filter, termasuk relasi **Tim** dan **Sampel**, adalah chip teks tanpa checkbox: latar, border, dan warna teks aksen menandakan opsi yang aktif. Memilih beberapa plant atau tipe part menggabungkannya dengan OR, sedangkan filter berbeda digabungkan dengan AND oleh Laravel. Memilih ulang opsi yang aktif menghapus hanya opsi itu; **Semua** menghapus seluruh filter relasi tersebut. Chip dibungkus dengan `Wrap` berjarak `AppSpacing.sm` dari kiri, bukan diratakan ke kedua tepi. Tombol `×` di dalam kolom **Cari data master** hanya membersihkan teks pencarian, bukan filter.
- Permintaan dengan satu id relasi tetap memakai bentuk skalar (`?plant_id=1`); bila lebih dari satu, klien mengirim array sesuai kontrak (`?plant_id[]=1&plant_id[]=2`, demikian pula `part_type_id[]`). Filter disimpan per seksi, tetapi picker untuk form sesi sengaja memuat daftar tanpa filter agar sampel yang tersembunyi tetap tersedia.
- Form memakai bottom sheet Material; dialog konfirmasi hapus dan pemilih satu nilai memakai kontrol Cupertino. Nilai `good`/`defect` dikirim apa adanya, tanpa diterjemahkan.
- Nama dan kode plant (misalnya "Plant A", "Warehouse B") adalah data dari API dan tidak pernah diterjemahkan.
- Setelah perubahan answer key, riwayat diambil dari `GET /samples/{sample}/key-histories`; klien tidak menyusun riwayat sendiri.
- Manager memiliki akses baca ke master data: tab ditampilkan, tetapi tombol tambah, ubah, dan hapus disembunyikan (`MasterDataPage(readOnly: true)`). Pencarian, filter, riwayat answer key, dan detail tetap tersedia. Inspector menerima `403 forbidden` dari backend.
- Pagination mengikuti kontrak: klien mengirim `?page=N` dan membaca `meta` (`current_page`, `last_page`, `per_page`, `total`). Ukuran halaman ditetapkan server (50), klien tidak pernah mengirim `per_page`. Tombol **Muat lebih banyak** mengambil halaman berikutnya dan menambahkan barisnya tanpa mengganti data yang sudah tampil; pencarian, filter, atau tarik-untuk-menyegarkan kembali ke halaman pertama. Setelah simpan atau hapus, halaman yang sudah dicapai dimuat ulang agar daftar tetap konsisten.

### 7.2 Manajemen Pengguna (Admin)

Menu **Pengguna** dibuka khusus Admin melalui seksi **Administrasi** di sidebar (`/users`) dan dikelola melalui `UsersStore`:

- **Filter**: filter status (`pending`, `active`, `inactive`) dan peran (`admin`, `manager`, `inspector`) dikirim ke `GET /users?status=&role=`. Ukuran halaman ditetapkan server (20).
- **Pembuatan Akun**: admin membuat akun melalui form sheet `POST /users`. Response mengembalikan `temporary_password` persis satu kali, yang ditampilkan sekali saja melalui dialog konfirmasi dengan tombol salin dan tidak pernah disimpan atau dicatat di log.
- **Impor spreadsheet**: sheet **Impor pengguna** menyediakan pemilih format `xlsx`/`csv` (segmented control Cupertino) dan tombol **Unduh templat** yang memanggil `GET /users/import/template?format=`. Berkas kosong dari backend disimpan sementara di storage privat aplikasi lalu dibuka di aplikasi pengolah berkas; nama berkas diambil dari `Content-Disposition` dengan fallback generik. Setelah itu, tombol **Pilih berkas** memilih `.xlsx`/`.csv`, lalu `POST /users/import/preview` mengurai baris menjadi tinjauan tanpa mengubah akun. Sheet menampilkan jumlah create/update/skip, aksi dan masalah per baris, lalu meminta konfirmasi Cupertino sebelum `POST /users/import/{batch}/confirm`. Kata sandi sementara dari hasil konfirmasi ditampilkan sekali dengan tombol salin, lalu dibuang ketika sheet ditutup; tidak pernah dipersistensi atau dicatat. Aturan format, batas ukuran/baris, dan kode masalah sepenuhnya ditentukan backend.
- **Persetujuan Akun (`pending`)**: `POST /users/{user}/approve` mewajibkan tim sebelum mengaktifkan akun.
- **Atur Ulang Kata Sandi**: `POST /users/{user}/reset-password` menghasilkan kata sandi sementara baru, mengakhiri semua sesi target, dan menampilkan kata sandi baru persis satu kali. Aksi self-targeting disembunyikan di UI (backend menolak dengan `403 forbidden`).
- **Aktifkan Kembali / Nonaktifkan**: `POST /users/{user}/reactivate` (mewajibkan tim bila akun tidak memiliki tim) dan `POST /users/{user}/deactivate`.
- **Ubah Profil**: `PATCH /users/{user}` mengubah nama dan tim. Saat admin mengubah akunnya sendiri, pemilih tim disembunyikan karena backend melarang perubahan tim mandiri.
- **Hapus Akun**: `DELETE /users/{user}` dengan dialog konfirmasi Cupertino. Self-deletion disembunyikan.

### 7.3 Log Aktivitas (Admin)

Menu **Log aktivitas** (`/activity-logs`) dibuka dari seksi **Administrasi** di sidebar dan hanya tersedia untuk Admin. Halaman ini read-only dan memakai `ActivityLogsStore`:

- Data diambil dari `GET /activity-logs` lewat `ActivityLogApi`; backend yang mengurutkan terbaru lebih dulu dan menetapkan ukuran halaman 50. Klien hanya mengirim `?page=N`, tidak pernah `?per_page=`, lalu menambah baris lewat **Muat lebih banyak** berdasarkan `meta.last_page`/`links.next`.
- Filter bottom sheet Material mendukung `action` (beberapa nilai dikirim sebagai `action[]`), `actor_id`, `subject_type`, `subject_id`, `date_from`, dan `date_to`. Jumlah filter aktif tetap terlihat pada tombol filter. Nilai enum backend (`user.created`, `session.closed`, `user`, `session`) dikirim apa adanya; hanya label yang dilokalisasi.
- Entri menampilkan aksi, nama pelaku, jenis dan UUID subjek, serta waktu lokal. `actor: null` adalah kondisi sah untuk aksi server: aplikasi menampilkan `actor_name` misalnya "System" tanpa menafsirkannya sebagai data rusak. `context` hanya data backend dan tidak dipakai untuk menghitung atau menekan aksi apa pun.
- Klien tidak pernah memanggil perintah break-glass server-only dan tidak menampilkannya sebagai aksi. Laravel tetap satu-satunya sumber otorisasi; `403 forbidden` ditampilkan sebagai pesan lokal.
- Semua entri dianggap append-only. Klien tidak menyimpan salinan log dan tidak mengubah data yang sudah dikirim backend.

## 8. Lokalisasi

- Bahasa: `id_ID` (default), `en_US`, dan `ko_KR`.
- Preferensi bahasa disimpan dan dipulihkan saat startup. Bahasa Indonesia dipakai bila belum ada preferensi; locale perangkat tidak menimpa preferensi eksplisit.
- Preferensi tema (`system`/`light`/`dark`) disimpan terpisah melalui storage aman dan diterapkan ke `MaterialApp.themeMode`. Toggle top bar dasbor membalik terang/gelap; Pengaturan menyediakan tiga mode termasuk ikut sistem.
- Semua teks antarmuka berasal dari ARB, termasuk label 13 nilai `action` log aktivitas. Nama field API, nilai enum, status, verdict, UUID, dan `code` error tidak pernah diterjemahkan.
- Copy antarmuka ditulis dalam bahasa pengguna dan tidak menyebut detail implementasi seperti backend, Laravel, server, atau API. Tes lokalisasi menjaga aturan ini.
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

### Ikon Launcher Android

Ikon launcher dibuat dari `assets/images/launcher/TKG_LAUNCHER.png` dengan `flutter_launcher_icons`. Letakkan file PNG tersebut di path itu sebelum menjalankan generator.

- Gunakan PNG persegi (disarankan 1024×1024) dengan logo di tengah dan ruang aman sekitar 16% di setiap sisi.
- Konfigurasi di `pubspec.yaml` menghasilkan icon adaptive Android (latar `#FAFAFA`, mengikuti warna latar PNG, foreground dari PNG yang sama, inset 16%) dan `ic_launcher.png` lama sebagai fallback. `AndroidManifest.xml` sudah menunjuk `@mipmap/ic_launcher`, jadi tidak perlu diubah.
- Jalankan setelah file tersedia:

```bash
flutter pub get
dart run flutter_launcher_icons
```

- Hasil generate berada di `android/app/src/main/res/` dan tidak diedit manual.
- Splash screen memakai `assets/images/icon/TKG_SPLASH.png` dan dibuat terpisah oleh `flutter_native_splash`.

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

- **API Contract**: [docs/api-contract.md](docs/api-contract.md) (revisi 28)
- **Pedoman Pengembang**: [AGENTS.md](AGENTS.md)

## 11. Glosarium: plant dan lini produksi

`Plant` adalah bangunan produksi atau gudang milik pabrik (BCP, UCP, Plant A-G, Warehouse A-G), bukan tanaman.

- Identifier kode (`Plant`, `plants`, `plant_id`) dan field API tidak pernah berubah.
- Label UI: Indonesia dan Inggris "plant", Korea "공장" (menunggu konfirmasi penutur asli; tidak pernah 식물).
- Nama dan kode plant berasal dari API dan tidak diterjemahkan.
- Ikon memakai bangunan (`Icons.factory_outlined` untuk konsep plant), bukan ikon tanaman atau daun.

`Line` adalah lini produksi di dalam satu plant, bukan garis geometris. Setiap lini produksi memiliki tepat satu plant induk.

- Identifier kode (`Line`, `lines`, `line_id`, `plant_id`) dan field API tidak pernah berubah.
- Label UI: Indonesia "Lini produksi", Inggris "Lines", Korea "라인".
- Nama dan kode lini produksi berasal dari API dan tidak diterjemahkan.
- Ikon memakai `Icons.timeline_rounded`, bukan ikon tanaman atau daun.
