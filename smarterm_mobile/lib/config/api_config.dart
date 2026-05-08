class ApiConfig {
  // Emulator Android : http://10.0.2.2:8000
  // Device fisik     : http://192.168.x.x:8000  (IP LAN laptop)
  // Production       : https://domain-anda.com
  static const String baseUrl = 'http://192.168.110.29:8000';

  static const String login      = '$baseUrl/login';
  static const String pasien     = '$baseUrl/dokter/pasien';
  static const String cariPasien = '$baseUrl/dokter/cari-pasien';
  static const String transcribe = '$baseUrl/medical/transcribe';
  static const String simpanRm   = '$baseUrl/medical/simpan-rm';
  static const String rekamMedis = '$baseUrl/medical/rekam-medis';

  static Map<String, String> jsonHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  static Map<String, String> authHeaders(String token) => {
    'Authorization': 'Bearer $token',
  };
}