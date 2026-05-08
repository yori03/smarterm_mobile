import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user_model.dart';
import '../utils/token_storage.dart';

class AuthService {
  // PENTING: FastAPI OAuth2PasswordRequestForm → wajib form-urlencoded, BUKAN JSON
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'username': username, 'password': password},
      ).timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final user = UserModel.fromJson(body);
        await TokenStorage.saveLoginData(
          token:    user.accessToken,
          role:     user.role,
          nama:     user.namaLengkap,
          username: username,
        );
        return {'success': true, 'user': user};
      }
      return {
        'success': false,
        'message': body['detail'] ?? 'Login gagal. Periksa username/password.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi jaringan.',
      };
    }
  }

  static Future<void> logout() async => TokenStorage.clear();
}