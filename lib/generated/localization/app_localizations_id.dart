// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Gauge R&R';

  @override
  String get brandSubtitle => 'Sistem inspeksi attribute Gauge R&R';

  @override
  String get actionRetry => 'Coba lagi';

  @override
  String get actionOk => 'Mengerti';

  @override
  String get loginTitle => 'Masuk';

  @override
  String get loginSubtitle => 'Gunakan kode karyawan dan kata sandi Anda.';

  @override
  String get employeeCodeLabel => 'Kode karyawan';

  @override
  String get employeeCodePlaceholder => 'Contoh: EMP-0001';

  @override
  String get employeeCodeRequired => 'Kode karyawan wajib diisi.';

  @override
  String get passwordLabel => 'Kata sandi';

  @override
  String get passwordPlaceholder => 'Masukkan kata sandi';

  @override
  String get passwordRequired => 'Kata sandi wajib diisi.';

  @override
  String get signInAction => 'Masuk';

  @override
  String get noAccountPrompt => 'Belum punya akun?';

  @override
  String get registerAction => 'Daftar';

  @override
  String get viewComponentsAction => 'Lihat komponen UI';

  @override
  String get settingsAction => 'Pengaturan';

  @override
  String get registerPageTitle => 'Daftar akun';

  @override
  String get registerHeadline => 'Buat akun inspector';

  @override
  String get registerSubtitle =>
      'Pendaftaran selalu membuat akun inspector berstatus menunggu persetujuan.';

  @override
  String get fullNameLabel => 'Nama lengkap';

  @override
  String get fullNamePlaceholder => 'Nama sesuai data perusahaan';

  @override
  String get fullNameRequired => 'Nama lengkap wajib diisi.';

  @override
  String get confirmPasswordLabel => 'Konfirmasi kata sandi';

  @override
  String get confirmPasswordPlaceholder => 'Ulangi kata sandi';

  @override
  String get passwordMismatch => 'Konfirmasi kata sandi belum sama.';

  @override
  String get changePasswordTitle => 'Ubah kata sandi';

  @override
  String get changePasswordSubtitle =>
      'Masukkan kata sandi saat ini, lalu tetapkan kata sandi baru.';

  @override
  String get changePasswordForcedTitle => 'Kata sandi harus diubah';

  @override
  String get changePasswordForcedMessage =>
      'Akun ini masih memakai kata sandi sementara. Tetapkan kata sandi baru untuk melanjutkan.';

  @override
  String get currentPasswordLabel => 'Kata sandi saat ini';

  @override
  String get currentPasswordPlaceholder => 'Masukkan kata sandi saat ini';

  @override
  String get currentPasswordRequired => 'Kata sandi saat ini wajib diisi.';

  @override
  String get newPasswordLabel => 'Kata sandi baru';

  @override
  String get newPasswordPlaceholder => 'Masukkan kata sandi baru';

  @override
  String get passwordMinLength => 'Kata sandi minimal 8 karakter.';

  @override
  String get passwordSameAsCurrent =>
      'Kata sandi baru harus berbeda dari kata sandi saat ini.';

  @override
  String get changePasswordAction => 'Ubah kata sandi';

  @override
  String get passwordChangedTitle => 'Kata sandi diubah';

  @override
  String get passwordChangedMessage => 'Kata sandi Anda sudah diubah.';

  @override
  String get submitRegistrationAction => 'Kirim pendaftaran';

  @override
  String get registrationSuccessTitle => 'Permintaan diterima';

  @override
  String get registrationSuccessMessage =>
      'Terima kasih. Bila data yang dikirim memenuhi syarat, administrator akan meninjaunya. Hubungi administrator untuk informasi lebih lanjut.';

  @override
  String get dashboardWelcome => 'Selamat datang';

  @override
  String get dashboardLogout => 'Keluar';

  @override
  String get dashboardSummaryTitle => 'Ringkasan inspeksi';

  @override
  String get dashboardSummaryBody =>
      'Metrik evaluasi, sesi inspeksi, dan laporan akan ditampilkan di sini setelah kontrak API-nya tersedia. Semua perhitungan tetap dilakukan oleh backend Laravel.';

  @override
  String get unknownUser => 'Pengguna';

  @override
  String get unknownValue => '-';

  @override
  String get roleUnknown => 'Peran belum dikenali';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleInspector => 'Inspector';

  @override
  String get statusPending => 'Menunggu';

  @override
  String get statusActive => 'Aktif';

  @override
  String get statusInactive => 'Tidak aktif';

  @override
  String get verdictGood => 'Baik';

  @override
  String get verdictDefect => 'Cacat';

  @override
  String get settingsPageTitle => 'Pengaturan';

  @override
  String get settingsLanguageSection => 'Bahasa';

  @override
  String get settingsLanguageDescription => 'Pilih bahasa antarmuka aplikasi.';

  @override
  String get settingsSecuritySection => 'Keamanan';

  @override
  String get settingsChangePasswordDescription =>
      'Konfirmasi kata sandi saat ini, lalu tetapkan kata sandi baru.';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English (US)';

  @override
  String get languageKorean => '한국어';

  @override
  String get componentsPageTitle => 'Komponen UI';

  @override
  String get componentsButtonsTitle => 'Tombol';

  @override
  String get componentsButtonsDescription =>
      'Penggunaan dasar, varian, status loading, dan status nonaktif.';

  @override
  String get componentsPrimaryAction => 'Aksi utama';

  @override
  String get componentsTonalVariant => 'Varian tonal';

  @override
  String get componentsOutlineVariant => 'Varian outline';

  @override
  String get componentsTextVariant => 'Varian teks';

  @override
  String get componentsLoadingIdle => 'Coba status loading';

  @override
  String get componentsLoadingBusy => 'Memproses…';

  @override
  String get componentsDisabledAction => 'Nonaktif tanpa aksi';

  @override
  String get componentsInputsTitle => 'Input teks';

  @override
  String get componentsInputsDescription =>
      'Label, helper, error, kata sandi, dan status nonaktif.';

  @override
  String get componentsHelperText =>
      'Hanya untuk contoh, tidak dikirim ke API.';

  @override
  String get componentsErrorFieldLabel => 'Input dengan error';

  @override
  String get componentsErrorFieldPlaceholder => 'Coba ketik sesuatu';

  @override
  String get componentsErrorFieldMessage =>
      'Contoh pesan validasi dari backend.';

  @override
  String get componentsPasswordFieldLabel => 'Kata sandi';

  @override
  String get componentsDisabledFieldLabel => 'Input nonaktif';

  @override
  String get componentsDisabledFieldValue => 'Tidak aktif';

  @override
  String get componentsInteractionTitle => 'Interaksi desktop dan mobile';

  @override
  String get componentsInteractionDescription =>
      'Area lipat untuk memastikan tap, klik, dan keyboard bekerja.';

  @override
  String get componentsShowDetails => 'Tampilkan detail';

  @override
  String get componentsHideDetails => 'Sembunyikan detail';

  @override
  String get componentsInteractionBody =>
      'Konten ini muncul dari state nyata, bukan animasi statis. Gunakan Tab untuk berpindah fokus dan Enter untuk mengaktifkan tombol.';

  @override
  String get errorNetwork =>
      'Tidak dapat terhubung ke server. Periksa koneksi Anda.';

  @override
  String get errorTimeout =>
      'Koneksi ke server melebihi batas waktu. Silakan coba lagi.';

  @override
  String get errorUnauthorized =>
      'Sesi Anda telah berakhir. Silakan masuk kembali.';

  @override
  String get errorForbidden => 'Anda tidak memiliki akses untuk tindakan ini.';

  @override
  String get errorValidation =>
      'Data yang dikirim belum valid. Periksa kembali isian Anda.';

  @override
  String get errorNotFound => 'Data yang diminta tidak ditemukan.';

  @override
  String get errorConflict => 'Permintaan bertentangan dengan data saat ini.';

  @override
  String get errorServer =>
      'Server sedang bermasalah. Silakan coba lagi nanti.';

  @override
  String get errorInvalidResponse =>
      'Respons server tidak dikenali. Hubungi administrator bila masalah berlanjut.';

  @override
  String get errorCancelled => 'Permintaan dibatalkan.';

  @override
  String get errorUnknown =>
      'Terjadi kesalahan yang tidak terduga. Silakan coba lagi.';

  @override
  String get errorSessionRestoreFailed =>
      'Sesi tersimpan tidak dapat dibaca. Silakan masuk kembali.';

  @override
  String get errorSessionStorageFailed =>
      'Sesi tidak dapat disimpan di perangkat. Silakan coba lagi.';

  @override
  String get errorSessionClearFailed =>
      'Sesi lokal tidak dapat dihapus sepenuhnya. Tutup aplikasi lalu masuk kembali.';

  @override
  String get errorUnauthenticated =>
      'Sesi Anda telah berakhir. Silakan masuk kembali.';

  @override
  String get errorInvalidCredentials =>
      'Kode karyawan atau kata sandi tidak sesuai.';

  @override
  String get errorAccountPending =>
      'Akun Anda masih menunggu persetujuan administrator.';

  @override
  String get errorAccountInactive =>
      'Akun Anda tidak aktif. Hubungi administrator.';

  @override
  String get errorPasswordChangeRequired =>
      'Anda harus mengganti kata sandi sebelum melanjutkan.';

  @override
  String get errorMethodNotAllowed => 'Permintaan ini tidak didukung.';

  @override
  String get errorTooManyRequests =>
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';

  @override
  String get errorHttpError =>
      'Terjadi kesalahan yang tidak terduga. Silakan coba lagi.';

  @override
  String get companyName => 'PT TKG TAEKWANG INDONESIA';

  @override
  String get digitalGrrSystem => 'Digital Gauge R&R System';

  @override
  String get qualityControlPlatform => 'QUALITY CONTROL PLATFORM';

  @override
  String get heroTitle => 'Measurement you can trust.';

  @override
  String get heroSubtitle =>
      'Evaluasi sistem ukur yang konsisten, akurat, dan siap diaudit.';

  @override
  String get welcomeTitle => 'Selamat datang';

  @override
  String get welcomeSubtitle => 'Masuk menggunakan akun perusahaan Anda.';

  @override
  String get rememberMe => 'Ingat saya';

  @override
  String get forgotPassword => 'Lupa kata sandi?';

  @override
  String get forgotPasswordMessage =>
      'Silakan hubungi administrator sistem perusahaan untuk mereset kata sandi akun Anda.';

  @override
  String get securityBadge => 'Akses internal terenkripsi & terproteksi';

  @override
  String get alreadyHaveAccount => 'Sudah punya akun?';

  @override
  String get registerHeroSubtitle =>
      'Bergabung dengan sistem inspeksi kualitas perusahaan.';

  @override
  String get evaluationPageTitle => 'Evaluasi sesi';

  @override
  String get evaluationAgreementTitle => 'Kesesuaian sesi';

  @override
  String get evaluationBetweenAgreement => 'Kesesuaian antar peserta';

  @override
  String get evaluationAllVsStandard => 'Kesesuaian dengan standar';

  @override
  String get evaluationComparedSamples => 'Sampel dibandingkan';

  @override
  String get evaluationExcludedSamples => 'Sampel dikecualikan';

  @override
  String get evaluationParticipantsCompared => 'Peserta dibandingkan';

  @override
  String get evaluationNotAvailable => 'Tidak tersedia';

  @override
  String get evaluationAgreementUnavailableHint =>
      'Kesesuaian membutuhkan minimal dua peserta yang menyelesaikan sesi dan minimal satu sampel yang dapat dibandingkan.';

  @override
  String get evaluationSessionToken => 'Token sesi';

  @override
  String get evaluationSessionDate => 'Tanggal sesi';

  @override
  String get evaluationSessionStatus => 'Status sesi';

  @override
  String get evaluationSamplesCount => 'Jumlah sampel';

  @override
  String get evaluationParticipantsCount => 'Jumlah peserta';

  @override
  String get evaluationParticipantsTitle => 'Metrik evaluasi peserta';

  @override
  String get evaluationParticipantName => 'Peserta';

  @override
  String get evaluationEffectiveness => 'Efektivitas';

  @override
  String get evaluationMissRate => 'Tingkat lolos';

  @override
  String get evaluationFalseAlarmRate => 'Tingkat alarm palsu';

  @override
  String get evaluationStatusHint => 'Status';

  @override
  String get statusIncomplete => 'Belum selesai';

  @override
  String get sessionStatusDraft => 'Draf';

  @override
  String get sessionStatusInProgress => 'Berlangsung';

  @override
  String get sessionStatusCompleted => 'Selesai';

  @override
  String get sessionStatusUnknown => 'Status belum dikenali';

  @override
  String get dashboardActiveSessions => 'Sesi aktif';

  @override
  String get dashboardInspectionProgress => 'Progress inspeksi';

  @override
  String get dashboardLastEffectiveness => 'Efektivitas terakhir';

  @override
  String get dashboardQuickStart => 'Mulai sesi cepat';

  @override
  String get dashboardSystemEffectiveness =>
      'Efektivitas sistem (Semua vs Standar)';

  @override
  String get dashboardJudgementDistribution => 'Distribusi penilaian';

  @override
  String get dashboardAgreementTrend => 'Tren kesesuaian';

  @override
  String get dashboardAuditAttention => 'Perlu perhatian';

  @override
  String get dashboardSystemHealth => 'Kesehatan sistem';

  @override
  String get dashboardPendingUsers => 'User menunggu';

  @override
  String get dashboardForceClose => 'Tutup paksa';

  @override
  String get judgementAcceptable => 'Dapat diterima';

  @override
  String get judgementMarginal => 'Marginal';

  @override
  String get judgementUnacceptable => 'Tidak dapat diterima';

  @override
  String get actionCancel => 'Batal';

  @override
  String get forceCloseConfirmMessage =>
      'Apakah Anda yakin ingin menutup sesi ini secara paksa? Peserta yang belum selesai akan menyimpan jawaban mereka tetapi tidak akan dievaluasi.';

  @override
  String get dashboardCompletedSessions => 'Sesi selesai';

  @override
  String get dashboardTotalSessions => 'Total sesi';

  @override
  String dashboardSamplesCount(int count) {
    return '$count sampel';
  }

  @override
  String dashboardParticipantsCount(int count) {
    return '$count peserta';
  }

  @override
  String get dashboardNoActiveSessionsTitle => 'Tidak ada sesi aktif';

  @override
  String get dashboardNoActiveSessionsMessage =>
      'Saat ini tidak ada sesi inspeksi yang sedang berlangsung.';

  @override
  String get dashboardNoCompletedSessionsTitle => 'Belum ada sesi selesai';

  @override
  String get dashboardNoCompletedSessionsMessage =>
      'Sesi yang telah selesai akan ditampilkan di sini.';

  @override
  String get dashboardNoSessionsTitle => 'Belum ada sesi';

  @override
  String get dashboardNoSessionsMessage =>
      'Sesi inspeksi yang ditugaskan kepada Anda akan tampil di sini.';

  @override
  String get dashboardRefresh => 'Muat ulang';

  @override
  String get dashboardLoadFailed => 'Gagal memuat sesi';

  @override
  String get dashboardLoadingSessions => 'Memuat sesi…';

  @override
  String get dashboardLoadingSessionsHint =>
      'Mengambil sesi inspeksi terbaru dari server.';

  @override
  String get dashboardLoadingEvaluation => 'Memuat evaluasi…';

  @override
  String get dashboardLoadingEvaluationHint =>
      'Backend sedang menghitung kesesuaian sesi terbaru.';

  @override
  String get dashboardLatestEvaluation => 'Evaluasi terbaru';

  @override
  String get dashboardLatestEvaluationHint =>
      'Nilai diambil dari backend untuk sesi selesai terbaru.';

  @override
  String get dashboardOpenEvaluation => 'Buka evaluasi';

  @override
  String get dashboardForceCloseSuccess => 'Sesi ditutup.';

  @override
  String get featureComingSoon => 'Fitur ini belum tersedia.';

  @override
  String get navDashboard => 'Dasbor';

  @override
  String get navSessions => 'Sesi';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get dashboardEyebrow => 'RINGKASAN OPERASIONAL';

  @override
  String dashboardGreeting(String name) {
    return 'Halo, $name';
  }

  @override
  String get dashboardHeroSubtitle =>
      'Pantau sesi inspeksi dan kesesuaian sistem pengukuran dari satu tempat.';

  @override
  String get dashboardMoreActions => 'Tindakan lainnya';

  @override
  String get sessionsTabEyebrow => 'SESI INSPEKSI';

  @override
  String get sessionsTabTitle => 'Sesi inspeksi';

  @override
  String get sessionsTabSubtitle =>
      'Telusuri sesi sesuai peran dan status Anda.';

  @override
  String get sessionsFilterAll => 'Semua';

  @override
  String get sessionsEmptyFilterTitle => 'Tidak ada sesi dengan status ini';

  @override
  String get sessionsEmptyFilterMessage =>
      'Pilih status lain atau tampilkan semua sesi.';

  @override
  String get settingsHeroEyebrow => 'PREFERENSI';

  @override
  String get settingsHeroSubtitle => 'Atur bahasa antarmuka aplikasi.';

  @override
  String get chartAgreementStandardAxis => 'Standar';

  @override
  String get chartAgreementBetweenAxis => 'Antar peserta';

  @override
  String get dashboardSessionComposition => 'Komposisi sesi';

  @override
  String get dashboardSessionCompositionHint =>
      'Dihitung dari daftar sesi yang dikembalikan backend.';

  @override
  String get dashboardSessionTotal => 'TOTAL';

  @override
  String get navMasterData => 'Master Data';

  @override
  String get dashboardOpenMenu => 'Buka menu';

  @override
  String get sidebarMasterData => 'Master data';

  @override
  String get sidebarGeneral => 'Umum';

  @override
  String get masterDataEyebrow => 'MASTER DATA';

  @override
  String get masterDataTitle => 'Master data';

  @override
  String get masterDataSubtitle =>
      'Kelola plant, tipe part, tim, dan sampel inspeksi.';

  @override
  String get masterDataPlants => 'Plant';

  @override
  String get masterDataPartTypes => 'Tipe Part';

  @override
  String get masterDataTeams => 'Tim';

  @override
  String get masterDataSamples => 'Sampel';

  @override
  String get masterDataAddPlant => 'Tambah plant';

  @override
  String get masterDataAddPartType => 'Tambah tipe part';

  @override
  String get masterDataAddTeam => 'Tambah tim';

  @override
  String get masterDataAddSample => 'Tambah sampel';

  @override
  String get masterDataEditPlant => 'Ubah plant';

  @override
  String get masterDataEditPartType => 'Ubah tipe part';

  @override
  String get masterDataEditTeam => 'Ubah tim';

  @override
  String get masterDataEditSample => 'Ubah sampel';

  @override
  String get masterDataMoreActions => 'Tindakan lainnya';

  @override
  String get masterDataEditAction => 'Ubah';

  @override
  String get masterDataHistoryAction => 'Riwayat kunci jawaban';

  @override
  String get masterDataDeleteAction => 'Hapus';

  @override
  String get masterDataSaveAction => 'Simpan';

  @override
  String get masterDataSelectAction => 'Pilih';

  @override
  String get masterDataCloseAction => 'Tutup';

  @override
  String get masterDataClearSearch => 'Bersihkan pencarian';

  @override
  String get masterDataCodeLabel => 'Kode';

  @override
  String get masterDataCodePlaceholder => 'Contoh: PLT-01';

  @override
  String get masterDataNameLabel => 'Nama';

  @override
  String get masterDataNamePlaceholder => 'Nama data master';

  @override
  String get masterDataActiveLabel => 'Aktif';

  @override
  String get masterDataActiveHint =>
      'Data nonaktif tetap tersimpan tetapi tidak dipakai untuk data baru.';

  @override
  String get masterDataPlantLabel => 'Plant';

  @override
  String get masterDataPartTypeLabel => 'Tipe part';

  @override
  String get masterDataAnswerKeyLabel => 'Kunci jawaban';

  @override
  String get masterDataPlantFilterLabel => 'Filter plant';

  @override
  String get masterDataPartTypeFilterLabel => 'Filter tipe part';

  @override
  String get masterDataAllPlants => 'Semua plant';

  @override
  String get masterDataAllPartTypes => 'Semua tipe part';

  @override
  String get masterDataSelectPlant => 'Pilih plant';

  @override
  String get masterDataSelectPartType => 'Pilih tipe part';

  @override
  String get masterDataCodeRequired => 'Kode wajib diisi.';

  @override
  String masterDataCodeTooLong(int max) {
    return 'Kode maksimal $max karakter.';
  }

  @override
  String get masterDataNameRequired => 'Nama wajib diisi.';

  @override
  String masterDataNameTooLong(int max) {
    return 'Nama maksimal $max karakter.';
  }

  @override
  String get masterDataPlantRequired => 'Pilih plant.';

  @override
  String get masterDataPartTypeRequired => 'Pilih tipe part.';

  @override
  String get masterDataAnswerKeyRequired => 'Pilih kunci jawaban.';

  @override
  String get masterDataNoPlantsAvailable =>
      'Belum ada plant. Tambahkan plant terlebih dahulu.';

  @override
  String get masterDataNoPartTypesAvailable =>
      'Belum ada tipe part. Tambahkan tipe part terlebih dahulu.';

  @override
  String get masterDataLoading => 'Memuat master data…';

  @override
  String get masterDataLoadingHint => 'Mengambil data terbaru dari server.';

  @override
  String get masterDataLoadFailed => 'Gagal memuat master data';

  @override
  String get masterDataEmptyTitle => 'Belum ada data';

  @override
  String get masterDataEmptyPlants =>
      'Tambahkan plant untuk mulai mengelola data master.';

  @override
  String get masterDataEmptyPartTypes =>
      'Tambahkan tipe part untuk mengelompokkan sampel.';

  @override
  String get masterDataEmptyTeams =>
      'Tambahkan tim dan hubungkan dengan plant.';

  @override
  String get masterDataEmptySamples =>
      'Tambahkan sampel beserta kunci jawabannya.';

  @override
  String get masterDataSearchHint => 'Cari data master';

  @override
  String masterDataRecordCount(int count) {
    return '$count data';
  }

  @override
  String get masterDataLoadMore => 'Muat lebih banyak';

  @override
  String masterDataSamplesCount(int count) {
    return '$count sampel';
  }

  @override
  String masterDataTeamPlant(String plant) {
    return 'Plant: $plant';
  }

  @override
  String masterDataSamplePartType(String partType) {
    return 'Tipe part: $partType';
  }

  @override
  String get masterDataSaved => 'Data master disimpan.';

  @override
  String get masterDataDeleted => 'Data master dihapus.';

  @override
  String get masterDataDeleteTitle => 'Hapus data master?';

  @override
  String masterDataDeleteMessage(String name) {
    return '\"$name\" akan dihapus. Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get masterDataKeyHistoryTitle => 'Riwayat kunci jawaban';

  @override
  String get masterDataLoadingHistory => 'Memuat riwayat…';

  @override
  String get masterDataLoadingHistoryHint =>
      'Mengambil riwayat perubahan kunci jawaban dari server.';

  @override
  String get masterDataKeyHistoryEmptyTitle => 'Belum ada riwayat';

  @override
  String get masterDataKeyHistoryEmpty =>
      'Perubahan kunci jawaban sampel ini akan tampil di sini.';

  @override
  String masterDataKeyHistoryChangedBy(String name) {
    return 'Diubah oleh $name';
  }

  @override
  String get actionCopy => 'Salin';

  @override
  String get actionClose => 'Tutup';

  @override
  String get actionSave => 'Simpan';

  @override
  String get actionSelect => 'Pilih';

  @override
  String get sidebarAdministration => 'Administrasi';

  @override
  String get sidebarUsers => 'Pengguna';

  @override
  String get usersTitle => 'Pengguna';

  @override
  String get usersSubtitle => 'Kelola akun, peran, status, dan tim pengguna.';

  @override
  String get usersAddAction => 'Tambah pengguna';

  @override
  String get usersCreateTitle => 'Tambah pengguna';

  @override
  String get usersEditTitle => 'Ubah pengguna';

  @override
  String get usersEmployeeCodeLabel => 'Kode karyawan';

  @override
  String get usersEmployeeCodePlaceholder => 'Contoh: EMP-0001';

  @override
  String get usersEmployeeCodeRequired => 'Kode karyawan wajib diisi.';

  @override
  String usersEmployeeCodeTooLong(int max) {
    return 'Kode karyawan maksimal $max karakter.';
  }

  @override
  String get usersNameLabel => 'Nama';

  @override
  String get usersNamePlaceholder => 'Nama pengguna';

  @override
  String get usersNameRequired => 'Nama wajib diisi.';

  @override
  String usersNameTooLong(int max) {
    return 'Nama maksimal $max karakter.';
  }

  @override
  String get usersRoleLabel => 'Peran';

  @override
  String get usersRoleRequired => 'Peran wajib dipilih.';

  @override
  String get usersTeamLabel => 'Tim';

  @override
  String get usersTeamRequired => 'Tim wajib dipilih.';

  @override
  String get usersNoTeam => 'Tanpa tim';

  @override
  String get usersNoTeamsAvailable =>
      'Belum ada tim. Tambahkan tim di master data terlebih dahulu.';

  @override
  String get usersSelectTeamTitle => 'Pilih tim';

  @override
  String get usersAllStatuses => 'Semua status';

  @override
  String get usersAllRoles => 'Semua peran';

  @override
  String get usersFilterStatus => 'Status';

  @override
  String get usersFilterRole => 'Peran';

  @override
  String get usersLoading => 'Memuat pengguna...';

  @override
  String get usersLoadingHint => 'Mengambil data pengguna dari server.';

  @override
  String get usersLoadFailed => 'Gagal memuat pengguna.';

  @override
  String get usersEmptyTitle => 'Belum ada pengguna.';

  @override
  String get usersEmptyMessage =>
      'Tambahkan pengguna untuk mulai mengelola akun.';

  @override
  String usersRecordCount(int count) {
    return '$count pengguna';
  }

  @override
  String get usersLoadMore => 'Muat lebih banyak';

  @override
  String get usersMoreActions => 'Tindakan lainnya';

  @override
  String get usersEditAction => 'Ubah';

  @override
  String get usersApproveAction => 'Setujui';

  @override
  String get usersApproveTitle => 'Setujui pengguna';

  @override
  String usersApproveMessage(String name) {
    return 'Pilih tim untuk \"$name\" sebelum menyetujui akunnya.';
  }

  @override
  String get usersResetPasswordAction => 'Atur ulang kata sandi';

  @override
  String get usersResetPasswordTitle => 'Atur ulang kata sandi?';

  @override
  String usersResetPasswordMessage(String name) {
    return 'Kata sandi sementara baru akan dibuat untuk \"$name\". Sesi akun ini akan diakhiri.';
  }

  @override
  String get usersTemporaryPasswordTitle => 'Kata sandi sementara';

  @override
  String usersTemporaryPasswordMessage(String name) {
    return '\"$name\", berikan kata sandi sementara ini sekarang juga. Kata sandi hanya ditampilkan sekali.';
  }

  @override
  String get usersPasswordCopied => 'Kata sandi disalin.';

  @override
  String get usersApproved => 'Pengguna disetujui.';

  @override
  String get usersUpdated => 'Pengguna disimpan.';

  @override
  String get usersReactivated => 'Pengguna diaktifkan kembali.';

  @override
  String get usersDeactivated => 'Pengguna dinonaktifkan.';

  @override
  String get usersDeleted => 'Pengguna dihapus.';

  @override
  String get usersDeactivateTitle => 'Nonaktifkan pengguna?';

  @override
  String usersDeactivateMessage(String name) {
    return '\"$name\" tidak akan bisa masuk sampai akunnya diaktifkan kembali.';
  }

  @override
  String get usersDeleteTitle => 'Hapus pengguna?';

  @override
  String usersDeleteMessage(String name) {
    return '\"$name\" akan dihapus. Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get usersMustChangePassword => 'Harus mengganti kata sandi';

  @override
  String get usersSelfBadge => 'Anda';

  @override
  String usersTeamValue(String team) {
    return 'Tim: $team';
  }

  @override
  String get usersCreated => 'Pengguna dibuat.';

  @override
  String get usersReactivateTitle => 'Aktifkan kembali pengguna';

  @override
  String usersReactivateMessage(String name) {
    return 'Pilih tim untuk \"$name\" karena akun ini belum memiliki tim.';
  }

  @override
  String get usersDeactivateAction => 'Nonaktifkan';

  @override
  String get usersDeleteAction => 'Hapus';

  @override
  String get usersReactivateAction => 'Aktifkan kembali';

  @override
  String get sessionsCreateTitle => 'Buat Sesi Inspeksi';

  @override
  String get sessionsDateLabel => 'Tanggal Sesi';

  @override
  String get sessionsDateRequired => 'Tanggal sesi wajib diisi.';

  @override
  String get sessionsTeamLabel => 'Tim';

  @override
  String get sessionsSelectTeam => 'Pilih tim';

  @override
  String get sessionsTeamRequired => 'Tim wajib dipilih.';

  @override
  String get sessionsPartTypeLabel => 'Tipe Part';

  @override
  String get sessionsSelectPartType => 'Pilih tipe part';

  @override
  String get sessionsPartTypeRequired => 'Tipe part wajib dipilih.';

  @override
  String get sessionsSampleRequired => 'Minimal satu sampel wajib dipilih.';

  @override
  String get sessionsNoActiveInspectors =>
      'Tidak ada inspektur aktif di tim ini.';

  @override
  String sessionsResponseTimeLabel(int seconds) {
    return 'Response Time Limit (${seconds}s)';
  }

  @override
  String sessionsSampleCount(int count) {
    return '$count samples available';
  }

  @override
  String sessionsParticipantsLabel(int count) {
    return '$count active inspectors in team';
  }

  @override
  String get sessionsNoSamples =>
      'No samples found for this part type. Add samples in Master Data first.';

  @override
  String get sessionsCreating => 'Membuat sesi...';

  @override
  String get sessionsNoReferenceData =>
      'Data referensi (tim, part type, inspektur) belum lengkap. Isi master data terlebih dahulu.';

  @override
  String get sessionsCreateAction => 'Buat sesi baru';

  @override
  String get sessionsCreateDescription =>
      'Siap membuat sesi inspeksi. Isi master data terlebih dahulu (tim, part type, sampel, dan inspektur).';
}
