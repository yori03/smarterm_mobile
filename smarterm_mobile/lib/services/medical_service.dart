import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/rekam_medis_model.dart';
import '../utils/token_storage.dart';

class MedicalService {
  static Future<Map<String, dynamic>> transkripsiAudio(File audioFile) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Token tidak ditemukan.'};
      }

      final request = http.MultipartRequest(
          'POST', Uri.parse(ApiConfig.transcribe));
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
          await http.MultipartFile.fromPath('file', audioFile.path));

      final streamed = await request
          .send()
          .timeout(const Duration(seconds: 120));
      final r    = await http.Response.fromStream(streamed);
      final body = jsonDecode(r.body);

      if (r.statusCode == 200) {
        return {
          'success':   true,
          'transkrip': body['transkrip_asli'] ?? '',
          'dataMedis': DataMedisModel.fromJson(
              Map<String, dynamic>.from(body['data_medis'] ?? {})),
        };
      }
      return {
        'success': false,
        'message': body['detail'] ?? 'Gagal memproses audio dengan AI.',
      };
    } on SocketException {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  static Future<Map<String, dynamic>> simpanRekamMedis({
    required String noRekamMedis,
    required DataMedisModel dataMedis,
  }) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Token tidak ditemukan.'};
      }

      final r = await http.post(
        Uri.parse(ApiConfig.simpanRm),
        headers: ApiConfig.jsonHeaders(token),
        body: jsonEncode(dataMedis.toJson(noRekamMedis)),
      ).timeout(const Duration(seconds: 15));

      final body = jsonDecode(r.body);
      if (r.statusCode == 200) {
        return {
          'success':  true,
          'idRecord': body['id_record'],
          'message':  body['msg'] ?? 'Rekam medis berhasil disimpan!',
        };
      }
      return {
        'success': false,
        'message': body['detail'] ?? 'Gagal menyimpan rekam medis.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> getDetailRekamMedis(int idRecord) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Token tidak ditemukan.'};
      }

      final r = await http.get(
        Uri.parse('${ApiConfig.rekamMedis}/$idRecord'),
        headers: ApiConfig.authHeaders(token),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(r.body);
      if (r.statusCode == 200) {
        return {'success': true, 'data': RekamMedisDetail.fromJson(body)};
      }
      return {'success': false, 'message': body['detail'] ?? 'Data tidak ditemukan.'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }
}