import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'Attribute Agreement Analysis'**
  String get appTitle;

  /// No description provided for @brandSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sistem inspeksi Attribute Agreement Analysis'**
  String get brandSubtitle;

  /// No description provided for @actionRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get actionRetry;

  /// No description provided for @actionOk.
  ///
  /// In id, this message translates to:
  /// **'Mengerti'**
  String get actionOk;

  /// No description provided for @loginTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Gunakan kode karyawan dan kata sandi Anda.'**
  String get loginSubtitle;

  /// No description provided for @employeeCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'TT ID'**
  String get employeeCodeLabel;

  /// No description provided for @employeeCodePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Contoh: TT12345678'**
  String get employeeCodePlaceholder;

  /// No description provided for @employeeCodeRequired.
  ///
  /// In id, this message translates to:
  /// **'TT ID wajib diisi.'**
  String get employeeCodeRequired;

  /// No description provided for @passwordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi'**
  String get passwordLabel;

  /// No description provided for @passwordPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kata sandi'**
  String get passwordPlaceholder;

  /// No description provided for @passwordRequired.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi wajib diisi.'**
  String get passwordRequired;

  /// No description provided for @signInAction.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get signInAction;

  /// No description provided for @noAccountPrompt.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun?'**
  String get noAccountPrompt;

  /// No description provided for @registerAction.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get registerAction;

  /// No description provided for @viewComponentsAction.
  ///
  /// In id, this message translates to:
  /// **'Lihat komponen UI'**
  String get viewComponentsAction;

  /// No description provided for @settingsAction.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsAction;

  /// No description provided for @registerPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar akun'**
  String get registerPageTitle;

  /// No description provided for @registerHeadline.
  ///
  /// In id, this message translates to:
  /// **'Buat akun inspector'**
  String get registerHeadline;

  /// No description provided for @registerSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pendaftaran selalu membuat akun inspector berstatus menunggu persetujuan.'**
  String get registerSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap'**
  String get fullNameLabel;

  /// No description provided for @fullNamePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Nama sesuai data perusahaan'**
  String get fullNamePlaceholder;

  /// No description provided for @fullNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap wajib diisi.'**
  String get fullNameRequired;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Ulangi kata sandi'**
  String get confirmPasswordPlaceholder;

  /// No description provided for @passwordMismatch.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi belum sama.'**
  String get passwordMismatch;

  /// No description provided for @changePasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah kata sandi'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kata sandi saat ini, lalu tetapkan kata sandi baru.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordForcedTitle.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi harus diubah'**
  String get changePasswordForcedTitle;

  /// No description provided for @changePasswordForcedMessage.
  ///
  /// In id, this message translates to:
  /// **'Akun ini masih memakai kata sandi sementara. Tetapkan kata sandi baru untuk melanjutkan.'**
  String get changePasswordForcedMessage;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi saat ini'**
  String get currentPasswordLabel;

  /// No description provided for @currentPasswordPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kata sandi saat ini'**
  String get currentPasswordPlaceholder;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi saat ini wajib diisi.'**
  String get currentPasswordRequired;

  /// No description provided for @newPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi baru'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kata sandi baru'**
  String get newPasswordPlaceholder;

  /// No description provided for @passwordMinLength.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 8 karakter.'**
  String get passwordMinLength;

  /// No description provided for @passwordSameAsCurrent.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi baru harus berbeda dari kata sandi saat ini.'**
  String get passwordSameAsCurrent;

  /// No description provided for @changePasswordAction.
  ///
  /// In id, this message translates to:
  /// **'Ubah kata sandi'**
  String get changePasswordAction;

  /// No description provided for @passwordChangedTitle.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi diubah'**
  String get passwordChangedTitle;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi Anda sudah diubah.'**
  String get passwordChangedMessage;

  /// No description provided for @submitRegistrationAction.
  ///
  /// In id, this message translates to:
  /// **'Kirim pendaftaran'**
  String get submitRegistrationAction;

  /// No description provided for @registrationSuccessTitle.
  ///
  /// In id, this message translates to:
  /// **'Permintaan diterima'**
  String get registrationSuccessTitle;

  /// No description provided for @registrationSuccessMessage.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih. Bila data yang dikirim memenuhi syarat, administrator akan meninjaunya. Hubungi administrator untuk informasi lebih lanjut.'**
  String get registrationSuccessMessage;

  /// No description provided for @dashboardWelcome.
  ///
  /// In id, this message translates to:
  /// **'Selamat datang'**
  String get dashboardWelcome;

  /// No description provided for @dashboardLogout.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get dashboardLogout;

  /// No description provided for @dashboardSummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan inspeksi'**
  String get dashboardSummaryTitle;

  /// No description provided for @dashboardSummaryBody.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan evaluasi, sesi inspeksi, dan laporan akan ditampilkan di sini bila tersedia untuk akun ini.'**
  String get dashboardSummaryBody;

  /// No description provided for @unknownUser.
  ///
  /// In id, this message translates to:
  /// **'Pengguna'**
  String get unknownUser;

  /// No description provided for @unknownValue.
  ///
  /// In id, this message translates to:
  /// **'-'**
  String get unknownValue;

  /// No description provided for @roleUnknown.
  ///
  /// In id, this message translates to:
  /// **'Peran belum dikenali'**
  String get roleUnknown;

  /// No description provided for @roleAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleManager.
  ///
  /// In id, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleInspector.
  ///
  /// In id, this message translates to:
  /// **'Inspector'**
  String get roleInspector;

  /// No description provided for @statusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get statusPending;

  /// No description provided for @statusActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In id, this message translates to:
  /// **'Tidak aktif'**
  String get statusInactive;

  /// No description provided for @verdictGood.
  ///
  /// In id, this message translates to:
  /// **'Baik'**
  String get verdictGood;

  /// No description provided for @verdictDefect.
  ///
  /// In id, this message translates to:
  /// **'Cacat'**
  String get verdictDefect;

  /// No description provided for @settingsPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsPageTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa antarmuka aplikasi.'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsThemeSection.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get settingsThemeSection;

  /// No description provided for @settingsThemeDescription.
  ///
  /// In id, this message translates to:
  /// **'Pilih tema antarmuka aplikasi.'**
  String get settingsThemeDescription;

  /// No description provided for @themeModeSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikuti sistem'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeModeDark;

  /// No description provided for @themeToggleToLight.
  ///
  /// In id, this message translates to:
  /// **'Alihkan ke tema terang'**
  String get themeToggleToLight;

  /// No description provided for @themeToggleToDark.
  ///
  /// In id, this message translates to:
  /// **'Alihkan ke tema gelap'**
  String get themeToggleToDark;

  /// No description provided for @settingsSecuritySection.
  ///
  /// In id, this message translates to:
  /// **'Keamanan'**
  String get settingsSecuritySection;

  /// No description provided for @settingsChangePasswordDescription.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi kata sandi saat ini, lalu tetapkan kata sandi baru.'**
  String get settingsChangePasswordDescription;

  /// No description provided for @languageIndonesian.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In id, this message translates to:
  /// **'English (US)'**
  String get languageEnglish;

  /// No description provided for @languageKorean.
  ///
  /// In id, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @componentsPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Komponen UI'**
  String get componentsPageTitle;

  /// No description provided for @componentsButtonsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tombol'**
  String get componentsButtonsTitle;

  /// No description provided for @componentsButtonsDescription.
  ///
  /// In id, this message translates to:
  /// **'Penggunaan dasar, varian, status loading, dan status nonaktif.'**
  String get componentsButtonsDescription;

  /// No description provided for @componentsPrimaryAction.
  ///
  /// In id, this message translates to:
  /// **'Aksi utama'**
  String get componentsPrimaryAction;

  /// No description provided for @componentsTonalVariant.
  ///
  /// In id, this message translates to:
  /// **'Varian tonal'**
  String get componentsTonalVariant;

  /// No description provided for @componentsOutlineVariant.
  ///
  /// In id, this message translates to:
  /// **'Varian outline'**
  String get componentsOutlineVariant;

  /// No description provided for @componentsTextVariant.
  ///
  /// In id, this message translates to:
  /// **'Varian teks'**
  String get componentsTextVariant;

  /// No description provided for @componentsLoadingIdle.
  ///
  /// In id, this message translates to:
  /// **'Coba status loading'**
  String get componentsLoadingIdle;

  /// No description provided for @componentsLoadingBusy.
  ///
  /// In id, this message translates to:
  /// **'Memproses…'**
  String get componentsLoadingBusy;

  /// No description provided for @componentsDisabledAction.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif tanpa aksi'**
  String get componentsDisabledAction;

  /// No description provided for @componentsInputsTitle.
  ///
  /// In id, this message translates to:
  /// **'Input teks'**
  String get componentsInputsTitle;

  /// No description provided for @componentsInputsDescription.
  ///
  /// In id, this message translates to:
  /// **'Label, helper, error, kata sandi, dan status nonaktif.'**
  String get componentsInputsDescription;

  /// No description provided for @componentsHelperText.
  ///
  /// In id, this message translates to:
  /// **'Hanya untuk contoh; tidak ada data yang dikirim.'**
  String get componentsHelperText;

  /// No description provided for @componentsErrorFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Input dengan error'**
  String get componentsErrorFieldLabel;

  /// No description provided for @componentsErrorFieldPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Coba ketik sesuatu'**
  String get componentsErrorFieldPlaceholder;

  /// No description provided for @componentsErrorFieldMessage.
  ///
  /// In id, this message translates to:
  /// **'Contoh pesan validasi untuk kolom ini.'**
  String get componentsErrorFieldMessage;

  /// No description provided for @componentsPasswordFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi'**
  String get componentsPasswordFieldLabel;

  /// No description provided for @componentsDisabledFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Input nonaktif'**
  String get componentsDisabledFieldLabel;

  /// No description provided for @componentsDisabledFieldValue.
  ///
  /// In id, this message translates to:
  /// **'Tidak aktif'**
  String get componentsDisabledFieldValue;

  /// No description provided for @componentsInteractionTitle.
  ///
  /// In id, this message translates to:
  /// **'Interaksi desktop dan mobile'**
  String get componentsInteractionTitle;

  /// No description provided for @componentsInteractionDescription.
  ///
  /// In id, this message translates to:
  /// **'Area lipat untuk memastikan tap, klik, dan keyboard bekerja.'**
  String get componentsInteractionDescription;

  /// No description provided for @componentsShowDetails.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan detail'**
  String get componentsShowDetails;

  /// No description provided for @componentsHideDetails.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan detail'**
  String get componentsHideDetails;

  /// No description provided for @componentsInteractionBody.
  ///
  /// In id, this message translates to:
  /// **'Konten ini muncul dari state nyata, bukan animasi statis. Gunakan Tab untuk berpindah fokus dan Enter untuk mengaktifkan tombol.'**
  String get componentsInteractionBody;

  /// No description provided for @errorNetwork.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat terhubung. Periksa koneksi Anda.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In id, this message translates to:
  /// **'Permintaan memakan waktu terlalu lama. Silakan coba lagi.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In id, this message translates to:
  /// **'Sesi Anda telah berakhir. Silakan masuk kembali.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In id, this message translates to:
  /// **'Anda tidak memiliki akses untuk tindakan ini.'**
  String get errorForbidden;

  /// No description provided for @errorValidation.
  ///
  /// In id, this message translates to:
  /// **'Data yang dikirim belum valid. Periksa kembali isian Anda.'**
  String get errorValidation;

  /// No description provided for @errorNotFound.
  ///
  /// In id, this message translates to:
  /// **'Data yang diminta tidak ditemukan.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In id, this message translates to:
  /// **'Permintaan bertentangan dengan data saat ini.'**
  String get errorConflict;

  /// No description provided for @errorServer.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kendala. Silakan coba lagi nanti.'**
  String get errorServer;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In id, this message translates to:
  /// **'Hasil yang diterima tidak dikenali. Hubungi administrator bila masalah berlanjut.'**
  String get errorInvalidResponse;

  /// No description provided for @errorCancelled.
  ///
  /// In id, this message translates to:
  /// **'Permintaan dibatalkan.'**
  String get errorCancelled;

  /// No description provided for @errorUnknown.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan yang tidak terduga. Silakan coba lagi.'**
  String get errorUnknown;

  /// No description provided for @errorSessionRestoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Sesi tersimpan tidak dapat dibaca. Silakan masuk kembali.'**
  String get errorSessionRestoreFailed;

  /// No description provided for @errorSessionStorageFailed.
  ///
  /// In id, this message translates to:
  /// **'Sesi tidak dapat disimpan di perangkat. Silakan coba lagi.'**
  String get errorSessionStorageFailed;

  /// No description provided for @errorSessionClearFailed.
  ///
  /// In id, this message translates to:
  /// **'Sesi lokal tidak dapat dihapus sepenuhnya. Tutup aplikasi lalu masuk kembali.'**
  String get errorSessionClearFailed;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In id, this message translates to:
  /// **'Sesi Anda telah berakhir. Silakan masuk kembali.'**
  String get errorUnauthenticated;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In id, this message translates to:
  /// **'TT ID atau kata sandi tidak sesuai.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAccountPending.
  ///
  /// In id, this message translates to:
  /// **'Akun Anda masih menunggu persetujuan administrator.'**
  String get errorAccountPending;

  /// No description provided for @errorAccountInactive.
  ///
  /// In id, this message translates to:
  /// **'Akun Anda tidak aktif. Hubungi administrator.'**
  String get errorAccountInactive;

  /// No description provided for @errorPasswordChangeRequired.
  ///
  /// In id, this message translates to:
  /// **'Anda harus mengganti kata sandi sebelum melanjutkan.'**
  String get errorPasswordChangeRequired;

  /// No description provided for @errorMethodNotAllowed.
  ///
  /// In id, this message translates to:
  /// **'Permintaan ini tidak didukung.'**
  String get errorMethodNotAllowed;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.'**
  String get errorTooManyRequests;

  /// No description provided for @errorTooManyRequestsRetry.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak percobaan. Tunggu {seconds} detik lalu coba lagi.'**
  String errorTooManyRequestsRetry(int seconds);

  /// No description provided for @errorHttpError.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan yang tidak terduga. Silakan coba lagi.'**
  String get errorHttpError;

  /// No description provided for @companyName.
  ///
  /// In id, this message translates to:
  /// **'PT TKG TAEKWANG INDONESIA'**
  String get companyName;

  /// No description provided for @digitalAaaSystem.
  ///
  /// In id, this message translates to:
  /// **'Digital AAA System'**
  String get digitalAaaSystem;

  /// No description provided for @qualityControlPlatform.
  ///
  /// In id, this message translates to:
  /// **'QUALITY CONTROL PLATFORM'**
  String get qualityControlPlatform;

  /// No description provided for @heroTitle.
  ///
  /// In id, this message translates to:
  /// **'Measurement you can trust.'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Evaluasi sistem ukur yang konsisten, akurat, dan siap diaudit.'**
  String get heroSubtitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In id, this message translates to:
  /// **'Selamat datang'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk menggunakan TT ID Anda.'**
  String get welcomeSubtitle;

  /// No description provided for @rememberMe.
  ///
  /// In id, this message translates to:
  /// **'Ingat saya'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In id, this message translates to:
  /// **'Lupa kata sandi?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordMessage.
  ///
  /// In id, this message translates to:
  /// **'Silakan hubungi administrator sistem perusahaan untuk mereset kata sandi akun Anda.'**
  String get forgotPasswordMessage;

  /// No description provided for @securityBadge.
  ///
  /// In id, this message translates to:
  /// **'Akses internal terenkripsi & terproteksi'**
  String get securityBadge;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun?'**
  String get alreadyHaveAccount;

  /// No description provided for @registerHeroSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bergabung dengan sistem inspeksi kualitas perusahaan.'**
  String get registerHeroSubtitle;

  /// No description provided for @evaluationPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Evaluasi sesi'**
  String get evaluationPageTitle;

  /// No description provided for @evaluationAgreementTitle.
  ///
  /// In id, this message translates to:
  /// **'Kesesuaian sesi'**
  String get evaluationAgreementTitle;

  /// No description provided for @evaluationBetweenAgreement.
  ///
  /// In id, this message translates to:
  /// **'Kesesuaian antar peserta'**
  String get evaluationBetweenAgreement;

  /// No description provided for @evaluationAllVsStandard.
  ///
  /// In id, this message translates to:
  /// **'Kesesuaian dengan standar'**
  String get evaluationAllVsStandard;

  /// No description provided for @evaluationComparedSamples.
  ///
  /// In id, this message translates to:
  /// **'Sampel dibandingkan'**
  String get evaluationComparedSamples;

  /// No description provided for @evaluationExcludedSamples.
  ///
  /// In id, this message translates to:
  /// **'Sampel dikecualikan'**
  String get evaluationExcludedSamples;

  /// No description provided for @evaluationParticipantsCompared.
  ///
  /// In id, this message translates to:
  /// **'Peserta dibandingkan'**
  String get evaluationParticipantsCompared;

  /// No description provided for @evaluationNotAvailable.
  ///
  /// In id, this message translates to:
  /// **'Tidak tersedia'**
  String get evaluationNotAvailable;

  /// No description provided for @evaluationAgreementUnavailableHint.
  ///
  /// In id, this message translates to:
  /// **'Kesesuaian membutuhkan minimal dua peserta yang menyelesaikan sesi dan minimal satu sampel yang dapat dibandingkan.'**
  String get evaluationAgreementUnavailableHint;

  /// No description provided for @evaluationSessionToken.
  ///
  /// In id, this message translates to:
  /// **'Token sesi'**
  String get evaluationSessionToken;

  /// No description provided for @evaluationSessionDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal sesi'**
  String get evaluationSessionDate;

  /// No description provided for @evaluationSessionStatus.
  ///
  /// In id, this message translates to:
  /// **'Status sesi'**
  String get evaluationSessionStatus;

  /// No description provided for @evaluationSamplesCount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah sampel'**
  String get evaluationSamplesCount;

  /// No description provided for @evaluationParticipantsCount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah peserta'**
  String get evaluationParticipantsCount;

  /// No description provided for @evaluationParticipantsTitle.
  ///
  /// In id, this message translates to:
  /// **'Metrik evaluasi peserta'**
  String get evaluationParticipantsTitle;

  /// No description provided for @evaluationParticipantName.
  ///
  /// In id, this message translates to:
  /// **'Peserta'**
  String get evaluationParticipantName;

  /// No description provided for @evaluationEffectiveness.
  ///
  /// In id, this message translates to:
  /// **'Efektivitas'**
  String get evaluationEffectiveness;

  /// No description provided for @evaluationMissRate.
  ///
  /// In id, this message translates to:
  /// **'Tingkat lolos'**
  String get evaluationMissRate;

  /// No description provided for @evaluationFalseAlarmRate.
  ///
  /// In id, this message translates to:
  /// **'Tingkat alarm palsu'**
  String get evaluationFalseAlarmRate;

  /// No description provided for @evaluationStatusHint.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get evaluationStatusHint;

  /// No description provided for @evaluationPartTypesTitle.
  ///
  /// In id, this message translates to:
  /// **'Evaluasi per tipe part'**
  String get evaluationPartTypesTitle;

  /// No description provided for @evaluationPartTypePrimary.
  ///
  /// In id, this message translates to:
  /// **'Utama'**
  String get evaluationPartTypePrimary;

  /// No description provided for @statusIncomplete.
  ///
  /// In id, this message translates to:
  /// **'Belum selesai'**
  String get statusIncomplete;

  /// No description provided for @sessionStatusDraft.
  ///
  /// In id, this message translates to:
  /// **'Draf'**
  String get sessionStatusDraft;

  /// No description provided for @sessionStatusInProgress.
  ///
  /// In id, this message translates to:
  /// **'Berlangsung'**
  String get sessionStatusInProgress;

  /// No description provided for @sessionStatusCompleted.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get sessionStatusCompleted;

  /// No description provided for @sessionStatusUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status belum dikenali'**
  String get sessionStatusUnknown;

  /// No description provided for @dashboardActiveSessions.
  ///
  /// In id, this message translates to:
  /// **'Sesi aktif'**
  String get dashboardActiveSessions;

  /// No description provided for @dashboardInspectionProgress.
  ///
  /// In id, this message translates to:
  /// **'Progress inspeksi'**
  String get dashboardInspectionProgress;

  /// No description provided for @dashboardLastEffectiveness.
  ///
  /// In id, this message translates to:
  /// **'Efektivitas terakhir'**
  String get dashboardLastEffectiveness;

  /// No description provided for @dashboardQuickStart.
  ///
  /// In id, this message translates to:
  /// **'Mulai sesi cepat'**
  String get dashboardQuickStart;

  /// No description provided for @dashboardSystemEffectiveness.
  ///
  /// In id, this message translates to:
  /// **'Efektivitas sistem (Semua vs Standar)'**
  String get dashboardSystemEffectiveness;

  /// No description provided for @dashboardJudgementDistribution.
  ///
  /// In id, this message translates to:
  /// **'Distribusi penilaian'**
  String get dashboardJudgementDistribution;

  /// No description provided for @dashboardAgreementTrend.
  ///
  /// In id, this message translates to:
  /// **'Tren kesesuaian'**
  String get dashboardAgreementTrend;

  /// No description provided for @dashboardAuditAttention.
  ///
  /// In id, this message translates to:
  /// **'Perlu perhatian'**
  String get dashboardAuditAttention;

  /// No description provided for @dashboardSystemHealth.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan sistem'**
  String get dashboardSystemHealth;

  /// No description provided for @dashboardPendingUsers.
  ///
  /// In id, this message translates to:
  /// **'User menunggu'**
  String get dashboardPendingUsers;

  /// No description provided for @dashboardForceClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup paksa'**
  String get dashboardForceClose;

  /// No description provided for @judgementAcceptable.
  ///
  /// In id, this message translates to:
  /// **'Dapat diterima'**
  String get judgementAcceptable;

  /// No description provided for @judgementMarginal.
  ///
  /// In id, this message translates to:
  /// **'Marginal'**
  String get judgementMarginal;

  /// No description provided for @judgementUnacceptable.
  ///
  /// In id, this message translates to:
  /// **'Tidak dapat diterima'**
  String get judgementUnacceptable;

  /// No description provided for @actionCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get actionCancel;

  /// No description provided for @actionLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lagi'**
  String get actionLoadMore;

  /// No description provided for @forceCloseConfirmMessage.
  ///
  /// In id, this message translates to:
  /// **'Apakah Anda yakin ingin menutup sesi ini secara paksa? Peserta yang belum selesai akan menyimpan jawaban mereka tetapi tidak akan dievaluasi.'**
  String get forceCloseConfirmMessage;

  /// No description provided for @dashboardCompletedSessions.
  ///
  /// In id, this message translates to:
  /// **'Sesi selesai'**
  String get dashboardCompletedSessions;

  /// No description provided for @dashboardTotalSessions.
  ///
  /// In id, this message translates to:
  /// **'Total sesi'**
  String get dashboardTotalSessions;

  /// No description provided for @dashboardSamplesCount.
  ///
  /// In id, this message translates to:
  /// **'{count} sampel'**
  String dashboardSamplesCount(int count);

  /// No description provided for @dashboardParticipantsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} peserta'**
  String dashboardParticipantsCount(int count);

  /// No description provided for @dashboardNoActiveSessionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada sesi aktif'**
  String get dashboardNoActiveSessionsTitle;

  /// No description provided for @dashboardNoActiveSessionsMessage.
  ///
  /// In id, this message translates to:
  /// **'Saat ini tidak ada sesi inspeksi yang sedang berlangsung.'**
  String get dashboardNoActiveSessionsMessage;

  /// No description provided for @dashboardNoCompletedSessionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada sesi selesai'**
  String get dashboardNoCompletedSessionsTitle;

  /// No description provided for @dashboardNoCompletedSessionsMessage.
  ///
  /// In id, this message translates to:
  /// **'Sesi yang telah selesai akan ditampilkan di sini.'**
  String get dashboardNoCompletedSessionsMessage;

  /// No description provided for @dashboardNoSessionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada sesi'**
  String get dashboardNoSessionsTitle;

  /// No description provided for @dashboardNoSessionsMessage.
  ///
  /// In id, this message translates to:
  /// **'Sesi inspeksi yang ditugaskan kepada Anda akan tampil di sini.'**
  String get dashboardNoSessionsMessage;

  /// No description provided for @dashboardRefresh.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get dashboardRefresh;

  /// No description provided for @dashboardLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat sesi'**
  String get dashboardLoadFailed;

  /// No description provided for @dashboardLoadingSessions.
  ///
  /// In id, this message translates to:
  /// **'Memuat sesi…'**
  String get dashboardLoadingSessions;

  /// No description provided for @dashboardLoadingSessionsHint.
  ///
  /// In id, this message translates to:
  /// **'Mengambil sesi inspeksi terbaru.'**
  String get dashboardLoadingSessionsHint;

  /// No description provided for @dashboardLoadingEvaluation.
  ///
  /// In id, this message translates to:
  /// **'Memuat evaluasi…'**
  String get dashboardLoadingEvaluation;

  /// No description provided for @dashboardLoadingEvaluationHint.
  ///
  /// In id, this message translates to:
  /// **'Sedang menyiapkan kesesuaian sesi terbaru.'**
  String get dashboardLoadingEvaluationHint;

  /// No description provided for @dashboardLatestEvaluation.
  ///
  /// In id, this message translates to:
  /// **'Evaluasi terbaru'**
  String get dashboardLatestEvaluation;

  /// No description provided for @dashboardLatestEvaluationHint.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan nilai untuk sesi selesai terbaru.'**
  String get dashboardLatestEvaluationHint;

  /// No description provided for @dashboardOpenEvaluation.
  ///
  /// In id, this message translates to:
  /// **'Buka evaluasi'**
  String get dashboardOpenEvaluation;

  /// No description provided for @dashboardForceCloseSuccess.
  ///
  /// In id, this message translates to:
  /// **'Sesi ditutup.'**
  String get dashboardForceCloseSuccess;

  /// No description provided for @featureComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Fitur ini belum tersedia.'**
  String get featureComingSoon;

  /// No description provided for @navDashboard.
  ///
  /// In id, this message translates to:
  /// **'Dasbor'**
  String get navDashboard;

  /// No description provided for @navSessions.
  ///
  /// In id, this message translates to:
  /// **'Sesi'**
  String get navSessions;

  /// No description provided for @navSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get navSettings;

  /// No description provided for @dashboardEyebrow.
  ///
  /// In id, this message translates to:
  /// **'RINGKASAN OPERASIONAL'**
  String get dashboardEyebrow;

  /// No description provided for @dashboardGreeting.
  ///
  /// In id, this message translates to:
  /// **'Halo, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardHeroSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau sesi inspeksi dan kesesuaian sistem pengukuran dari satu tempat.'**
  String get dashboardHeroSubtitle;

  /// No description provided for @dashboardMoreActions.
  ///
  /// In id, this message translates to:
  /// **'Tindakan lainnya'**
  String get dashboardMoreActions;

  /// No description provided for @sessionsTabEyebrow.
  ///
  /// In id, this message translates to:
  /// **'SESI INSPEKSI'**
  String get sessionsTabEyebrow;

  /// No description provided for @sessionsTabTitle.
  ///
  /// In id, this message translates to:
  /// **'Sesi inspeksi'**
  String get sessionsTabTitle;

  /// No description provided for @sessionsTabSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Telusuri sesi sesuai peran dan status Anda.'**
  String get sessionsTabSubtitle;

  /// No description provided for @sessionsFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get sessionsFilterAll;

  /// No description provided for @sessionsFilterTeam.
  ///
  /// In id, this message translates to:
  /// **'Tim'**
  String get sessionsFilterTeam;

  /// No description provided for @sessionsFilterPartType.
  ///
  /// In id, this message translates to:
  /// **'Tipe part'**
  String get sessionsFilterPartType;

  /// No description provided for @sessionsAllTeams.
  ///
  /// In id, this message translates to:
  /// **'Semua tim'**
  String get sessionsAllTeams;

  /// No description provided for @sessionsAllPartTypes.
  ///
  /// In id, this message translates to:
  /// **'Semua tipe part'**
  String get sessionsAllPartTypes;

  /// No description provided for @sessionsEmptyFilterTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada sesi dengan status ini'**
  String get sessionsEmptyFilterTitle;

  /// No description provided for @sessionsEmptyFilterMessage.
  ///
  /// In id, this message translates to:
  /// **'Pilih status lain atau tampilkan semua sesi.'**
  String get sessionsEmptyFilterMessage;

  /// No description provided for @settingsHeroEyebrow.
  ///
  /// In id, this message translates to:
  /// **'PREFERENSI'**
  String get settingsHeroEyebrow;

  /// No description provided for @settingsHeroSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Atur bahasa antarmuka aplikasi.'**
  String get settingsHeroSubtitle;

  /// No description provided for @chartAgreementStandardAxis.
  ///
  /// In id, this message translates to:
  /// **'Standar'**
  String get chartAgreementStandardAxis;

  /// No description provided for @chartAgreementBetweenAxis.
  ///
  /// In id, this message translates to:
  /// **'Antar peserta'**
  String get chartAgreementBetweenAxis;

  /// No description provided for @dashboardSessionComposition.
  ///
  /// In id, this message translates to:
  /// **'Komposisi sesi'**
  String get dashboardSessionComposition;

  /// No description provided for @dashboardSessionCompositionHint.
  ///
  /// In id, this message translates to:
  /// **'Dihitung dari daftar sesi saat ini.'**
  String get dashboardSessionCompositionHint;

  /// No description provided for @dashboardSessionTotal.
  ///
  /// In id, this message translates to:
  /// **'TOTAL'**
  String get dashboardSessionTotal;

  /// No description provided for @navMasterData.
  ///
  /// In id, this message translates to:
  /// **'Master Data'**
  String get navMasterData;

  /// No description provided for @dashboardOpenMenu.
  ///
  /// In id, this message translates to:
  /// **'Buka menu'**
  String get dashboardOpenMenu;

  /// No description provided for @sidebarMasterData.
  ///
  /// In id, this message translates to:
  /// **'Master data'**
  String get sidebarMasterData;

  /// No description provided for @sidebarGeneral.
  ///
  /// In id, this message translates to:
  /// **'Umum'**
  String get sidebarGeneral;

  /// No description provided for @masterDataEyebrow.
  ///
  /// In id, this message translates to:
  /// **'MASTER DATA'**
  String get masterDataEyebrow;

  /// No description provided for @masterDataTitle.
  ///
  /// In id, this message translates to:
  /// **'Master data'**
  String get masterDataTitle;

  /// No description provided for @masterDataSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola plant, line, tipe part, tim, dan sampel inspeksi.'**
  String get masterDataSubtitle;

  /// No description provided for @masterDataPlants.
  ///
  /// In id, this message translates to:
  /// **'Plant'**
  String get masterDataPlants;

  /// No description provided for @masterDataLines.
  ///
  /// In id, this message translates to:
  /// **'Line'**
  String get masterDataLines;

  /// No description provided for @masterDataPartTypes.
  ///
  /// In id, this message translates to:
  /// **'Tipe Part'**
  String get masterDataPartTypes;

  /// No description provided for @masterDataTeams.
  ///
  /// In id, this message translates to:
  /// **'Tim'**
  String get masterDataTeams;

  /// No description provided for @masterDataSamples.
  ///
  /// In id, this message translates to:
  /// **'Sampel'**
  String get masterDataSamples;

  /// No description provided for @masterDataAddPlant.
  ///
  /// In id, this message translates to:
  /// **'Tambah plant'**
  String get masterDataAddPlant;

  /// No description provided for @masterDataAddPartType.
  ///
  /// In id, this message translates to:
  /// **'Tambah tipe part'**
  String get masterDataAddPartType;

  /// No description provided for @masterDataAddTeam.
  ///
  /// In id, this message translates to:
  /// **'Tambah tim'**
  String get masterDataAddTeam;

  /// No description provided for @masterDataAddSample.
  ///
  /// In id, this message translates to:
  /// **'Tambah sampel'**
  String get masterDataAddSample;

  /// No description provided for @masterDataEditPlant.
  ///
  /// In id, this message translates to:
  /// **'Ubah plant'**
  String get masterDataEditPlant;

  /// No description provided for @masterDataEditPartType.
  ///
  /// In id, this message translates to:
  /// **'Ubah tipe part'**
  String get masterDataEditPartType;

  /// No description provided for @masterDataEditTeam.
  ///
  /// In id, this message translates to:
  /// **'Ubah tim'**
  String get masterDataEditTeam;

  /// No description provided for @masterDataEditSample.
  ///
  /// In id, this message translates to:
  /// **'Ubah sampel'**
  String get masterDataEditSample;

  /// No description provided for @masterDataAddLine.
  ///
  /// In id, this message translates to:
  /// **'Tambah line'**
  String get masterDataAddLine;

  /// No description provided for @masterDataEditLine.
  ///
  /// In id, this message translates to:
  /// **'Ubah line'**
  String get masterDataEditLine;

  /// No description provided for @masterDataMoreActions.
  ///
  /// In id, this message translates to:
  /// **'Tindakan lainnya'**
  String get masterDataMoreActions;

  /// No description provided for @masterDataEditAction.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get masterDataEditAction;

  /// No description provided for @masterDataHistoryAction.
  ///
  /// In id, this message translates to:
  /// **'Riwayat kunci jawaban'**
  String get masterDataHistoryAction;

  /// No description provided for @masterDataDeleteAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get masterDataDeleteAction;

  /// No description provided for @masterDataSaveAction.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get masterDataSaveAction;

  /// No description provided for @masterDataSelectAction.
  ///
  /// In id, this message translates to:
  /// **'Pilih'**
  String get masterDataSelectAction;

  /// No description provided for @masterDataCloseAction.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get masterDataCloseAction;

  /// No description provided for @masterDataClearSearch.
  ///
  /// In id, this message translates to:
  /// **'Bersihkan pencarian'**
  String get masterDataClearSearch;

  /// No description provided for @masterDataCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode'**
  String get masterDataCodeLabel;

  /// No description provided for @masterDataCodePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Contoh: PLT-01'**
  String get masterDataCodePlaceholder;

  /// No description provided for @masterDataNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get masterDataNameLabel;

  /// No description provided for @masterDataNamePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Nama data master'**
  String get masterDataNamePlaceholder;

  /// No description provided for @masterDataActiveLabel.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get masterDataActiveLabel;

  /// No description provided for @masterDataActiveHint.
  ///
  /// In id, this message translates to:
  /// **'Data nonaktif tetap tersimpan tetapi tidak dipakai untuk data baru.'**
  String get masterDataActiveHint;

  /// No description provided for @masterDataPlantLabel.
  ///
  /// In id, this message translates to:
  /// **'Plant'**
  String get masterDataPlantLabel;

  /// No description provided for @masterDataPartTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tipe part'**
  String get masterDataPartTypeLabel;

  /// No description provided for @masterDataAnswerKeyLabel.
  ///
  /// In id, this message translates to:
  /// **'Kunci jawaban'**
  String get masterDataAnswerKeyLabel;

  /// No description provided for @masterDataPlantFilterLabel.
  ///
  /// In id, this message translates to:
  /// **'Filter plant'**
  String get masterDataPlantFilterLabel;

  /// No description provided for @masterDataPartTypeFilterLabel.
  ///
  /// In id, this message translates to:
  /// **'Filter tipe part'**
  String get masterDataPartTypeFilterLabel;

  /// No description provided for @masterDataAllPlants.
  ///
  /// In id, this message translates to:
  /// **'Semua plant'**
  String get masterDataAllPlants;

  /// No description provided for @masterDataAllPartTypes.
  ///
  /// In id, this message translates to:
  /// **'Semua tipe part'**
  String get masterDataAllPartTypes;

  /// No description provided for @masterDataFilterLabel.
  ///
  /// In id, this message translates to:
  /// **'Filter'**
  String get masterDataFilterLabel;

  /// No description provided for @masterDataFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get masterDataFilterAll;

  /// No description provided for @masterDataActiveFilterCount.
  ///
  /// In id, this message translates to:
  /// **'{count} filter aktif'**
  String masterDataActiveFilterCount(int count);

  /// No description provided for @masterDataClearFilter.
  ///
  /// In id, this message translates to:
  /// **'Hapus filter'**
  String get masterDataClearFilter;

  /// No description provided for @masterDataPlantCodeFilterHint.
  ///
  /// In id, this message translates to:
  /// **'Kode plant'**
  String get masterDataPlantCodeFilterHint;

  /// No description provided for @masterDataLineCodeFilterHint.
  ///
  /// In id, this message translates to:
  /// **'Kode line'**
  String get masterDataLineCodeFilterHint;

  /// No description provided for @masterDataPartTypeNameFilterHint.
  ///
  /// In id, this message translates to:
  /// **'Nama tipe part'**
  String get masterDataPartTypeNameFilterHint;

  /// No description provided for @masterDataTeamNameFilterHint.
  ///
  /// In id, this message translates to:
  /// **'Nama tim'**
  String get masterDataTeamNameFilterHint;

  /// No description provided for @masterDataSampleCodeFilterHint.
  ///
  /// In id, this message translates to:
  /// **'Kode sampel'**
  String get masterDataSampleCodeFilterHint;

  /// No description provided for @masterDataSelectPlant.
  ///
  /// In id, this message translates to:
  /// **'Pilih plant'**
  String get masterDataSelectPlant;

  /// No description provided for @masterDataSelectPartType.
  ///
  /// In id, this message translates to:
  /// **'Pilih tipe part'**
  String get masterDataSelectPartType;

  /// No description provided for @masterDataCodeRequired.
  ///
  /// In id, this message translates to:
  /// **'Kode wajib diisi.'**
  String get masterDataCodeRequired;

  /// No description provided for @masterDataCodeTooLong.
  ///
  /// In id, this message translates to:
  /// **'Kode maksimal {max} karakter.'**
  String masterDataCodeTooLong(int max);

  /// No description provided for @masterDataNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi.'**
  String get masterDataNameRequired;

  /// No description provided for @masterDataNameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal {max} karakter.'**
  String masterDataNameTooLong(int max);

  /// No description provided for @masterDataPlantRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih plant.'**
  String get masterDataPlantRequired;

  /// No description provided for @masterDataPartTypeRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih tipe part.'**
  String get masterDataPartTypeRequired;

  /// No description provided for @masterDataAnswerKeyRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih kunci jawaban.'**
  String get masterDataAnswerKeyRequired;

  /// No description provided for @masterDataNoPlantsAvailable.
  ///
  /// In id, this message translates to:
  /// **'Belum ada plant. Tambahkan plant terlebih dahulu.'**
  String get masterDataNoPlantsAvailable;

  /// No description provided for @masterDataNoPartTypesAvailable.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tipe part. Tambahkan tipe part terlebih dahulu.'**
  String get masterDataNoPartTypesAvailable;

  /// No description provided for @masterDataLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat master data…'**
  String get masterDataLoading;

  /// No description provided for @masterDataLoadingHint.
  ///
  /// In id, this message translates to:
  /// **'Mengambil data terbaru.'**
  String get masterDataLoadingHint;

  /// No description provided for @masterDataLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat master data'**
  String get masterDataLoadFailed;

  /// No description provided for @masterDataEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data'**
  String get masterDataEmptyTitle;

  /// No description provided for @masterDataEmptyPlants.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan plant untuk mulai mengelola data master.'**
  String get masterDataEmptyPlants;

  /// No description provided for @masterDataEmptyPartTypes.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan tipe part untuk mengelompokkan sampel.'**
  String get masterDataEmptyPartTypes;

  /// No description provided for @masterDataEmptyTeams.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan tim dan hubungkan dengan plant.'**
  String get masterDataEmptyTeams;

  /// No description provided for @masterDataEmptySamples.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan sampel beserta kunci jawabannya.'**
  String get masterDataEmptySamples;

  /// No description provided for @masterDataEmptyLines.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan line dan hubungkan dengan plant.'**
  String get masterDataEmptyLines;

  /// No description provided for @masterDataSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari data master'**
  String get masterDataSearchHint;

  /// No description provided for @masterDataRecordCount.
  ///
  /// In id, this message translates to:
  /// **'{count} data'**
  String masterDataRecordCount(int count);

  /// No description provided for @masterDataLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lebih banyak'**
  String get masterDataLoadMore;

  /// No description provided for @masterDataSamplesCount.
  ///
  /// In id, this message translates to:
  /// **'{count} sampel'**
  String masterDataSamplesCount(int count);

  /// No description provided for @masterDataTeamPlant.
  ///
  /// In id, this message translates to:
  /// **'Plant: {plant}'**
  String masterDataTeamPlant(String plant);

  /// No description provided for @masterDataSamplePartType.
  ///
  /// In id, this message translates to:
  /// **'Tipe part: {partType}'**
  String masterDataSamplePartType(String partType);

  /// No description provided for @masterDataSaved.
  ///
  /// In id, this message translates to:
  /// **'Data master disimpan.'**
  String get masterDataSaved;

  /// No description provided for @masterDataDeleted.
  ///
  /// In id, this message translates to:
  /// **'Data master dihapus.'**
  String get masterDataDeleted;

  /// No description provided for @masterDataDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus data master?'**
  String get masterDataDeleteTitle;

  /// No description provided for @masterDataDeleteMessage.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\" akan dihapus. Tindakan ini tidak dapat dibatalkan.'**
  String masterDataDeleteMessage(String name);

  /// No description provided for @masterDataKeyHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat kunci jawaban'**
  String get masterDataKeyHistoryTitle;

  /// No description provided for @masterDataLoadingHistory.
  ///
  /// In id, this message translates to:
  /// **'Memuat riwayat…'**
  String get masterDataLoadingHistory;

  /// No description provided for @masterDataLoadingHistoryHint.
  ///
  /// In id, this message translates to:
  /// **'Mengambil riwayat perubahan kunci jawaban.'**
  String get masterDataLoadingHistoryHint;

  /// No description provided for @masterDataKeyHistoryEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat'**
  String get masterDataKeyHistoryEmptyTitle;

  /// No description provided for @masterDataKeyHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Perubahan kunci jawaban sampel ini akan tampil di sini.'**
  String get masterDataKeyHistoryEmpty;

  /// No description provided for @masterDataKeyHistoryChangedBy.
  ///
  /// In id, this message translates to:
  /// **'Diubah oleh {name}'**
  String masterDataKeyHistoryChangedBy(String name);

  /// No description provided for @actionCopy.
  ///
  /// In id, this message translates to:
  /// **'Salin'**
  String get actionCopy;

  /// No description provided for @actionClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get actionClose;

  /// No description provided for @actionSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get actionSave;

  /// No description provided for @actionSelect.
  ///
  /// In id, this message translates to:
  /// **'Pilih'**
  String get actionSelect;

  /// No description provided for @sidebarAdministration.
  ///
  /// In id, this message translates to:
  /// **'Administrasi'**
  String get sidebarAdministration;

  /// No description provided for @sidebarUsers.
  ///
  /// In id, this message translates to:
  /// **'Pengguna'**
  String get sidebarUsers;

  /// No description provided for @sidebarActivityLogs.
  ///
  /// In id, this message translates to:
  /// **'Log aktivitas'**
  String get sidebarActivityLogs;

  /// No description provided for @activityLogsTitle.
  ///
  /// In id, this message translates to:
  /// **'Log aktivitas'**
  String get activityLogsTitle;

  /// No description provided for @activityLogsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Catatan administratif hanya-baca.'**
  String get activityLogsSubtitle;

  /// No description provided for @activityLogsRecordCount.
  ///
  /// In id, this message translates to:
  /// **'{count} catatan'**
  String activityLogsRecordCount(int count);

  /// No description provided for @activityLogsLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat log aktivitas'**
  String get activityLogsLoading;

  /// No description provided for @activityLogsLoadingHint.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan catatan terbaru.'**
  String get activityLogsLoadingHint;

  /// No description provided for @activityLogsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Log aktivitas gagal dimuat'**
  String get activityLogsLoadFailed;

  /// No description provided for @activityLogsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas'**
  String get activityLogsEmptyTitle;

  /// No description provided for @activityLogsEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada catatan yang cocok dengan filter saat ini.'**
  String get activityLogsEmptyMessage;

  /// No description provided for @activityLogsLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lebih banyak'**
  String get activityLogsLoadMore;

  /// No description provided for @activityLogsFilter.
  ///
  /// In id, this message translates to:
  /// **'Filter'**
  String get activityLogsFilter;

  /// No description provided for @activityLogsAllActions.
  ///
  /// In id, this message translates to:
  /// **'Semua aksi'**
  String get activityLogsAllActions;

  /// No description provided for @activityLogsFilterAction.
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get activityLogsFilterAction;

  /// No description provided for @activityLogsFilterActor.
  ///
  /// In id, this message translates to:
  /// **'ID pelaku'**
  String get activityLogsFilterActor;

  /// No description provided for @activityLogsFilterActorHint.
  ///
  /// In id, this message translates to:
  /// **'UUID pengguna, dipisah koma untuk beberapa'**
  String get activityLogsFilterActorHint;

  /// No description provided for @activityLogsFilterSubjectType.
  ///
  /// In id, this message translates to:
  /// **'Jenis subjek'**
  String get activityLogsFilterSubjectType;

  /// No description provided for @activityLogsAllSubjectTypes.
  ///
  /// In id, this message translates to:
  /// **'Semua jenis'**
  String get activityLogsAllSubjectTypes;

  /// No description provided for @activityLogsFilterSubject.
  ///
  /// In id, this message translates to:
  /// **'ID subjek'**
  String get activityLogsFilterSubject;

  /// No description provided for @activityLogsFilterSubjectHint.
  ///
  /// In id, this message translates to:
  /// **'UUID pengguna atau sesi, dipisah koma'**
  String get activityLogsFilterSubjectHint;

  /// No description provided for @activityLogsFilterDateFrom.
  ///
  /// In id, this message translates to:
  /// **'Tanggal mulai'**
  String get activityLogsFilterDateFrom;

  /// No description provided for @activityLogsFilterDateTo.
  ///
  /// In id, this message translates to:
  /// **'Tanggal akhir'**
  String get activityLogsFilterDateTo;

  /// No description provided for @activityLogsDateHint.
  ///
  /// In id, this message translates to:
  /// **'YYYY-MM-DD'**
  String get activityLogsDateHint;

  /// No description provided for @activityLogsClearFilters.
  ///
  /// In id, this message translates to:
  /// **'Hapus filter'**
  String get activityLogsClearFilters;

  /// No description provided for @activityLogsApplyFilters.
  ///
  /// In id, this message translates to:
  /// **'Terapkan filter'**
  String get activityLogsApplyFilters;

  /// No description provided for @activityLogsActionLabel.
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get activityLogsActionLabel;

  /// No description provided for @activityLogsActorLabel.
  ///
  /// In id, this message translates to:
  /// **'Pelaku'**
  String get activityLogsActorLabel;

  /// No description provided for @activityLogsSubjectLabel.
  ///
  /// In id, this message translates to:
  /// **'Subjek'**
  String get activityLogsSubjectLabel;

  /// No description provided for @activityLogsTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Waktu'**
  String get activityLogsTimeLabel;

  /// No description provided for @activityLogsSystemActor.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get activityLogsSystemActor;

  /// No description provided for @activityLogsUnknownSubject.
  ///
  /// In id, this message translates to:
  /// **'Subjek tidak diketahui'**
  String get activityLogsUnknownSubject;

  /// No description provided for @activityLogsSubjectUser.
  ///
  /// In id, this message translates to:
  /// **'Pengguna'**
  String get activityLogsSubjectUser;

  /// No description provided for @activityLogsSubjectSession.
  ///
  /// In id, this message translates to:
  /// **'Sesi'**
  String get activityLogsSubjectSession;

  /// No description provided for @activityLogActionUserCreated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna dibuat'**
  String get activityLogActionUserCreated;

  /// No description provided for @activityLogActionUserUpdated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna diperbarui'**
  String get activityLogActionUserUpdated;

  /// No description provided for @activityLogActionUserImported.
  ///
  /// In id, this message translates to:
  /// **'Pengguna diimpor'**
  String get activityLogActionUserImported;

  /// No description provided for @activityLogActionUserApproved.
  ///
  /// In id, this message translates to:
  /// **'Pengguna disetujui'**
  String get activityLogActionUserApproved;

  /// No description provided for @activityLogActionUserReactivated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna diaktifkan kembali'**
  String get activityLogActionUserReactivated;

  /// No description provided for @activityLogActionUserDeactivated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna dinonaktifkan'**
  String get activityLogActionUserDeactivated;

  /// No description provided for @activityLogActionUserDeleted.
  ///
  /// In id, this message translates to:
  /// **'Pengguna dihapus'**
  String get activityLogActionUserDeleted;

  /// No description provided for @activityLogActionUserPasswordReset.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi pengguna diatur ulang'**
  String get activityLogActionUserPasswordReset;

  /// No description provided for @activityLogActionSessionCreated.
  ///
  /// In id, this message translates to:
  /// **'Sesi dibuat'**
  String get activityLogActionSessionCreated;

  /// No description provided for @activityLogActionSessionUpdated.
  ///
  /// In id, this message translates to:
  /// **'Sesi diperbarui'**
  String get activityLogActionSessionUpdated;

  /// No description provided for @activityLogActionSessionStarted.
  ///
  /// In id, this message translates to:
  /// **'Sesi dimulai'**
  String get activityLogActionSessionStarted;

  /// No description provided for @activityLogActionSessionClosed.
  ///
  /// In id, this message translates to:
  /// **'Sesi ditutup'**
  String get activityLogActionSessionClosed;

  /// No description provided for @activityLogActionSessionDeleted.
  ///
  /// In id, this message translates to:
  /// **'Sesi dihapus'**
  String get activityLogActionSessionDeleted;

  /// No description provided for @usersTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengguna'**
  String get usersTitle;

  /// No description provided for @usersSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola akun, peran, status, dan tim pengguna.'**
  String get usersSubtitle;

  /// No description provided for @usersAddAction.
  ///
  /// In id, this message translates to:
  /// **'Tambah pengguna'**
  String get usersAddAction;

  /// No description provided for @usersCreateTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah pengguna'**
  String get usersCreateTitle;

  /// No description provided for @usersEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah pengguna'**
  String get usersEditTitle;

  /// No description provided for @usersEmployeeCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode karyawan'**
  String get usersEmployeeCodeLabel;

  /// No description provided for @usersEmployeeCodePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Contoh: EMP-0001'**
  String get usersEmployeeCodePlaceholder;

  /// No description provided for @usersEmployeeCodeRequired.
  ///
  /// In id, this message translates to:
  /// **'Kode karyawan wajib diisi.'**
  String get usersEmployeeCodeRequired;

  /// No description provided for @usersEmployeeCodeTooLong.
  ///
  /// In id, this message translates to:
  /// **'Kode karyawan maksimal {max} karakter.'**
  String usersEmployeeCodeTooLong(int max);

  /// No description provided for @usersNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get usersNameLabel;

  /// No description provided for @usersNamePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Nama pengguna'**
  String get usersNamePlaceholder;

  /// No description provided for @usersNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi.'**
  String get usersNameRequired;

  /// No description provided for @usersNameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal {max} karakter.'**
  String usersNameTooLong(int max);

  /// No description provided for @usersRoleLabel.
  ///
  /// In id, this message translates to:
  /// **'Peran'**
  String get usersRoleLabel;

  /// No description provided for @usersRoleRequired.
  ///
  /// In id, this message translates to:
  /// **'Peran wajib dipilih.'**
  String get usersRoleRequired;

  /// No description provided for @usersTeamLabel.
  ///
  /// In id, this message translates to:
  /// **'Tim'**
  String get usersTeamLabel;

  /// No description provided for @usersTeamRequired.
  ///
  /// In id, this message translates to:
  /// **'Tim wajib dipilih.'**
  String get usersTeamRequired;

  /// No description provided for @usersNoTeam.
  ///
  /// In id, this message translates to:
  /// **'Tanpa tim'**
  String get usersNoTeam;

  /// No description provided for @usersNoTeamsAvailable.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tim. Tambahkan tim di master data terlebih dahulu.'**
  String get usersNoTeamsAvailable;

  /// No description provided for @usersSelectTeamTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih tim'**
  String get usersSelectTeamTitle;

  /// No description provided for @usersSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari berdasarkan nama atau kode karyawan'**
  String get usersSearchHint;

  /// No description provided for @usersAllStatuses.
  ///
  /// In id, this message translates to:
  /// **'Semua status'**
  String get usersAllStatuses;

  /// No description provided for @usersAllRoles.
  ///
  /// In id, this message translates to:
  /// **'Semua peran'**
  String get usersAllRoles;

  /// No description provided for @usersAllTeams.
  ///
  /// In id, this message translates to:
  /// **'Semua tim'**
  String get usersAllTeams;

  /// No description provided for @usersFilterStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get usersFilterStatus;

  /// No description provided for @usersFilterRole.
  ///
  /// In id, this message translates to:
  /// **'Peran'**
  String get usersFilterRole;

  /// No description provided for @usersFilterTeam.
  ///
  /// In id, this message translates to:
  /// **'Tim'**
  String get usersFilterTeam;

  /// No description provided for @usersLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat pengguna...'**
  String get usersLoading;

  /// No description provided for @usersLoadingHint.
  ///
  /// In id, this message translates to:
  /// **'Mengambil data pengguna.'**
  String get usersLoadingHint;

  /// No description provided for @usersLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat pengguna.'**
  String get usersLoadFailed;

  /// No description provided for @usersEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pengguna.'**
  String get usersEmptyTitle;

  /// No description provided for @usersEmptyMessage.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan pengguna untuk mulai mengelola akun.'**
  String get usersEmptyMessage;

  /// No description provided for @usersRecordCount.
  ///
  /// In id, this message translates to:
  /// **'{count} pengguna'**
  String usersRecordCount(int count);

  /// No description provided for @usersLoadMore.
  ///
  /// In id, this message translates to:
  /// **'Muat lebih banyak'**
  String get usersLoadMore;

  /// No description provided for @usersMoreActions.
  ///
  /// In id, this message translates to:
  /// **'Tindakan lainnya'**
  String get usersMoreActions;

  /// No description provided for @usersEditAction.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get usersEditAction;

  /// No description provided for @usersApproveAction.
  ///
  /// In id, this message translates to:
  /// **'Setujui'**
  String get usersApproveAction;

  /// No description provided for @usersApproveTitle.
  ///
  /// In id, this message translates to:
  /// **'Setujui pengguna'**
  String get usersApproveTitle;

  /// No description provided for @usersApproveMessage.
  ///
  /// In id, this message translates to:
  /// **'Pilih tim untuk \"{name}\" sebelum menyetujui akunnya.'**
  String usersApproveMessage(String name);

  /// No description provided for @usersResetPasswordAction.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang kata sandi'**
  String get usersResetPasswordAction;

  /// No description provided for @usersResetPasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang kata sandi?'**
  String get usersResetPasswordTitle;

  /// No description provided for @usersResetPasswordMessage.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi sementara baru akan dibuat untuk \"{name}\". Sesi akun ini akan diakhiri.'**
  String usersResetPasswordMessage(String name);

  /// No description provided for @usersTemporaryPasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi sementara'**
  String get usersTemporaryPasswordTitle;

  /// No description provided for @usersTemporaryPasswordMessage.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\", berikan kata sandi sementara ini sekarang juga. Kata sandi hanya ditampilkan sekali.'**
  String usersTemporaryPasswordMessage(String name);

  /// No description provided for @usersPasswordCopied.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi disalin.'**
  String get usersPasswordCopied;

  /// No description provided for @usersApproved.
  ///
  /// In id, this message translates to:
  /// **'Pengguna disetujui.'**
  String get usersApproved;

  /// No description provided for @usersUpdated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna disimpan.'**
  String get usersUpdated;

  /// No description provided for @usersReactivated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna diaktifkan kembali.'**
  String get usersReactivated;

  /// No description provided for @usersDeactivated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna dinonaktifkan.'**
  String get usersDeactivated;

  /// No description provided for @usersDeleted.
  ///
  /// In id, this message translates to:
  /// **'Pengguna dihapus.'**
  String get usersDeleted;

  /// No description provided for @usersDeactivateTitle.
  ///
  /// In id, this message translates to:
  /// **'Nonaktifkan pengguna?'**
  String get usersDeactivateTitle;

  /// No description provided for @usersDeactivateMessage.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\" tidak akan bisa masuk sampai akunnya diaktifkan kembali.'**
  String usersDeactivateMessage(String name);

  /// No description provided for @usersDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus pengguna?'**
  String get usersDeleteTitle;

  /// No description provided for @usersDeleteMessage.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\" akan dihapus. Tindakan ini tidak dapat dibatalkan.'**
  String usersDeleteMessage(String name);

  /// No description provided for @usersMustChangePassword.
  ///
  /// In id, this message translates to:
  /// **'Harus mengganti kata sandi'**
  String get usersMustChangePassword;

  /// No description provided for @usersSelfBadge.
  ///
  /// In id, this message translates to:
  /// **'Anda'**
  String get usersSelfBadge;

  /// No description provided for @usersTeamValue.
  ///
  /// In id, this message translates to:
  /// **'Tim: {team}'**
  String usersTeamValue(String team);

  /// No description provided for @usersLineValue.
  ///
  /// In id, this message translates to:
  /// **'Line: {line}'**
  String usersLineValue(String line);

  /// No description provided for @usersCreated.
  ///
  /// In id, this message translates to:
  /// **'Pengguna dibuat.'**
  String get usersCreated;

  /// No description provided for @usersReactivateTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan kembali pengguna'**
  String get usersReactivateTitle;

  /// No description provided for @usersReactivateMessage.
  ///
  /// In id, this message translates to:
  /// **'Pilih tim untuk \"{name}\" karena akun ini belum memiliki tim.'**
  String usersReactivateMessage(String name);

  /// No description provided for @usersDeactivateAction.
  ///
  /// In id, this message translates to:
  /// **'Nonaktifkan'**
  String get usersDeactivateAction;

  /// No description provided for @usersDeleteAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get usersDeleteAction;

  /// No description provided for @usersReactivateAction.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan kembali'**
  String get usersReactivateAction;

  /// No description provided for @sessionsCreateTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat Sesi Inspeksi'**
  String get sessionsCreateTitle;

  /// No description provided for @sessionsDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Sesi'**
  String get sessionsDateLabel;

  /// No description provided for @sessionsDateRequired.
  ///
  /// In id, this message translates to:
  /// **'Tanggal sesi wajib diisi.'**
  String get sessionsDateRequired;

  /// No description provided for @sessionsTeamLabel.
  ///
  /// In id, this message translates to:
  /// **'Tim'**
  String get sessionsTeamLabel;

  /// No description provided for @sessionsSelectTeam.
  ///
  /// In id, this message translates to:
  /// **'Pilih tim'**
  String get sessionsSelectTeam;

  /// No description provided for @sessionsTeamRequired.
  ///
  /// In id, this message translates to:
  /// **'Tim wajib dipilih.'**
  String get sessionsTeamRequired;

  /// No description provided for @sessionsPartTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tipe Part'**
  String get sessionsPartTypeLabel;

  /// No description provided for @sessionsDetailPartTypes.
  ///
  /// In id, this message translates to:
  /// **'Daftar tipe part'**
  String get sessionsDetailPartTypes;

  /// No description provided for @sessionsPartTypeRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu tipe part.'**
  String get sessionsPartTypeRequired;

  /// No description provided for @sessionsPartTypeHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih satu atau beberapa tipe part. Sampel dari semua tipe terpilih tersedia dalam sesi yang sama.'**
  String get sessionsPartTypeHint;

  /// No description provided for @sessionsSampleRequired.
  ///
  /// In id, this message translates to:
  /// **'Minimal satu sampel wajib dipilih.'**
  String get sessionsSampleRequired;

  /// No description provided for @sessionsPrimarySampleRequired.
  ///
  /// In id, this message translates to:
  /// **'Minimal satu sampel dari tipe part asal sesi harus tetap dipilih.'**
  String get sessionsPrimarySampleRequired;

  /// No description provided for @sessionsNoActiveInspectors.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada inspektur aktif di tim ini.'**
  String get sessionsNoActiveInspectors;

  /// No description provided for @sessionsParticipantRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu inspektur.'**
  String get sessionsParticipantRequired;

  /// No description provided for @sessionsResponseTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Batas waktu respons ({seconds} detik)'**
  String sessionsResponseTimeLabel(int seconds);

  /// No description provided for @sessionsSampleCount.
  ///
  /// In id, this message translates to:
  /// **'{count} sampel tersedia'**
  String sessionsSampleCount(int count);

  /// No description provided for @sessionsSampleOrderHint.
  ///
  /// In id, this message translates to:
  /// **'Urutan inspeksi mengikuti urutan pemilihan sampel.'**
  String get sessionsSampleOrderHint;

  /// No description provided for @sessionsSampleSearchLabel.
  ///
  /// In id, this message translates to:
  /// **'Cari sampel'**
  String get sessionsSampleSearchLabel;

  /// No description provided for @sessionsSampleSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kode sampel'**
  String get sessionsSampleSearchHint;

  /// No description provided for @sessionsInspectorSearchLabel.
  ///
  /// In id, this message translates to:
  /// **'Cari inspektur'**
  String get sessionsInspectorSearchLabel;

  /// No description provided for @sessionsInspectorSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama atau TT ID'**
  String get sessionsInspectorSearchHint;

  /// No description provided for @sessionsParticipantsLabel.
  ///
  /// In id, this message translates to:
  /// **'{count} inspektur dipilih'**
  String sessionsParticipantsLabel(int count);

  /// No description provided for @sessionsNoSamples.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada sampel tersedia. Tambahkan sampel di Master Data terlebih dahulu.'**
  String get sessionsNoSamples;

  /// No description provided for @sessionsCreating.
  ///
  /// In id, this message translates to:
  /// **'Membuat sesi...'**
  String get sessionsCreating;

  /// No description provided for @sessionsNoReferenceData.
  ///
  /// In id, this message translates to:
  /// **'Data referensi (tim, part type, inspektur) belum lengkap. Isi master data terlebih dahulu.'**
  String get sessionsNoReferenceData;

  /// No description provided for @sessionsCreateAction.
  ///
  /// In id, this message translates to:
  /// **'Buat sesi baru'**
  String get sessionsCreateAction;

  /// No description provided for @sessionsCreateDescription.
  ///
  /// In id, this message translates to:
  /// **'Siap membuat sesi inspeksi. Isi master data terlebih dahulu (tim, part type, sampel, dan inspektur).'**
  String get sessionsCreateDescription;

  /// No description provided for @sessionsEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah draf sesi'**
  String get sessionsEditTitle;

  /// No description provided for @sessionsImmutableHint.
  ///
  /// In id, this message translates to:
  /// **'Tim tidak dapat diubah. Tipe part asal sesi tetap disertakan; tipe part lain dapat ditambah atau dihapus lewat sampel.'**
  String get sessionsImmutableHint;

  /// No description provided for @sessionsDetailEditAction.
  ///
  /// In id, this message translates to:
  /// **'Ubah sesi'**
  String get sessionsDetailEditAction;

  /// No description provided for @sessionsDetailEditSuccess.
  ///
  /// In id, this message translates to:
  /// **'Draf sesi diperbarui.'**
  String get sessionsDetailEditSuccess;

  /// No description provided for @sessionsDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail sesi'**
  String get sessionsDetailTitle;

  /// No description provided for @sessionsDetailDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get sessionsDetailDate;

  /// No description provided for @sessionsDetailTimeLimit.
  ///
  /// In id, this message translates to:
  /// **'Batas waktu'**
  String get sessionsDetailTimeLimit;

  /// No description provided for @sessionsDetailSeconds.
  ///
  /// In id, this message translates to:
  /// **'{seconds} detik'**
  String sessionsDetailSeconds(int seconds);

  /// No description provided for @sessionsDetailSamples.
  ///
  /// In id, this message translates to:
  /// **'{count} sampel'**
  String sessionsDetailSamples(int count);

  /// No description provided for @sessionsDetailParticipants.
  ///
  /// In id, this message translates to:
  /// **'{count} peserta'**
  String sessionsDetailParticipants(int count);

  /// No description provided for @sessionsDetailAnswerKey.
  ///
  /// In id, this message translates to:
  /// **'Kunci jawaban'**
  String get sessionsDetailAnswerKey;

  /// No description provided for @sessionsDetailComplete.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get sessionsDetailComplete;

  /// No description provided for @sessionsDetailInProgress.
  ///
  /// In id, this message translates to:
  /// **'Sedang berjalan'**
  String get sessionsDetailInProgress;

  /// No description provided for @sessionsDetailNoSamples.
  ///
  /// In id, this message translates to:
  /// **'Belum ada sampel.'**
  String get sessionsDetailNoSamples;

  /// No description provided for @sessionsDetailNoParticipants.
  ///
  /// In id, this message translates to:
  /// **'Belum ada peserta.'**
  String get sessionsDetailNoParticipants;

  /// No description provided for @sessionsDetailNotFound.
  ///
  /// In id, this message translates to:
  /// **'Sesi tidak ditemukan.'**
  String get sessionsDetailNotFound;

  /// No description provided for @sessionsDetailStartAction.
  ///
  /// In id, this message translates to:
  /// **'Mulai sesi'**
  String get sessionsDetailStartAction;

  /// No description provided for @sessionsDetailStartTitle.
  ///
  /// In id, this message translates to:
  /// **'Mulai sesi ini?'**
  String get sessionsDetailStartTitle;

  /// No description provided for @sessionsDetailStartMessage.
  ///
  /// In id, this message translates to:
  /// **'Setelah dimulai, sampel, peserta, dan batas waktu tidak dapat diubah.'**
  String get sessionsDetailStartMessage;

  /// No description provided for @sessionsDetailStartSuccess.
  ///
  /// In id, this message translates to:
  /// **'Sesi dimulai.'**
  String get sessionsDetailStartSuccess;

  /// No description provided for @sessionsDetailDeleteAction.
  ///
  /// In id, this message translates to:
  /// **'Hapus sesi'**
  String get sessionsDetailDeleteAction;

  /// No description provided for @sessionsDetailDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus sesi ini?'**
  String get sessionsDetailDeleteTitle;

  /// No description provided for @sessionsDetailDeleteMessage.
  ///
  /// In id, this message translates to:
  /// **'Draf sesi akan dihapus permanen.'**
  String get sessionsDetailDeleteMessage;

  /// No description provided for @outcomeAnswered.
  ///
  /// In id, this message translates to:
  /// **'Dijawab'**
  String get outcomeAnswered;

  /// No description provided for @outcomeTimedOut.
  ///
  /// In id, this message translates to:
  /// **'Waktu habis'**
  String get outcomeTimedOut;

  /// No description provided for @outcomeUnknown.
  ///
  /// In id, this message translates to:
  /// **'Hasil belum dikenali'**
  String get outcomeUnknown;

  /// No description provided for @resultsPageTitle.
  ///
  /// In id, this message translates to:
  /// **'Hasil inspeksi'**
  String get resultsPageTitle;

  /// No description provided for @resultsOpenAction.
  ///
  /// In id, this message translates to:
  /// **'Lihat hasil'**
  String get resultsOpenAction;

  /// No description provided for @resultsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada hasil tersimpan. Sesi draf atau sesi yang belum dimulai tidak memiliki hasil.'**
  String get resultsEmpty;

  /// No description provided for @resultsNoResults.
  ///
  /// In id, this message translates to:
  /// **'Peserta ini belum menyimpan hasil.'**
  String get resultsNoResults;

  /// No description provided for @resultsStoredCount.
  ///
  /// In id, this message translates to:
  /// **'{count} hasil tersimpan'**
  String resultsStoredCount(int count);

  /// No description provided for @resultsTimedOutCount.
  ///
  /// In id, this message translates to:
  /// **'{count} waktu habis'**
  String resultsTimedOutCount(int count);

  /// No description provided for @resultsVerdict.
  ///
  /// In id, this message translates to:
  /// **'Keputusan'**
  String get resultsVerdict;

  /// No description provided for @resultsResponseTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu respons'**
  String get resultsResponseTime;

  /// No description provided for @resultsAnsweredAt.
  ///
  /// In id, this message translates to:
  /// **'Waktu jawab'**
  String get resultsAnsweredAt;

  /// No description provided for @resultsResponseTimeValue.
  ///
  /// In id, this message translates to:
  /// **'{seconds} detik'**
  String resultsResponseTimeValue(String seconds);

  /// No description provided for @inspectionRunTitle.
  ///
  /// In id, this message translates to:
  /// **'Inspeksi'**
  String get inspectionRunTitle;

  /// No description provided for @inspectionRunPreparing.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan inspeksi...'**
  String get inspectionRunPreparing;

  /// No description provided for @inspectionRunLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Inspeksi tidak dapat dimuat'**
  String get inspectionRunLoadFailed;

  /// No description provided for @inspectionRunProgress.
  ///
  /// In id, this message translates to:
  /// **'{answered} dari {total} sampel dijawab'**
  String inspectionRunProgress(int answered, int total);

  /// No description provided for @inspectionRunSamplePosition.
  ///
  /// In id, this message translates to:
  /// **'Sampel {position} dari {total}'**
  String inspectionRunSamplePosition(int position, int total);

  /// No description provided for @inspectionRunSamplePositionOnly.
  ///
  /// In id, this message translates to:
  /// **'Sampel {position}'**
  String inspectionRunSamplePositionOnly(int position);

  /// No description provided for @inspectionRunElapsed.
  ///
  /// In id, this message translates to:
  /// **'Waktu respons {seconds} detik'**
  String inspectionRunElapsed(String seconds);

  /// No description provided for @inspectionRunRemaining.
  ///
  /// In id, this message translates to:
  /// **'Sisa waktu {seconds} detik'**
  String inspectionRunRemaining(String seconds);

  /// No description provided for @inspectionRunAnswerPrompt.
  ///
  /// In id, this message translates to:
  /// **'Tentukan hasil inspeksi sampel ini.'**
  String get inspectionRunAnswerPrompt;

  /// No description provided for @inspectionRunTimeLimitNote.
  ///
  /// In id, this message translates to:
  /// **'Saat batas waktu tercapai, sampel otomatis dicatat sebagai waktu habis.'**
  String get inspectionRunTimeLimitNote;

  /// No description provided for @inspectionRunSaving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan jawaban...'**
  String get inspectionRunSaving;

  /// No description provided for @inspectionRunSubmitFailed.
  ///
  /// In id, this message translates to:
  /// **'Jawaban belum tersimpan. Kirim ulang jawaban yang sama atau muat ulang sampel.'**
  String get inspectionRunSubmitFailed;

  /// No description provided for @inspectionRunRetrySubmit.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang'**
  String get inspectionRunRetrySubmit;

  /// No description provided for @inspectionRunReload.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang sampel'**
  String get inspectionRunReload;

  /// No description provided for @inspectionRunFinishedTitle.
  ///
  /// In id, this message translates to:
  /// **'Inspeksi selesai'**
  String get inspectionRunFinishedTitle;

  /// No description provided for @inspectionRunFinishedMessage.
  ///
  /// In id, this message translates to:
  /// **'Semua sampel sudah dijawab dan tersimpan.'**
  String get inspectionRunFinishedMessage;

  /// No description provided for @inspectionRunClosedTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada sampel berikutnya'**
  String get inspectionRunClosedTitle;

  /// No description provided for @inspectionRunClosedMessage.
  ///
  /// In id, this message translates to:
  /// **'Sesi sudah selesai atau ditutup. Sampel baru tidak dapat dijawab.'**
  String get inspectionRunClosedMessage;

  /// No description provided for @inspectionRunOpenResults.
  ///
  /// In id, this message translates to:
  /// **'Lihat hasil saya'**
  String get inspectionRunOpenResults;

  /// No description provided for @inspectionRunStartAction.
  ///
  /// In id, this message translates to:
  /// **'Mulai inspeksi'**
  String get inspectionRunStartAction;

  /// No description provided for @sessionsDetailDeleteSuccess.
  ///
  /// In id, this message translates to:
  /// **'Sesi dihapus.'**
  String get sessionsDetailDeleteSuccess;

  /// No description provided for @usersImportAction.
  ///
  /// In id, this message translates to:
  /// **'Impor pengguna'**
  String get usersImportAction;

  /// No description provided for @usersImportTitle.
  ///
  /// In id, this message translates to:
  /// **'Impor pengguna'**
  String get usersImportTitle;

  /// No description provided for @usersImportSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih berkas CSV atau XLSX untuk meninjau perubahan sebelum diterapkan.'**
  String get usersImportSubtitle;

  /// No description provided for @usersImportTemplateTitle.
  ///
  /// In id, this message translates to:
  /// **'Unduh templat'**
  String get usersImportTemplateTitle;

  /// No description provided for @usersImportTemplateSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Unduh templat kosong, lalu isi dengan data pengguna.'**
  String get usersImportTemplateSubtitle;

  /// No description provided for @usersImportTemplateFormatXlsx.
  ///
  /// In id, this message translates to:
  /// **'Excel (.xlsx)'**
  String get usersImportTemplateFormatXlsx;

  /// No description provided for @usersImportTemplateFormatCsv.
  ///
  /// In id, this message translates to:
  /// **'CSV (.csv)'**
  String get usersImportTemplateFormatCsv;

  /// No description provided for @usersImportTemplateDownload.
  ///
  /// In id, this message translates to:
  /// **'Unduh templat'**
  String get usersImportTemplateDownload;

  /// No description provided for @usersImportTemplateLoading.
  ///
  /// In id, this message translates to:
  /// **'Mengunduh templat...'**
  String get usersImportTemplateLoading;

  /// No description provided for @usersImportTemplateOpened.
  ///
  /// In id, this message translates to:
  /// **'Templat dibuka: {fileName}'**
  String usersImportTemplateOpened(String fileName);

  /// No description provided for @usersImportPickFile.
  ///
  /// In id, this message translates to:
  /// **'Pilih berkas'**
  String get usersImportPickFile;

  /// No description provided for @usersImportSelectedFile.
  ///
  /// In id, this message translates to:
  /// **'Berkas: {fileName}'**
  String usersImportSelectedFile(String fileName);

  /// No description provided for @usersImportPreviewAction.
  ///
  /// In id, this message translates to:
  /// **'Tinjau'**
  String get usersImportPreviewAction;

  /// No description provided for @usersImportPreviewLoading.
  ///
  /// In id, this message translates to:
  /// **'Membuat tinjauan...'**
  String get usersImportPreviewLoading;

  /// No description provided for @usersImportPreviewTitle.
  ///
  /// In id, this message translates to:
  /// **'Tinjauan impor'**
  String get usersImportPreviewTitle;

  /// No description provided for @usersImportExpiresAt.
  ///
  /// In id, this message translates to:
  /// **'Berlaku sampai {time}'**
  String usersImportExpiresAt(String time);

  /// No description provided for @usersImportCounts.
  ///
  /// In id, this message translates to:
  /// **'Buat {create}, perbarui {update}, lewati {skip}'**
  String usersImportCounts(int create, int update, int skip);

  /// No description provided for @usersImportRow.
  ///
  /// In id, this message translates to:
  /// **'Baris {row}'**
  String usersImportRow(int row);

  /// No description provided for @usersImportActionCreate.
  ///
  /// In id, this message translates to:
  /// **'Buat'**
  String get usersImportActionCreate;

  /// No description provided for @usersImportActionUpdate.
  ///
  /// In id, this message translates to:
  /// **'Perbarui'**
  String get usersImportActionUpdate;

  /// No description provided for @usersImportActionSkip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get usersImportActionSkip;

  /// No description provided for @usersImportActionCreated.
  ///
  /// In id, this message translates to:
  /// **'Dibuat'**
  String get usersImportActionCreated;

  /// No description provided for @usersImportActionUpdated.
  ///
  /// In id, this message translates to:
  /// **'Diperbarui'**
  String get usersImportActionUpdated;

  /// No description provided for @usersImportActionReset.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi diatur ulang'**
  String get usersImportActionReset;

  /// No description provided for @usersImportActionSkipped.
  ///
  /// In id, this message translates to:
  /// **'Dilewati'**
  String get usersImportActionSkipped;

  /// No description provided for @usersImportConfirm.
  ///
  /// In id, this message translates to:
  /// **'Terapkan impor'**
  String get usersImportConfirm;

  /// No description provided for @usersImportConfirming.
  ///
  /// In id, this message translates to:
  /// **'Menerapkan impor...'**
  String get usersImportConfirming;

  /// No description provided for @usersImportConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hasil impor'**
  String get usersImportConfirmTitle;

  /// No description provided for @usersImportConfirmCounts.
  ///
  /// In id, this message translates to:
  /// **'Dibuat {created}, diperbarui {updated}, diatur ulang {reset}, dilewati {skipped}'**
  String usersImportConfirmCounts(
    int created,
    int updated,
    int reset,
    int skipped,
  );

  /// No description provided for @usersImportTemporaryPassword.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi sementara: {password}'**
  String usersImportTemporaryPassword(String password);

  /// No description provided for @usersImportCopyPassword.
  ///
  /// In id, this message translates to:
  /// **'Salin kata sandi'**
  String get usersImportCopyPassword;

  /// No description provided for @usersImportPasswordNotice.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi sementara hanya ditampilkan sekali. Salin sekarang.'**
  String get usersImportPasswordNotice;

  /// No description provided for @usersImportClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get usersImportClose;

  /// No description provided for @usersImportInvalidFile.
  ///
  /// In id, this message translates to:
  /// **'Pilih berkas CSV atau XLSX.'**
  String get usersImportInvalidFile;

  /// No description provided for @usersImportSuccess.
  ///
  /// In id, this message translates to:
  /// **'Impor diterapkan.'**
  String get usersImportSuccess;

  /// No description provided for @usersImportIssueEmployeeCodeRequired.
  ///
  /// In id, this message translates to:
  /// **'Kode karyawan wajib diisi.'**
  String get usersImportIssueEmployeeCodeRequired;

  /// No description provided for @usersImportIssueEmployeeCodeTooLong.
  ///
  /// In id, this message translates to:
  /// **'Kode karyawan terlalu panjang.'**
  String get usersImportIssueEmployeeCodeTooLong;

  /// No description provided for @usersImportIssueNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi.'**
  String get usersImportIssueNameRequired;

  /// No description provided for @usersImportIssueNameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama terlalu panjang.'**
  String get usersImportIssueNameTooLong;

  /// No description provided for @usersImportIssueResetPasswordInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nilai atur ulang kata sandi tidak valid.'**
  String get usersImportIssueResetPasswordInvalid;

  /// No description provided for @usersImportIssueTeamNotFound.
  ///
  /// In id, this message translates to:
  /// **'Tim tidak ditemukan.'**
  String get usersImportIssueTeamNotFound;

  /// No description provided for @usersImportIssueTeamNameAmbiguous.
  ///
  /// In id, this message translates to:
  /// **'Nama tim tidak unik.'**
  String get usersImportIssueTeamNameAmbiguous;

  /// No description provided for @usersImportIssueLineNotFound.
  ///
  /// In id, this message translates to:
  /// **'Line tidak ditemukan.'**
  String get usersImportIssueLineNotFound;

  /// No description provided for @usersImportIssueDuplicateInFile.
  ///
  /// In id, this message translates to:
  /// **'Kode karyawan duplikat dalam berkas.'**
  String get usersImportIssueDuplicateInFile;

  /// No description provided for @usersImportIssueEmployeeCodeDeleted.
  ///
  /// In id, this message translates to:
  /// **'Kode karyawan tidak dapat dipakai kembali.'**
  String get usersImportIssueEmployeeCodeDeleted;

  /// No description provided for @reportExportAction.
  ///
  /// In id, this message translates to:
  /// **'Ekspor evaluasi'**
  String get reportExportAction;

  /// No description provided for @reportExportTitle.
  ///
  /// In id, this message translates to:
  /// **'Ekspor evaluasi'**
  String get reportExportTitle;

  /// No description provided for @reportExportFormatLabel.
  ///
  /// In id, this message translates to:
  /// **'Format'**
  String get reportExportFormatLabel;

  /// No description provided for @reportExportFormatXlsx.
  ///
  /// In id, this message translates to:
  /// **'XLSX'**
  String get reportExportFormatXlsx;

  /// No description provided for @reportExportFormatCsv.
  ///
  /// In id, this message translates to:
  /// **'CSV'**
  String get reportExportFormatCsv;

  /// No description provided for @reportExportQueue.
  ///
  /// In id, this message translates to:
  /// **'Buat berkas'**
  String get reportExportQueue;

  /// No description provided for @reportExportQueueing.
  ///
  /// In id, this message translates to:
  /// **'Membuat berkas...'**
  String get reportExportQueueing;

  /// No description provided for @reportExportQueued.
  ///
  /// In id, this message translates to:
  /// **'Berkas sedang dibuat.'**
  String get reportExportQueued;

  /// No description provided for @reportExportStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get reportExportStatusPending;

  /// No description provided for @reportExportStatusProcessing.
  ///
  /// In id, this message translates to:
  /// **'Memproses'**
  String get reportExportStatusProcessing;

  /// No description provided for @reportExportStatusCompleted.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get reportExportStatusCompleted;

  /// No description provided for @reportExportStatusFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal'**
  String get reportExportStatusFailed;

  /// No description provided for @reportExportFileName.
  ///
  /// In id, this message translates to:
  /// **'Nama berkas: {fileName}'**
  String reportExportFileName(String fileName);

  /// No description provided for @reportExportOpen.
  ///
  /// In id, this message translates to:
  /// **'Buka berkas'**
  String get reportExportOpen;

  /// No description provided for @reportExportRefresh.
  ///
  /// In id, this message translates to:
  /// **'Perbarui status'**
  String get reportExportRefresh;

  /// No description provided for @reportExportUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Berkas belum tersedia.'**
  String get reportExportUnavailable;

  /// No description provided for @reportExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Ekspor gagal. Coba lagi.'**
  String get reportExportFailed;

  /// No description provided for @reportExportUnknownStatus.
  ///
  /// In id, this message translates to:
  /// **'Status tidak diketahui'**
  String get reportExportUnknownStatus;

  /// No description provided for @reportExportPollingStopped.
  ///
  /// In id, this message translates to:
  /// **'Pemeriksaan status dihentikan setelah batas polling. Gunakan \"Perbarui status\" untuk mencoba lagi.'**
  String get reportExportPollingStopped;

  /// No description provided for @agreementJudgement.
  ///
  /// In id, this message translates to:
  /// **'Penilaian'**
  String get agreementJudgement;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
