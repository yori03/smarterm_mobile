class ApiConfig {
  static const String baseUrl = 'http://192.168.1.5:8000';

  static const String login = '$baseUrl/login';
  static const String pasien = '$baseUrl/dokter/pasien';
  static const String cariPasien = '$baseUrl/dokter/cari-pasien';
  static const String transcribe = '$baseUrl/medical/transcribe';
  static const String simpanRm = '$baseUrl/medical/simpan-rm';
  static const String rekamMedis = '$baseUrl/medical/rekam-medis';

  static Map<String, String> jsonHeaders(String token) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  static Map<String, String> authHeaders(String token) => {
        'Authorization': 'Bearer $token',
      };
}
