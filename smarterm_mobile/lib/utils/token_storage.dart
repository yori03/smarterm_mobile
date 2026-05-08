import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _keyToken    = 'jwt_token';
  static const _keyRole     = 'user_role';
  static const _keyNama     = 'user_nama';
  static const _keyUsername = 'user_username';

  static Future<void> saveLoginData({
    required String token,
    required String role,
    required String nama,
    required String username,
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_keyToken,    token);
    await p.setString(_keyRole,     role);
    await p.setString(_keyNama,     nama);
    await p.setString(_keyUsername, username);
  }

  static Future<String?> getToken() async =>
      (await SharedPreferences.getInstance()).getString(_keyToken);

  static Future<String?> getRole() async =>
      (await SharedPreferences.getInstance()).getString(_keyRole);

  static Future<String?> getNama() async =>
      (await SharedPreferences.getInstance()).getString(_keyNama);

  static Future<String?> getUsername() async =>
      (await SharedPreferences.getInstance()).getString(_keyUsername);

  static Future<void> clear() async =>
      (await SharedPreferences.getInstance()).clear();

  static Future<bool> isLoggedIn() async {
    final t = await getToken();
    return t != null && t.isNotEmpty;
  }
}