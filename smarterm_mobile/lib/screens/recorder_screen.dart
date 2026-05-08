import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/pasien_model.dart';
import '../services/medical_service.dart';
import '../widgets/loading_overlay.dart';
import 'form_rm_screen.dart';

class RecorderScreen extends StatefulWidget {
  final PasienModel? pasienTerpilih;
  const RecorderScreen({super.key, this.pasienTerpilih});
  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  final _recorder = FlutterSoundRecorder();
  bool _recorderReady = false;
  bool _isRecording   = false;
  bool _isProcessing  = false;
  bool _hasAudio      = false;
  String? _audioPath;
  Duration _duration  = Duration.zero;
  String? _errorMsg;
  StreamSubscription? _progressSub;

  @override
  void initState() { super.initState(); _initRecorder(); }

  Future<void> _initRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      setState(() => _errorMsg =
          'Izin mikrofon ditolak. Aktifkan di Pengaturan perangkat.');
      return;
    }
    await _recorder.openRecorder();
    setState(() => _recorderReady = true);
  }

  Future<void> _mulaiRekam() async {
    if (!_recorderReady) return;
    final dir = await getTemporaryDirectory();
    _audioPath =
        '${dir.path}/rekam_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.startRecorder(toFile: _audioPath, codec: Codec.aacMP4);
    await _progressSub?.cancel();
    _progressSub = null;
    await _recorder.setSubscriptionDuration(const Duration(seconds: 1));
    _progressSub = _recorder.onProgress!.listen((e) {
      if (mounted) setState(() => _duration = e.duration ?? Duration.zero);
    });
    setState(() { _isRecording = true; _hasAudio = false; _errorMsg = null; });
  }

  Future<void> _berhentiRekam() async {
    await _recorder.stopRecorder();
    await _progressSub?.cancel();
    _progressSub = null;
    setState(() { _isRecording = false; _hasAudio = true; });
  }

  Future<void> _prosesAI() async {
    if (_audioPath == null || !_hasAudio) return;
    final f = File(_audioPath!);
    if (!f.existsSync()) {
      setState(() => _errorMsg = 'File audio tidak ditemukan. Coba rekam ulang.');
      return;
    }
    setState(() { _isProcessing = true; _errorMsg = null; });
    final result = await MedicalService.transkripsiAudio(f);
    setState(() => _isProcessing = false);
    if (result['success'] == true) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => FormRmScreen(
            pasien:    widget.pasienTerpilih,
            dataMedis: result['dataMedis'],
            transkrip: result['transkrip'] ?? '',
          )));
    } else {
      setState(() => _errorMsg = result['message']);
    }
  }

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _progressSub?.cancel();
    _recorder.closeRecorder();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pasien = widget.pasienTerpilih;
    return LoadingOverlay(
      isLoading: _isProcessing,
      message:
          'Mengirim audio ke AI...\nWhisper sedang mentranskrip suara.\nProses ini membutuhkan 30–60 detik.',
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F4FF),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A2342),
          title: const Text('Rekam Medis AI'),
        ),
        body: SafeArea(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // Info pasien
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Row(children: [
                Container(width: 44, height: 44,
                  decoration: BoxDecoration(
                      color: pasien != null
                          ? const Color(0xFFEFF6FF)
                          : const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(
                      pasien != null
                          ? Icons.person_rounded
                          : Icons.person_off_rounded,
                      color: pasien != null
                          ? const Color(0xFF1A56DB)
                          : const Color(0xFFF59E0B),
                      size: 24)),
                const SizedBox(width: 14),
                Expanded(child: pasien != null
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(pasien.namaPasien, style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: Color(0xFF111827))),
                      Text('No RM: ${pasien.noRekamMedis}',
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFF6B7280))),
                    ])
                    : const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Pasien belum dipilih',
                          style: TextStyle(fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFD97706))),
                      Text('No RM akan diminta saat penyimpanan.',
                          style: TextStyle(
                              fontSize: 12, color: Color(0xFF9CA3AF))),
                    ])),
              ]),
            ),
            const SizedBox(height: 20),

            if (_errorMsg != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFECACA))),
                child: Row(children: [
                  const Icon(Icons.error_outline,
                      color: Color(0xFFEF4444), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_errorMsg!,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFFDC2626)))),
                ]),
              ),

            // Rekorder card
            Container(
              padding: const EdgeInsets.symmetric(
                  vertical: 40, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Column(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 110, height: 110,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: _isRecording
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFF3F4F6),
                    border: Border.all(
                        color: _isRecording
                            ? const Color(0xFFEF4444)
                            : _hasAudio
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFD1D5DB),
                        width: 2.5),
                  ),
                  child: Icon(
                      _isRecording
                          ? Icons.stop_rounded
                          : _hasAudio
                              ? Icons.check_rounded
                              : Icons.mic_rounded,
                      size: 52,
                      color: _isRecording
                          ? const Color(0xFFEF4444)
                          : _hasAudio
                              ? const Color(0xFF22C55E)
                              : const Color(0xFF9CA3AF)),
                ),
                const SizedBox(height: 20),
                Text(_fmt(_duration),
                    style: TextStyle(fontSize: 36,
                        fontWeight: FontWeight.w300,
                        color: _isRecording
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF374151),
                        fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(height: 6),
                Text(
                  _isRecording ? 'Sedang merekam...'
                      : _hasAudio ? 'Rekaman selesai — siap diproses'
                      : _recorderReady
                          ? 'Tekan tombol untuk mulai merekam'
                          : 'Mempersiapkan mikrofon...',
                  style: TextStyle(fontSize: 14,
                      color: _isRecording
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF6B7280)),
                ),
                const SizedBox(height: 28),
                if (_hasAudio && !_isRecording)
                  OutlinedButton.icon(
                    onPressed: _mulaiRekam,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Rekam Ulang'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF374151),
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  )
                else
                  SizedBox(width: 180, height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _recorderReady
                          ? (_isRecording ? _berhentiRekam : _mulaiRekam)
                          : null,
                      icon: Icon(_isRecording
                          ? Icons.stop_rounded
                          : Icons.fiber_manual_record_rounded, size: 22),
                      label: Text(_isRecording
                          ? 'Berhenti Rekam' : 'Mulai Rekam',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isRecording
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF1A56DB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    )),
              ]),
            ),
            const SizedBox(height: 16),

            // Tips
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A))),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Row(children: [
                  Icon(Icons.tips_and_updates_rounded,
                      color: Color(0xFFD97706), size: 16),
                  SizedBox(width: 6),
                  Text('Tips Rekam Medis',
                      style: TextStyle(fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB45309))),
                ]),
                const SizedBox(height: 8),
                ...['Bicara jelas dan tidak terlalu cepat',
                    'Sebutkan keluhan, riwayat, dan diagnosa',
                    'Rekam di tempat yang relatif sunyi',
                    'Durasi rekaman 1–5 menit sudah cukup']
                    .map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ',
                              style: TextStyle(color: Color(0xFFD97706))),
                          Expanded(child: Text(t,
                              style: const TextStyle(fontSize: 12,
                                  color: Color(0xFF78350F)))),
                        ],
                      ),
                    )),
              ]),
            ),
            const SizedBox(height: 24),

            if (_hasAudio)
              SizedBox(width: double.infinity, height: 54,
                child: ElevatedButton.icon(
                  onPressed: _prosesAI,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 22),
                  label: const Text('Proses dengan AI',
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                )),
          ]),
        )),
      ),
    );
  }
}