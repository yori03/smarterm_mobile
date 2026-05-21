import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/pasien_model.dart';
import '../utils/token_storage.dart';

class PasienService {
  static dynamic _safeJsonDecode(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  static String _errorMessage(http.Response r, String fallback) {
    final body = _safeJsonDecode(r.body);
    if (body is Map && body['detail'] != null) return body['detail'].toString();
    if (body is Map && body['message'] != null) return body['message'].toString();
    return '$fallback (${r.statusCode})';
  }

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

      print('GET PASIEN STATUS: ${r.statusCode}');
      print('GET PASIEN BODY: ${r.body}');

      final body = _safeJsonDecode(r.body);

      if (r.statusCode == 200) {
  final dataPasien = body is Map && body['data_pasien'] != null
      ? body['data_pasien']
      : body is Map && body['data'] != null
          ? body['data']
          : body;

  final riwayatBerobat = body is Map && body['riwayat_berobat'] is List
      ? List<Map<String, dynamic>>.from(body['riwayat_berobat'])
      : <Map<String, dynamic>>[];
      print('JUMLAH RIWAYAT: ${riwayatBerobat.length}');
      print('ISI RIWAYAT: $riwayatBerobat');

  final totalKunjungan = body is Map && body['total_kunjungan'] != null
      ? body['total_kunjungan']
      : riwayatBerobat.length;

  if (dataPasien is Map<String, dynamic>) {
    return {
      'success': true,
      'data': PasienModel.fromJson(dataPasien),
      'riwayatBerobat': riwayatBerobat,
      'totalKunjungan': totalKunjungan,
    };
  }

  return {
    'success': false,
    'message': 'Format data pasien tidak valid.',
  };
}

      return {
        'success': false,
        'message': _errorMessage(r, 'Pasien tidak ditemukan.'),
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

      final uri = Uri.parse(ApiConfig.cariPasien).replace(
        queryParameters: {'nama': nama},
      );

      final r = await http.get(
        uri,
        headers: ApiConfig.authHeaders(token),
      ).timeout(const Duration(seconds: 10));

      print('CARI PASIEN STATUS: ${r.statusCode}');
      print('CARI PASIEN BODY: ${r.body}');

      final body = _safeJsonDecode(r.body);

      if (r.statusCode == 200) {
        final data = body is Map && body['data'] != null ? body['data'] : body;

        final list = data is List ? data : [data];

        return {
          'success': true,
          'data': list
              .whereType<Map<String, dynamic>>()
              .map((e) => PasienModel.fromJson(e))
              .toList(),
        };
      }

      return {
        'success': false,
        'message': _errorMessage(r, 'Pencarian gagal.'),
      };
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

      print('TAMBAH PASIEN STATUS: ${r.statusCode}');
      print('TAMBAH PASIEN BODY: ${r.body}');

      final body = _safeJsonDecode(r.body);

      if (r.statusCode == 200 || r.statusCode == 201) {
        return {'success': true, 'data': body};
      }

      return {
        'success': false,
        'message': _errorMessage(r, 'Gagal mendaftarkan pasien.'),
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }
}