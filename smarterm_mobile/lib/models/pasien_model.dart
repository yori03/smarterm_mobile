class PasienModel {
  final int?    idPasien;
  final String  noRekamMedis;
  final String  namaPasien;
  final String? tanggalLahir;
  final String? jenisKelamin;
  final String? alamat;
  final String? noTelepon;
  final String? golonganDarah;

  PasienModel({
    this.idPasien,
    required this.noRekamMedis,
    required this.namaPasien,
    this.tanggalLahir,
    this.jenisKelamin,
    this.alamat,
    this.noTelepon,
    this.golonganDarah,
  });

  factory PasienModel.fromJson(Map<String, dynamic> json) => PasienModel(
      idPasien: json['id_pasien'] ?? json['id'],
      noRekamMedis: json['no_rekam_medis'] ?? json['no_rm'] ?? '',
      namaPasien: json['nama_pasien'] ?? json['nama'] ?? '',
      tanggalLahir: json['tanggal_lahir'],
      jenisKelamin: json['jenis_kelamin'],
      alamat: json['alamat'],
      noTelepon: json['no_telepon'] ?? json['telepon'],
      golonganDarah: json['golongan_darah'],
    );
  Map<String, dynamic> toJson() => {
      'no_rekam_medis': noRekamMedis,
      'nama_pasien': namaPasien,
      'tanggal_lahir': tanggalLahir,
      'jenis_kelamin': jenisKelamin == 'Perempuan'
          ? 'P'
          : jenisKelamin == 'Laki-laki'
              ? 'L'
              : jenisKelamin,
      'alamat': alamat,
      'no_telepon': noTelepon,
      'golongan_darah': golonganDarah,
    };
}