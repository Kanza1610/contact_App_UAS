// utils/constants.dart

import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Contact App';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Aplikasi Manajemen Kontak dengan CRUD';
  static const String loginSubtitle = 'Silakan login untuk melanjutkan';

  // Colors
  static const Color primaryColor = Color(0xFF2196F3); // Blue
  static const Color secondaryColor = Color(0xFF4CAF50); // Green
  static const Color accentColor = Color(0xFFFF9800); // Orange
  static const Color dangerColor = Color(0xFFF44336); // Red
  static const Color warningColor = Color(0xFFFFC107); // Amber
  static const Color successColor = Color(0xFF4CAF50); // Green
  static const Color infoColor = Color(0xFF2196F3); // Blue
  static const Color darkColor = Color(0xFF333333);
  static const Color lightColor = Color(0xFFF5F5F5);
  static const Color greyColor = Color(0xFF9E9E9E);

  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF1976D2),
    Color(0xFF2196F3),
    Color(0xFF64B5F6),
  ];

  // Text Colors
  static const Color textPrimary = Color(0xFF333333);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFF999999);
  static const Color textWhite = Colors.white;

  // Background Colors
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundCard = Colors.white;

  // Validation Messages
  static const String nameRequired = 'Nama tidak boleh kosong';
  static const String nameMinLength = 'Nama minimal 2 karakter';
  static const String phoneRequired = 'Nomor telepon tidak boleh kosong';
  static const String phoneMinLength = 'Nomor telepon minimal 10 digit';
  static const String phoneInvalid = 'Format nomor telepon tidak valid';
  static const String emailRequired = 'Email tidak boleh kosong';
  static const String emailInvalid = 'Format email tidak valid';
  static const String whatsappMinLength = 'Nomor WhatsApp minimal 10 digit';

  // Login Messages
  static const String usernameRequired = 'Username tidak boleh kosong';
  static const String usernameMinLength = 'Username minimal 3 karakter';
  static const String passwordRequired = 'Password tidak boleh kosong';
  static const String passwordMinLength = 'Password minimal 5 karakter';
  static const String loginFailed = 'Username atau password salah';
  static const String loginSuccess = 'Login berhasil';

  // Contact Messages
  static const String contactAdded = 'Kontak berhasil ditambahkan';
  static const String contactUpdated = 'Kontak berhasil diperbarui';
  static const String contactDeleted = 'Kontak berhasil dihapus';
  static const String copySuccess = 'berhasil disalin ke clipboard';

  // Dialog Titles
  static const String confirmDelete = 'Konfirmasi Hapus';
  static const String confirmLogout = 'Konfirmasi Logout';
  static const String discardChanges = 'Buang Perubahan';
  static const String aboutApp = 'Tentang Aplikasi';

  // Button Text
  static const String save = 'Simpan';
  static const String update = 'Update';
  static const String delete = 'Hapus';
  static const String cancel = 'Batal';
  static const String logout = 'Logout';
  static const String login = 'Login';
  static const String addContact = 'Tambah Kontak';
  static const String editContact = 'Edit Kontak';
  static const String deleteContact = 'Hapus Kontak';
  static const String exit = 'Keluar';

  // Tab/Section Titles
  static const String mainMenu = 'Menu Utama';
  static const String contactList = 'Daftar Kontak';
  static const String contactInfo = 'Informasi Kontak';
  static const String quickActions = 'Aksi Cepat';
  static const String additionalInfo = 'Informasi Tambahan';

  // Menu Items
  static const String viewContacts = 'Lihat Kontak';
  static const String addNewContact = 'Kontak Baru';
  static const String about = 'Tentang';
  static const String settings = 'Pengaturan';

  // Placeholders
  static const String searchHint = 'Cari nama, nomor, atau email...';
  static const String nameHint = 'Masukkan nama lengkap';
  static const String phoneHint = '08xxxxxxxxxx';
  static const String whatsappHint = '08xxxxxxxxxx (opsional)';
  static const String emailHint = 'nama@email.com';
  static const String addressHint = 'Masukkan alamat lengkap';
  static const String notesHint = 'Tambahkan catatan';
  static const String usernameHint = 'Masukkan username';
  static const String passwordHint = 'Masukkan password';

  // Default Values
  static const String defaultUsername = 'admin';
  static const String defaultPassword = 'admin123';
  static const String defaultFullName = 'Administrator';
  static const String featureInDevelopment = 'Fitur dalam pengembangan';
  static const String noContactsYet = 'Belum ada kontak';
  static const String noContactsFound = 'Kontak tidak ditemukan';
  static const String addFirstContactHint =
      'Tekan tombol + untuk menambah kontak baru';
  static const String tryDifferentKeyword = 'Coba kata kunci lain';

  // App Features List
  static const List<String> appFeatures = [
    '✓ CRUD Kontak Lengkap',
    '✓ Login & Autentikasi',
    '✓ Integrasi WhatsApp',
    '✓ Panggilan Telepon',
    '✓ Kirim Email',
    '✓ Pencarian Kontak',
    '✓ Tampilan List & Grid',
    '✓ Copy to Clipboard',
    '✓ Animasi Transisi',
    '✓ Validasi Form',
  ];

  // Database Constants
  static const String dbName = 'contact_app.db';
  static const int dbVersion = 2;

  // Shared Preferences Keys
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyUsername = 'username';
  static const String keyFullName = 'fullName';

  // Animation Durations
  static const Duration animationShort = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationLong = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 3);

  // Icons
  static const IconData iconPerson = Icons.person;
  static const IconData iconPhone = Icons.phone;
  static const IconData iconWhatsApp = Icons.chat;
  static const IconData iconEmail = Icons.email;
  static const IconData iconLocation = Icons.location_on;
  static const IconData iconNote = Icons.note;
  static const IconData iconBusiness = Icons.business;
  static const IconData iconContact = Icons.contacts;
  static const IconData iconAdd = Icons.person_add;
  static const IconData iconEdit = Icons.edit;
  static const IconData iconDelete = Icons.delete;
  static const IconData iconSearch = Icons.search;
  static const IconData iconRefresh = Icons.refresh;
  static const IconData iconLogout = Icons.logout;
  static const IconData iconInfo = Icons.info;
  static const IconData iconSettings = Icons.settings;
  static const IconData iconCopy = Icons.content_copy;

  // WhatsApp Constants
  static const String whatsappBaseUrl = 'https://wa.me/';
  static const String whatsappScheme = 'whatsapp://send?phone=';
  static const String phoneScheme = 'tel:';
  static const String emailScheme = 'mailto:';
  static const String defaultCountryCode = '62';

  // Image/Asset Paths
  static const String placeholderAvatar =
      'assets/images/avatar_placeholder.png';

  // API Endpoints (jika menggunakan API)
  // static const String baseUrl = 'https://api.example.com';
  // static const String loginEndpoint = '/auth/login';
  // static const String contactsEndpoint = '/contacts';
}

// Extension untuk memudahkan penggunaan constants
extension AppColors on Color {
  Color get withAlpha15 => withValues(alpha: 0.15);
  Color get withAlpha20 => withValues(alpha: 0.20);
  Color get withAlpha30 => withValues(alpha: 0.30);
  Color get withAlpha50 => withValues(alpha: 0.50);
  Color get withAlpha70 => withValues(alpha: 0.70);
  Color get withAlpha80 => withValues(alpha: 0.80);
  Color get withAlpha90 => withValues(alpha: 0.90);
}

// Text Styles Constants
class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppConstants.textPrimary,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppConstants.textPrimary,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppConstants.textPrimary,
  );

  static const TextStyle heading4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppConstants.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppConstants.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppConstants.textSecondary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppConstants.textLight,
  );

  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppConstants.textLight,
  );

  static const TextStyle error = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppConstants.dangerColor,
  );
}
