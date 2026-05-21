import 'package:flutter/material.dart';
import '../models/pasien_model.dart';
import '../services/pasien_service.dart';
import 'recorder_screen.dart';
import 'detail_rm_screen.dart';

enum PasienScreenMode { cari, tambah }

class PasienScreen extends StatefulWidget {
  final PasienScreenMode mode;
  const PasienScreen({super.key, required this.mode});
  @override
  State<PasienScreen> createState() => _PasienScreenState();
}

class _PasienScreenState extends State<PasienScreen> {
  final _searchCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _noRmCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _tglLahirCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _telpCtrl = TextEditingController();
  String _jenisKelamin = 'Perempuan';
  String _golDarah = '';

  bool _isLoading = false;
  List<PasienModel> _hasilCari = [];
  PasienModel? _pasienDitemukan;
  List<Map<String, dynamic>> _riwayatBerobat = [];
  String? _pesanError;
  String? _pesanSukses;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _noRmCtrl.dispose();
    _namaCtrl.dispose();
    _tglLahirCtrl.dispose();
    _alamatCtrl.dispose();
    _telpCtrl.dispose();
    super.dispose();
  }

  Future<void> _cariByNoRm() async {
    final noRm = _searchCtrl.text.trim();
    if (noRm.isEmpty) return;
    setState(() {
  _isLoading = true;
  _pesanError = null;
  _pasienDitemukan = null;
  _hasilCari = [];
  _riwayatBerobat = [];
});
    final r = await PasienService.getPasienByNoRm(noRm);
    setState(() {
      _isLoading = false;
      if (r['success'] == true) {
        _pasienDitemukan = r['data'];
       _riwayatBerobat = List<Map<String, dynamic>>.from(
  r['riwayatBerobat'] ?? [],
);
      } else {
        _pesanError = r['message'];
      }
    });
  }

  Future<void> _cariByNama() async {
    final nama = _searchCtrl.text.trim();
    if (nama.isEmpty) return;
    setState(() {
      _isLoading = true;
      _pesanError = null;
      _pasienDitemukan = null;
      _hasilCari = [];
    });
    final r = await PasienService.cariPasienByNama(nama);
    setState(() {
      _isLoading = false;
      if (r['success'] == true) {
        _hasilCari = List<PasienModel>.from(r['data'] ?? []);
        if (_hasilCari.isEmpty) {
          _pesanError = 'Pasien "$nama" tidak ditemukan.';
        }
      } else {
        _pesanError = r['message'];
      }
    });
  }

  Future<void> _simpanPasienBaru() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _pesanError = null;
      _pesanSukses = null;
    });
    final r = await PasienService.tambahPasien(PasienModel(
      noRekamMedis: _noRmCtrl.text.trim(),
      namaPasien: _namaCtrl.text.trim(),
      tanggalLahir:
          _tglLahirCtrl.text.trim().isEmpty ? null : _tglLahirCtrl.text.trim(),
      jenisKelamin: _jenisKelamin,
      alamat: _alamatCtrl.text.trim().isEmpty ? null : _alamatCtrl.text.trim(),
      noTelepon: _telpCtrl.text.trim().isEmpty ? null : _telpCtrl.text.trim(),
      golonganDarah: _golDarah.isEmpty ? null : _golDarah,
    ));
    setState(() {
      _isLoading = false;
      if (r['success'] == true) {
        _pesanSukses = 'Pasien berhasil didaftarkan!';
        _noRmCtrl.clear();
        _namaCtrl.clear();
        _tglLahirCtrl.clear();
        _alamatCtrl.clear();
        _telpCtrl.clear();
      } else {
        _pesanError = r['message'];
      }
    });
  }

  Widget _banner(String msg, {bool isError = true}) => Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isError ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color:
                  isError ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0)),
        ),
        child: Row(children: [
          Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
              color:
                  isError ? const Color(0xFFEF4444) : const Color(0xFF16A34A),
              size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text(msg,
                  style: TextStyle(
                      fontSize: 13,
                      color: isError
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF15803D)))),
        ]),
      );
