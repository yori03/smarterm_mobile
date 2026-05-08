import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/pasien_model.dart';
import '../utils/token_storage.dart';

class PasienService {
  static Future<Map<String, dynamic>> getPasienByNoRm(String noRm) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Token tidak ditemukan.'};
      }

      final r = await http.get(
        Uri.parse('${ApiConfig.pasien}/$noRm'),
        headers: ApiConfig.authHeaders(token),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(r.body);
      if (r.statusCode == 200) {
        return {'success': true, 'data': PasienModel.fromJson(body)};
      }
      return {
        'success': false,
        'message': body['detail'] ?? 'Pasien tidak ditemukan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> cariPasienByNama(String nama) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Token tidak ditemukan.'};
      }

      final uri = Uri.parse(ApiConfig.cariPasien)
          .replace(queryParameters: {'nama': nama});

      final r = await http
          .get(uri, headers: ApiConfig.authHeaders(token))
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(r.body);
      if (r.statusCode == 200) {
        final list = body is List ? body : [body];
        return {
          'success': true,
          'data': list.map((e) => PasienModel.fromJson(e)).toList(),
        };
      }
      return {'success': false, 'message': body['detail'] ?? 'Pencarian gagal.'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> tambahPasien(PasienModel pasien) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Token tidak ditemukan.'};
      }

      final r = await http.post(
        Uri.parse(ApiConfig.pasien),
        headers: ApiConfig.jsonHeaders(token),
        body: jsonEncode(pasien.toJson()),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(r.body);
      if (r.statusCode == 200 || r.statusCode == 201) {
        return {'success': true, 'data': body};
      }
      return {
        'success': false,
        'message': body['detail'] ?? 'Gagal mendaftarkan pasien.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }
}