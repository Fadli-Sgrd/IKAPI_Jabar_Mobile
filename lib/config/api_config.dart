// ============================================================
// KONFIGURASI REST API IKAPI JABAR E-BOOK STORE (VPS)
// ============================================================
// Ganti [baseUrl] dengan domain / IP VPS hosting API Laravel Anda
// setelah backend REST API siap dideploy.
//
// Contoh:
//   static const String baseUrl = 'https://api.ikapijabar.id/api';
//   static const String baseUrl = 'http://103.xxx.xxx.xxx:8000/api';

class ApiConfig {
  /// Alamat VPS REST API (ubah sesuai URL VPS Anda)
  static const String baseUrl = 'https://api-ikapi-jabar.your-vps-domain.com/api';

  /// Jika true dan server VPS belum aktif / tidak terjangkau,
  /// aplikasi otomatis memakai data demo + penyimpanan lokal SQLite
  /// agar seluruh tampilan dan alur belanja e-book tetap berjalan lancar.
  static const bool useDemoFallback = true;

  static const Duration timeout = Duration(seconds: 8);
}