Widget _listRiwayatBerobat() {
  if (_riwayatBerobat.isEmpty) {
    return const SizedBox.shrink();
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 16),

      Text(
        'Riwayat Rekam Medis (${_riwayatBerobat.length})',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),

      const SizedBox(height: 10),

      ..._riwayatBerobat.map((rm) {
        final idRecord = rm['id_record'];
        final waktu = rm['waktu_pemeriksaan'] ?? '-';
        final diagnosa = rm['diagnosa_utama'] ?? '-';
        final status = rm['status_record'] ?? '-';

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.description_rounded),
            title: Text('RM #$idRecord'),
            subtitle: Text(
              '$waktu\nDiagnosa: $diagnosa\nStatus: $status',
            ),
            isThreeLine: true,

            trailing: const Icon(Icons.chevron_right_rounded),

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailRmScreen(
                    idRecord: idRecord,
                  ),
                ),
              );
            },
          ),
        );
      }),
    ],
  );
}
  Widget _kartuPasien(PasienModel p) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.person_rounded,
                    color: Color(0xFF1A56DB), size: 24)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(p.namaPasien,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827))),
                  Text('No RM: ${p.noRekamMedis}',
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF6B7280))),
                ])),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => RecorderScreen(pasienTerpilih: p))),
              icon: const Icon(Icons.mic_rounded, size: 18),
              label: const Text('Buat Rekam Medis'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ]),

      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2342),
        title: Text(widget.mode == PasienScreenMode.cari
            ? 'Cari Pasien'
            : 'Input Pasien Baru'),
      ),
      body: SafeArea(
        child: widget.mode == PasienScreenMode.cari
            ? Column(children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Nama atau No. Rekam Medis...',
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: Color(0xFF9CA3AF)),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFFD1D5DB))),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                          child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _cariByNama,
                        icon: const Icon(Icons.person_search_rounded, size: 18),
                        label: const Text('Cari Nama'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1A56DB),
                          side: const BorderSide(color: Color(0xFF1A56DB)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      )),
                      const SizedBox(width: 10),
                      Expanded(
                          child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _cariByNoRm,
                        icon: const Icon(Icons.badge_rounded, size: 18),
                        label: const Text('Cari No RM'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A56DB),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                      )),
                    ]),
                  ]),
                ),
                Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF1A56DB)))
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(children: [
                              if (_pesanError != null) _banner(_pesanError!),
                              if (_pasienDitemukan != null) ...[
                              _kartuPasien(_pasienDitemukan!),
                              _listRiwayatBerobat(),
                            ],
                              ..._hasilCari.map(_kartuPasien),
                              if (_hasilCari.isEmpty &&
                                  _pasienDitemukan == null &&
                                  _pesanError == null)
                                const Padding(
                                  padding: EdgeInsets.only(top: 60),
                                  child: Column(children: [
                                    Icon(Icons.search_off_rounded,
                                        size: 64, color: Color(0xFFD1D5DB)),
                                    SizedBox(height: 16),
                                    Text('Belum ada pencarian',
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF6B7280))),
                                  ]),
                                ),
                            ]),
                          )),
              ])
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                    key: _formKey,
                    child: Column(children: [
                      if (_pesanError != null) _banner(_pesanError!),
                      if (_pesanSukses != null)
                        _banner(_pesanSukses!, isError: false),
                      // Form fields
                      _formContainer('Data Identitas', [
                        _field('No. Rekam Medis *', _noRmCtrl, 'RM-2024-001',
                            isRequired: true, icon: Icons.badge_rounded),
                        _field('Nama Lengkap Pasien *', _namaCtrl,
                            'Nama sesuai KTP',
                            isRequired: true, icon: Icons.person_rounded),
                      ]),
                      const SizedBox(height: 16),
                      _formContainer('Data Tambahan', [
                        _field('Tanggal Lahir', _tglLahirCtrl, 'YYYY-MM-DD',
                            icon: Icons.cake_rounded,
                            keyboardType: TextInputType.datetime),
                        _dropdown(
                            'Jenis Kelamin',
                            _jenisKelamin,
                            ['Perempuan', 'Laki-laki'],
                            (v) => setState(() => _jenisKelamin = v!)),
                        _dropdown(
                            'Golongan Darah',
                            _golDarah,
                            ['', 'A', 'B', 'AB', 'O'],
                            (v) => setState(() => _golDarah = v!)),
                        _field('No. Telepon', _telpCtrl, '08xxxxxxxxxx',
                            icon: Icons.phone_rounded,
                            keyboardType: TextInputType.phone),
                        _field('Alamat', _alamatCtrl, 'Alamat lengkap',
                            icon: Icons.location_on_rounded, maxLines: 2),
                      ]),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _simpanPasienBaru,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(Colors.white)))
                              : const Icon(Icons.save_rounded, size: 20),
                          label: Text(
                              _isLoading ? 'Menyimpan...' : 'Simpan Pasien'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D9488),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ])),
              ),
      ),
    );
  }

  Widget _formContainer(String title, List<Widget> children) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A2342))),
        const SizedBox(height: 14),
        ...children,
      ]));

  Widget _field(String label, TextEditingController ctrl, String hint,
          {bool isRequired = false,
          IconData? icon,
          TextInputType keyboardType = TextInputType.text,
          int maxLines = 1}) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TextFormField(
            controller: ctrl,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              prefixIcon: icon != null
                  ? Icon(icon, size: 20, color: const Color(0xFF9CA3AF))
                  : null,
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFF1A56DB), width: 1.5)),
              contentPadding: EdgeInsets.symmetric(
                  horizontal: 14, vertical: maxLines > 1 ? 12 : 0),
            ),
            validator: isRequired
                ? (v) => (v == null || v.trim().isEmpty)
                    ? '$label wajib diisi'
                    : null
                : null,
          ));

  Widget _dropdown(String label, String value, List<String> items,
          void Function(String?) onChanged) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: DropdownButtonFormField<String>(
            initialValue: value,
            decoration: InputDecoration(
                labelText: label,
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 0)),
            items: items
                .map((i) => DropdownMenuItem(
                    value: i, child: Text(i.isEmpty ? '- Pilih -' : i)))
                .toList(),
            onChanged: onChanged,
          ));
}
