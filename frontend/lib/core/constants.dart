class AppConst {
  static const brand = 'Fudtry';
  static const helpPhone = '0812-0000-0000'; // ganti dengan nomor admin
  static const logoAsset = 'assets/images/logo.png';
  static const avatarAsset = 'assets/images/avatar.png';

  /// Alamat API Laravel (akhiri dengan /api, tanpa slash di belakang).
  ///  - HP asli (WiFi/hotspot sama dengan laptop): pakai IP laptop, cek dengan `ipconfig`
  ///      ip laptop: 'http://10.63.238.184:8000/api'
  ///  - HP asli via USB: jalankan `adb reverse tcp:8000 tcp:8000`, lalu 'http://127.0.0.1:8000/api'
  ///  - Emulator Android: 'http://10.0.2.2:8000/api'
  static const baseUrl = 'http://127.0.0.1:8000/api';
}
