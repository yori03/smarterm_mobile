import 'package:flutter/material.dart';
import '../models/rekam_medis_model.dart';
import '../services/medical_service.dart';
import 'dashboard_screen.dart';

class DetailRmScreen extends StatefulWidget {
  final int idRecord;
  const DetailRmScreen({super.key, required this.idRecord});
  @override
  State<DetailRmScreen> createState() => _DetailRmScreenState();
}

class _DetailRmScreenState extends State<DetailRmScreen> {
  bool _isLoading = true;
  String? _errorMsg;
  RekamMedisDetail? _detail;

  @override
  void initState() { super.initState(); _loadDetail(); }

  Future<void> _loadDetail() async {
    setState(() { _isLoading = true; _errorMsg = null; });
    final r = await MedicalService.getDetailRekamMedis(widget.idRecord);
    setState(() {
      _isLoading = false;
      if (r['success'] == true) {
        _detail = r['data'];
      } else {
        _errorMsg = r['message'];
      }
    });
  }

  String _formatWaktu(String raw) {
    if (raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw);
      return '${dt.day}/${dt.month}/${dt.year} '
          '${dt.hour.toString().padLeft(2,'0')}:'
          '${dt.minute.toString().padLeft(2,'0')}';
    } catch (_) { return raw; }
  }

  Widget _field(String label, String value, {bool compact = false}) =>
      Padding(padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11,
              fontWeight: FontWeight.w600, color: Color(0xFF6B7280),
              letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(value.trim().isEmpty ? '—' : value,
              style: TextStyle(fontSize: compact ? 13 : 14,
                  color: value.trim().isEmpty
                      ? const Color(0xFFD1D5DB) : const Color(0xFF111827),
                  height: 1.5)),
        ]));

  Widget _vitalItem(String label, String value, String unit, IconData icon) =>
      Expanded(child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFFFF1F2),
            borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Icon(icon, size: 20, color: const Color(0xFFEF4444)),
          const SizedBox(height: 6),
          Text(value.trim().isEmpty ? '—' : value,
              style: const TextStyle(fontSize: 15,
                  fontWeight: FontWeight.w700, color: Color(0xFF111827)),
              textAlign: TextAlign.center),
          Text(unit, style: const TextStyle(
              fontSize: 10, color: Color(0xFF9CA3AF))),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10,
              color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
        ]),
      ));

  Widget _sectionCard({required String title, required IconData icon,
      required Color color, required List<Widget> children}) =>
      Container(
        decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.07),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14)),
              border: Border(bottom: BorderSide(
                  color: color.withValues(alpha: 0.15))),
            ),
            child: Row(children: [
              Icon(icon, size: 16, color: color), const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 13,
                  fontWeight: FontWeight.w700, color: color)),
            ]),
          ),
          Padding(padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: children)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2342),
        title: Text('RM #${widget.idRecord}'),
        actions: [IconButton(
            onPressed: _loadDetail,
            icon: const Icon(Icons.refresh_rounded, size: 22))],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(
              color: Color(0xFF1A56DB)))
          : _errorMsg != null
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    const Icon(Icons.error_outline_rounded,
                        size: 64, color: Color(0xFFEF4444)),
                    const SizedBox(height: 16),
                    const Text('Gagal memuat data', style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: Color(0xFF111827))),
                    const SizedBox(height: 8),
                    Text(_errorMsg!, textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 14, color: Color(0xFF6B7280))),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _loadDetail,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A56DB),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10))),
                    ),
                  ])))
              : _buildKonten(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
            (r) => false),
        backgroundColor: const Color(0xFF1A56DB),
        icon: const Icon(Icons.home_rounded, color: Colors.white),
        label: const Text('Dashboard',
            style: TextStyle(color: Colors.white,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildKonten() {
    final d = _detail!;
    final m = d.dataMedis;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Banner sukses
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFBBF7D0))),
          child: const Row(children: [
            Icon(Icons.check_circle_rounded,
                color: Color(0xFF16A34A), size: 22),
            SizedBox(width: 10),
            Expanded(child: Text(
                'Rekam medis berhasil disimpan dan tercatat dalam sistem.',
                style: TextStyle(fontSize: 13, color: Color(0xFF15803D),
                    fontWeight: FontWeight.w500))),
          ]),
        ),
        const SizedBox(height: 16),

        // Header card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF0A2342), Color(0xFF1A3A5C)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            Row(children: [
              Container(width: 50, height: 50,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.person_rounded,
                    color: Colors.white, size: 28)),
              const SizedBox(width: 14),
              Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.namaPasien, style: const TextStyle(fontSize: 17,
                    fontWeight: FontWeight.w700, color: Colors.white)),
                Text('No RM: ${d.noRekamMedis}',
                    style: const TextStyle(
                        fontSize: 13, color: Colors.white70)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: d.status == 'selesai'
                      ? const Color(0xFF22C55E).withValues(alpha: 0.2)
                      : const Color(0xFFF59E0B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: d.status == 'selesai'
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFF59E0B),
                      width: 0.5),
                ),
                child: Text(d.status.toUpperCase(),
                    style: TextStyle(fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: d.status == 'selesai'
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFFFCD34D))),
              ),
            ]),
            const SizedBox(height: 14),
            Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
            const SizedBox(height: 14),
            Row(children: [
              _metaItem(Icons.medical_services_rounded, 'Dokter', d.dokter),
              const SizedBox(width: 20),
              _metaItem(Icons.access_time_rounded, 'Waktu',
                  _formatWaktu(d.waktuPemeriksaan)),
              const SizedBox(width: 20),
              _metaItem(Icons.numbers_rounded, 'ID', '#${d.idRecord}'),
            ]),
          ]),
        ),
        const SizedBox(height: 16),

        _sectionCard(title: 'Tanda Vital',
            icon: Icons.monitor_heart_rounded, color: const Color(0xFFEF4444),
            children: [Row(children: [
              _vitalItem('Tekanan Darah', m.tekananDarah, 'mmHg',
                  Icons.speed_rounded),
              const SizedBox(width: 8),
              _vitalItem('Nadi', m.nadi, 'x/mnt', Icons.favorite_rounded),
              const SizedBox(width: 8),
              _vitalItem('Suhu', m.suhu, '°C', Icons.thermostat_rounded),
            ])]),
        const SizedBox(height: 14),

        _sectionCard(title: 'Anamnesis',
            icon: Icons.notes_rounded, color: const Color(0xFF1A56DB),
            children: [
              _field('Keluhan Utama', m.keluhanUtama),
              _field('Riwayat Penyakit Sekarang', m.riwayatPenyakitSekarang),
              _field('Riwayat Penyakit Keluarga', m.riwayatPenyakitKeluarga),
            ]),
        const SizedBox(height: 14),

        if (m.hpht.isNotEmpty || m.hpl.isNotEmpty) ...[
          _sectionCard(title: 'Data Kebidanan',
              icon: Icons.pregnant_woman_rounded,
              color: const Color(0xFFEC4899),
              children: [Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _field('HPHT', m.hpht, compact: true)),
                  const SizedBox(width: 16),
                  Expanded(child: _field('HPL', m.hpl, compact: true)),
                ])]),
          const SizedBox(height: 14),
        ],

        _sectionCard(title: 'Pemeriksaan Fisik',
            icon: Icons.health_and_safety_rounded,
            color: const Color(0xFF0D9488),
            children: [_field('Pemeriksaan Fisik Lengkap',
                m.pemeriksaanFisikLengkap)]),
        const SizedBox(height: 14),

        _sectionCard(title: 'Diagnosa',
            icon: Icons.local_hospital_rounded, color: const Color(0xFF7C3AED),
            children: [_field('Diagnosa Utama', m.diagnosaUtama)]),
        const SizedBox(height: 14),

        _sectionCard(title: 'Tindakan & Pengobatan',
            icon: Icons.medication_rounded, color: const Color(0xFFF59E0B),
            children: [
              _field('Rencana Layanan', m.rencanaLayanan),
              _field('Resep Obat', m.resepObat),
              _field('Edukasi Pasien', m.edukasiPasien),
            ]),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _metaItem(IconData icon, String label, String value) =>
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        Row(children: [
          Icon(icon, size: 12, color: Colors.white54),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(
              fontSize: 11, color: Colors.white54)),
        ]),
        const SizedBox(height: 3),
        Text(value.isEmpty ? '-' : value,
            style: const TextStyle(fontSize: 12, color: Colors.white,
                fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis),
      ]));
}