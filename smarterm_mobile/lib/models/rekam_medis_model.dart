class DataMedisModel {
  String tekananDarah;
  String nadi;
  String suhu;
  String keluhanUtama;
  String riwayatPenyakitSekarang;
  String riwayatPenyakitKeluarga;
  String hpht;
  String hpl;
  String pemeriksaanFisikLengkap;
  String diagnosaUtama;
  String rencanaLayanan;
  String resepObat;
  String edukasiPasien;

  DataMedisModel({
    this.tekananDarah            = '',
    this.nadi                    = '',
    this.suhu                    = '',
    this.keluhanUtama            = '',
    this.riwayatPenyakitSekarang = '',
    this.riwayatPenyakitKeluarga = '',
    this.hpht                    = '',
    this.hpl                     = '',
    this.pemeriksaanFisikLengkap = '',
    this.diagnosaUtama           = '',
    this.rencanaLayanan          = '',
    this.resepObat               = '',
    this.edukasiPasien           = '',
  });

  factory DataMedisModel.fromJson(Map<String, dynamic> json) =>
      DataMedisModel(
        tekananDarah:            json['tekanan_darah']             ?? '',
        nadi:                    json['nadi']                      ?? '',
        suhu:                    json['suhu']                      ?? '',
        keluhanUtama:            json['keluhan_utama']             ?? '',
        riwayatPenyakitSekarang: json['riwayat_penyakit_sekarang'] ?? '',
        riwayatPenyakitKeluarga: json['riwayat_penyakit_keluarga'] ?? '',
        hpht:                    json['hpht']                      ?? '',
        hpl:                     json['hpl']                       ?? '',
        pemeriksaanFisikLengkap: json['pemeriksaan_fisik_lengkap'] ?? '',
        diagnosaUtama:           json['diagnosa_utama']            ?? '',
        rencanaLayanan:          json['rencana_layanan']           ?? '',
        resepObat:               json['resep_obat']                ?? '',
        edukasiPasien:           json['edukasi_pasien']            ?? '',
      );

  Map<String, dynamic> toJson(String noRekamMedis) => {
        'no_rekam_medis':            noRekamMedis,
        'tekanan_darah':             tekananDarah,
        'nadi':                      nadi,
        'suhu':                      suhu,
        'keluhan_utama':             keluhanUtama,
        'riwayat_penyakit_sekarang': riwayatPenyakitSekarang,
        'riwayat_penyakit_keluarga': riwayatPenyakitKeluarga,
        'hpht':                      hpht.isEmpty ? null : hpht,
        'hpl':                       hpl.isEmpty  ? null : hpl,
        'pemeriksaan_fisik_lengkap': pemeriksaanFisikLengkap,
        'diagnosa_utama':            diagnosaUtama,
        'rencana_layanan':           rencanaLayanan,
        'resep_obat':                resepObat,
        'edukasi_pasien':            edukasiPasien,
      };
}

class RekamMedisDetail {
  final int    idRecord;
  final String namaPasien;
  final String noRekamMedis;
  final String dokter;
  final String waktuPemeriksaan;
  final String status;
  final DataMedisModel dataMedis;

  RekamMedisDetail({
    required this.idRecord,
    required this.namaPasien,
    required this.noRekamMedis,
    required this.dokter,
    required this.waktuPemeriksaan,
    required this.status,
    required this.dataMedis,
  });

  factory RekamMedisDetail.fromJson(Map<String, dynamic> json) =>
      RekamMedisDetail(
        idRecord:         json['id_record']         ?? 0,
        namaPasien:       json['pasien']            ?? '',
        noRekamMedis:     json['no_rekam_medis']    ?? '',
        dokter:           json['dokter']            ?? '',
        waktuPemeriksaan: json['waktu_pemeriksaan'] ?? '',
        status:           json['status']            ?? '',
        dataMedis: DataMedisModel.fromJson(
            Map<String, dynamic>.from(json['data_medis'] ?? {})),
      );
}