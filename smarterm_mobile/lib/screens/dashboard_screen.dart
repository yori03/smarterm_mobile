import 'package:flutter/material.dart';
import '../utils/token_storage.dart';
import 'login_screen.dart';
import 'pasien_screen.dart';
import 'recorder_screen.dart';
import 'detail_rm_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _namaDokter = '';
  String _username   = '';

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    final nama     = await TokenStorage.getNama();
    final username = await TokenStorage.getUsername();
    if (mounted) {
      setState(() {
      _namaDokter = nama     ?? 'Dokter';
      _username   = username ?? '';
    });
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar?'),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal',
                  style: TextStyle(color: Color(0xFF6B7280)))),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8))),
              child: const Text('Keluar',
                  style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (ok == true) {
      await TokenStorage.clear();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (r) => false);
    }
  }

  void _showCariRmDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lihat Rekam Medis',
            style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Masukkan ID Rekam Medis',
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 12),
          ),
        ),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal',
                  style: TextStyle(color: Color(0xFF6B7280)))),
          ElevatedButton(
              onPressed: () {
                final id = int.tryParse(ctrl.text.trim());
                if (id != null) {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => DetailRmScreen(idRecord: id)));
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A56DB),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8))),
              child: const Text('Lihat',
                  style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  Widget _menuCard({required IconData icon, required String title,
      required String subtitle, required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 24),
          ),
          const Spacer(),
          Text(title, style: const TextStyle(fontSize: 14,
              fontWeight: FontWeight.w700, color: Color(0xFF111827))),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(
              fontSize: 11, color: Color(0xFF9CA3AF), height: 1.3)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 16),
            color: const Color(0xFF0A2342),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1A56DB), Color(0xFF0D9488)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.medical_services_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Text('SmartERM',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                      color: Colors.white, letterSpacing: -0.3))),
              IconButton(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout_rounded,
                      color: Colors.white70, size: 22)),
            ]),
          ),

          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Info dokter
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1A56DB), Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                      color: const Color(0xFF1A56DB).withValues(alpha: 0.3),
                      blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Row(children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.person_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Selamat datang,',
                        style: TextStyle(fontSize: 13, color: Colors.white70)),
                    Text(_namaDokter.isEmpty ? 'Dokter' : _namaDokter,
                        style: const TextStyle(fontSize: 18,
                            fontWeight: FontWeight.w700, color: Colors.white)),
                    if (_username.isNotEmpty)
                      Text('@$_username',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white54)),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Text('Dokter',
                        style: TextStyle(fontSize: 12,
                            color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
              const SizedBox(height: 24),

              const Text('Menu Utama', style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700,
                  color: Color(0xFF0A2342))),
              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
                children: [
                  _menuCard(
                    icon: Icons.search_rounded, title: 'Cari Pasien',
                    subtitle: 'Cari berdasarkan nama atau No RM',
                    color: const Color(0xFF1A56DB),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const PasienScreen(
                            mode: PasienScreenMode.cari))),
                  ),
                  _menuCard(
                    icon: Icons.person_add_rounded, title: 'Input Pasien',
                    subtitle: 'Daftarkan pasien baru ke sistem',
                    color: const Color(0xFF0D9488),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const PasienScreen(
                            mode: PasienScreenMode.tambah))),
                  ),
                  _menuCard(
                    icon: Icons.mic_rounded, title: 'Rekam Medis',
                    subtitle: 'Rekam & proses konsultasi dengan AI',
                    color: const Color(0xFF7C3AED),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const RecorderScreen())),
                  ),
                  _menuCard(
                    icon: Icons.history_rounded, title: 'Riwayat RM',
                    subtitle: 'Lihat rekam medis berdasarkan ID',
                    color: const Color(0xFFF59E0B),
                    onTap: _showCariRmDialog,
                  ),
                ],
              ),

              const SizedBox(height: 24),
              // Panduan
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.info_outline_rounded,
                          color: Color(0xFF16A34A), size: 18),
                      SizedBox(width: 8),
                      Text('Panduan Penggunaan',
                          style: TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF15803D))),
                    ]),
                    const SizedBox(height: 10),
                    ...[
                      ('1', 'Cari atau daftarkan pasien terlebih dahulu'),
                      ('2', 'Masuk ke menu Rekam Medis'),
                      ('3', 'Rekam audio konsultasi dengan pasien'),
                      ('4', 'Kirim audio ke AI — tunggu hasil transkripsi'),
                      ('5', 'Periksa & edit data, lalu simpan rekam medis'),
                    ].map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 20, height: 20,
                            margin: const EdgeInsets.only(top: 1),
                            decoration: BoxDecoration(
                                color: const Color(0xFF16A34A),
                                borderRadius: BorderRadius.circular(10)),
                            child: Center(child: Text(s.$1,
                                style: const TextStyle(fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold))),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(s.$2,
                              style: const TextStyle(fontSize: 13,
                                  color: Color(0xFF374151), height: 1.4))),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ]),
          )),
        ]),
      ),
    );
  }
}