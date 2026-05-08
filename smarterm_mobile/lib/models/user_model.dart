class UserModel {
  final String accessToken;
  final String tokenType;
  final String role;
  final String namaLengkap;

  UserModel({
    required this.accessToken,
    required this.tokenType,
    required this.role,
    required this.namaLengkap,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        accessToken: json['access_token'] ?? '',
        tokenType:   json['token_type']   ?? 'bearer',
        role:        json['role']         ?? '',
        namaLengkap: json['nama_lengkap'] ?? '',
      );
}