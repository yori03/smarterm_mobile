import 'package:flutter/material.dart';
import '../models/pasien_model.dart';
import '../models/rekam_medis_model.dart';
import '../services/medical_service.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/rm_field_tile.dart';
import 'detail_rm_screen.dart';

class FormRmScreen extends StatefulWidget {
  final PasienModel? pasien;
  final DataMedisModel dataMedis;
  final String transkrip;
  const FormRmScreen({super.key, this.pasien,
      required this.dataMedis, this.transkrip = ''});
  @override
  State<FormRmScreen> createState() => _FormRmScreenState();
}

class _FormRmScreenState extends State<FormRmScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _noRmCtrl = TextEditingController();
  late TextEditingController _tekananDarahCtrl, _nadiCtrl, _suhuCtrl;
  late TextEditingController _keluhanCtrl, _riwayatSekarangCtrl, _riwayatKeluargaCtrl;
  late TextEditingController _hphtCtrl, _hplCtrl;
  late TextEditingController _pemFisikCtrl, _diagnosaCtrl;
  late TextEditingController _rencanaCtrl, _resepCtrl, _edukasiCtrl;
  bool _isSaving = false;
  bool _showTranskrip = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final d = widget.dataMedis;
    _tekananDarahCtrl    = TextEditingController(text: d.tekananDarah);
    _nadiCtrl            = TextEditingController(text: d.nadi);
    _suhuCtrl            = TextEditingController(text: d.suhu);
    _keluhanCtrl         = TextEditingController(text: d.keluhanUtama);
    _riwayatSekarangCtrl = TextEditingController(text: d.riwayatPenyakitSekarang);
    _riwayatKeluargaCtrl = TextEditingController(text: d.riwayatPenyakitKeluarga);
    _hphtCtrl            = TextEditingController(text: d.hpht);
    _hplCtrl             = TextEditingController(text: d.hpl);
    _pemFisikCtrl        = TextEditingController(text: d.pemeriksaanFisikLengkap);
    _diagnosaCtrl        = TextEditingController(text: d.diagnosaUtama);
    _rencanaCtrl         = TextEditingController(text: d.rencanaLayanan);
    _resepCtrl           = TextEditingController(text: d.resepObat);
    _edukasiCtrl         = TextEditingController(text: d.edukasiPasien);
    if (widget.pasien != null) _noRmCtrl.text = widget.pasien!.noRekamMedis;
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in [_noRmCtrl, _tekananDarahCtrl, _nadiCtrl, _suhuCtrl,
        _keluhanCtrl, _riwayatSekarangCtrl, _riwayatKeluargaCtrl,
        _hphtCtrl, _hplCtrl, _pemFisikCtrl, _diagnosaCtrl,
        _rencanaCtrl, _resepCtrl, _edukasiCtrl]) { c.dispose(); }
    super.dispose();
  }

  DataMedisModel _kumpulkanData() => DataMedisModel(
    tekananDarah:            _tekananDarahCtrl.text.trim(),
    nadi:                    _nadiCtrl.text.trim(),
    suhu:                    _suhuCtrl.text.trim(),
    keluhanUtama:            _keluhanCtrl.text.trim(),
    riwayatPenyakitSekarang: _riwayatSekarangCtrl.text.trim(),
    riwayatPenyakitKeluarga: _riwayatKeluargaCtrl.text.trim(),
    hpht:                    _hphtCtrl.text.trim(),
    hpl:                     _hplCtrl.text.trim(),
    pemeriksaanFisikLengkap: _pemFisikCtrl.text.trim(),
    diagnosaUtama:           _diagnosaCtrl.text.trim(),
    rencanaLayanan:          _rencanaCtrl.text.trim(),
    resepObat:               _resepCtrl.text.trim(),
    edukasiPasien:           _edukasiCtrl.text.trim(),
  );

  Future<void> _simpan() async {
    final noRm = _noRmCtrl.text.trim();
    if (noRm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No. Rekam Medis wajib diisi!'),
          backgroundColor: Color(0xFFEF4444)));
      return;
    }
    setState(() => _isSaving = true);
    final result = await MedicalService.simpanRekamMedis(
        noRekamMedis: noRm, dataMedis: _kumpulkanData());
    setState(() => _isSaving = false);
    if (result['success'] == true) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => DetailRmScreen(idRecord: result['idRecord'])));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(result['message'] ?? 'Gagal menyimpan.'),
          backgroundColor: const Color(0xFFEF4444)));
    }
  }

  Widget _sectionLabel(String label, IconData icon, Color color) =>
      Padding(padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Icon(icon, size: 16, color: color), const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 13,
              fontWeight: FontWeight.w700, color: color, letterSpacing: 0.3)),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: color.withValues(alpha: 0.2), thickness: 1)),
        ]));

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isSaving,
      message: 'Menyimpan rekam medis...',
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F4FF),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A2342),
          title: const Text('Form Rekam Medis'),
          actions: [TextButton.icon(
            onPressed: _simpan,
            icon: const Icon(Icons.save_rounded, color: Colors.white, size: 20),
            label: const Text('Simpan',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          )],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: const Color(0xFF38BDF8),
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            labelStyle: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Vital & Anamnesis'),
              Tab(text: 'Pemeriksaan'),
              Tab(text: 'Tindakan'),
            ],
          ),
        ),
        body: Column(children: [
          // Banner pasien
          Container(color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Container(width: 38, height: 38,
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.person_rounded,
                    color: Color(0xFF1A56DB), size: 22)),
              const SizedBox(width: 12),
              Expanded(child: widget.pasien != null
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(widget.pasien!.namaPasien,
                        style: const TextStyle(fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827))),
                    Text('No RM: ${widget.pasien!.noRekamMedis}',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF6B7280))),
                  ])
                  : SizedBox(height: 42,
                      child: TextField(controller: _noRmCtrl,
                        decoration: InputDecoration(
                          hintText: 'Masukkan No. Rekam Medis *',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                  color: Color(0xFFD1D5DB))),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          isDense: true)))),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)]),
                    borderRadius: BorderRadius.circular(20)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.auto_awesome_rounded,
                      color: Colors.white, size: 12),
                  SizedBox(width: 4),
                  Text('AI', style: TextStyle(color: Colors.white,
                      fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
            ]),
          ),

          // Transkrip toggle
          if (widget.transkrip.isNotEmpty)
            Container(color: const Color(0xFFFFFBEB),
              child: Column(children: [
                InkWell(
                  onTap: () =>
                      setState(() => _showTranskrip = !_showTranskrip),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(children: [
                      const Icon(Icons.record_voice_over_rounded,
                          size: 16, color: Color(0xFFD97706)),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Lihat Transkrip Asli',
                          style: TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFB45309)))),
                      Icon(_showTranskrip
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                          color: const Color(0xFFD97706)),
                    ]),
                  ),
                ),
                if (_showTranskrip)
                  Container(width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Text(widget.transkrip,
                        style: const TextStyle(fontSize: 13,
                            color: Color(0xFF78350F), height: 1.5))),
              ]),
            ),

          Expanded(child: TabBarView(controller: _tabController, children: [
            // Tab 1: Vital & Anamnesis
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _sectionLabel('Tanda Vital',
                    Icons.monitor_heart_rounded, const Color(0xFFEF4444)),
                Row(children: [
                  Expanded(child: RmFieldTile(label: 'Tekanan Darah',
                      controller: _tekananDarahCtrl, hint: '120/80 mmHg',
                      icon: Icons.speed_rounded,
                      labelColor: const Color(0xFFEF4444))),
                  const SizedBox(width: 10),
                  Expanded(child: RmFieldTile(label: 'Nadi',
                      controller: _nadiCtrl, hint: '80 x/mnt',
                      icon: Icons.favorite_rounded,
                      labelColor: const Color(0xFFEF4444))),
                  const SizedBox(width: 10),
                  Expanded(child: RmFieldTile(label: 'Suhu',
                      controller: _suhuCtrl, hint: '36.5°C',
                      icon: Icons.thermostat_rounded,
                      labelColor: const Color(0xFFEF4444))),
                ]),
                const SizedBox(height: 8),
                _sectionLabel('Anamnesis',
                    Icons.notes_rounded, const Color(0xFF1A56DB)),
                RmFieldTile(label: 'Keluhan Utama',
                    controller: _keluhanCtrl, maxLines: 3,
                    hint: 'Keluhan yang disampaikan pasien...',
                    icon: Icons.report_problem_rounded,
                    labelColor: const Color(0xFF1A56DB)),
                RmFieldTile(label: 'Riwayat Penyakit Sekarang',
                    controller: _riwayatSekarangCtrl, maxLines: 4,
                    hint: 'Kronologi dan perkembangan keluhan...',
                    icon: Icons.history_rounded,
                    labelColor: const Color(0xFF1A56DB)),
                RmFieldTile(label: 'Riwayat Penyakit Keluarga',
                    controller: _riwayatKeluargaCtrl, maxLines: 3,
                    hint: 'Riwayat penyakit dalam keluarga...',
                    icon: Icons.family_restroom_rounded,
                    labelColor: const Color(0xFF1A56DB)),
                _sectionLabel('Data Kebidanan',
                    Icons.pregnant_woman_rounded, const Color(0xFFEC4899)),
                Row(children: [
                  Expanded(child: RmFieldTile(label: 'HPHT',
                      controller: _hphtCtrl, hint: 'YYYY-MM-DD',
                      icon: Icons.calendar_today_rounded,
                      labelColor: const Color(0xFFEC4899))),
                  const SizedBox(width: 10),
                  Expanded(child: RmFieldTile(label: 'HPL',
                      controller: _hplCtrl, hint: 'YYYY-MM-DD',
                      icon: Icons.event_rounded,
                      labelColor: const Color(0xFFEC4899))),
                ]),
              ]),
            ),

            // Tab 2: Pemeriksaan
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _sectionLabel('Pemeriksaan Fisik',
                    Icons.health_and_safety_rounded, const Color(0xFF0D9488)),
                RmFieldTile(label: 'Pemeriksaan Fisik Lengkap',
                    controller: _pemFisikCtrl, maxLines: 10,
                    hint: 'Hasil pemeriksaan head-to-toe...',
                    icon: Icons.medical_information_rounded,
                    labelColor: const Color(0xFF0D9488)),
                _sectionLabel('Diagnosa',
                    Icons.local_hospital_rounded, const Color(0xFF7C3AED)),
                RmFieldTile(label: 'Diagnosa Utama',
                    controller: _diagnosaCtrl, maxLines: 4,
                    hint: 'Diagnosa primer beserta kode ICD-10...',
                    icon: Icons.assignment_rounded,
                    labelColor: const Color(0xFF7C3AED)),
              ]),
            ),

            // Tab 3: Tindakan
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _sectionLabel('Rencana Layanan',
                    Icons.checklist_rounded, const Color(0xFF1A56DB)),
                RmFieldTile(label: 'Rencana Layanan',
                    controller: _rencanaCtrl, maxLines: 4,
                    hint: 'Tindakan, pemeriksaan lanjutan, rujukan...',
                    icon: Icons.event_note_rounded,
                    labelColor: const Color(0xFF1A56DB)),
                _sectionLabel('Resep & Edukasi',
                    Icons.medication_rounded, const Color(0xFF0D9488)),
                RmFieldTile(label: 'Resep Obat',
                    controller: _resepCtrl, maxLines: 6,
                    hint: 'Nama obat, dosis, frekuensi, durasi...',
                    icon: Icons.medication_liquid_rounded,
                    labelColor: const Color(0xFF0D9488)),
                RmFieldTile(label: 'Edukasi Pasien',
                    controller: _edukasiCtrl, maxLines: 4,
                    hint: 'Anjuran, pantangan, edukasi yang diberikan...',
                    icon: Icons.school_rounded,
                    labelColor: const Color(0xFF0D9488)),
              ]),
            ),
          ])),
        ]),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _simpan,
          backgroundColor: const Color(0xFF1A56DB),
          icon: const Icon(Icons.save_rounded, color: Colors.white),
          label: const Text('Simpan Rekam Medis',
              style: TextStyle(color: Colors.white,
                  fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}