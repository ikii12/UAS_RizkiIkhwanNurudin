import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ============================================================
//  HALAMAN PROFIL TEKNISI
//  Demo widget: ListView Preview, CheckBox, Switch (TouchBar),
//  AlertDialog, RadioButton, Spinner, TimePicker, Toast/SnackBar,
//  AutoComplete
// ============================================================

class ProfilTeknisiPage extends StatefulWidget {
  const ProfilTeknisiPage({super.key});

  @override
  State<ProfilTeknisiPage> createState() => _ProfilTeknisiPageState();
}

class _ProfilTeknisiPageState extends State<ProfilTeknisiPage>
    with SingleTickerProviderStateMixin {
  // ── Controllers ──
  final _namaController = TextEditingController(text: 'Rizki Ikhwan Nurudin');
  final _emailController = TextEditingController(text: 'rizki@ikhwangadget.com');
  final _teleponController = TextEditingController(text: '08xxxxxxxxxx');
  final _alamatController = TextEditingController(text: 'Bekasi, Jawa Barat');

  // ── Switch / TouchBar ──
  bool _statusAktif = true;
  bool _terimaOrderOnline = false;
  bool _notifWA = true;

  // ── Radio Button - Level Pengalaman ──
  String _levelPengalaman = 'Menengah';
  final List<String> _levelOptions = ['Pemula', 'Menengah', 'Ahli', 'Master'];

  // ── CheckBox - Keahlian ──
  final Map<String, bool> _keahlian = {
    'Servis HP Android': true,
    'Servis iPhone': false,
    'Ganti LCD / Layar': true,
    'Servis Laptop': false,
    'Ganti Baterai': true,
    'Unlock & Flash': false,
    'Servis Tablet': false,
    'Isi Ulang IC': false,
  };

  // ── TimePicker - Jam Buka & Tutup ──
  TimeOfDay _jamBuka = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _jamTutup = const TimeOfDay(hour: 17, minute: 0);

  // ── Spinner (Loading) ──
  bool _isSaving = false;

  // ── AutoComplete - Lokasi ──
  final List<String> _kotaOptions = [
    'Jakarta Pusat',
    'Jakarta Selatan',
    'Jakarta Barat',
    'Jakarta Timur',
    'Jakarta Utara',
    'Bekasi',
    'Depok',
    'Bogor',
    'Tangerang',
    'Tangerang Selatan',
    'Bandung',
    'Surabaya',
    'Medan',
    'Semarang',
    'Yogyakarta',
    'Malang',
    'Makassar',
    'Palembang',
  ];
  String _selectedKota = 'Bekasi';

  // ── Animation ──
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  // ── Toast / SnackBar ──
  void _showToast(String pesan, {bool isError = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                pesan,
                style: GoogleFonts.inter(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── AlertDialog - Konfirmasi Simpan ──
  Future<void> _showKonfirmasiSimpan() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF4F8EF7).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.save_outlined, color: Color(0xFF4F8EF7), size: 22),
            ),
            const SizedBox(width: 12),
            Text('Simpan Profil', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menyimpan perubahan profil teknisi ini?',
          style: GoogleFonts.inter(color: const Color(0xFF94A3B8), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.inter(color: const Color(0xFF94A3B8))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4F8EF7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Simpan', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _simpanProfil();
    }
  }

  // ── AlertDialog - Peringatan Reset ──
  Future<void> _showPeringatan() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Peringatan!',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: const Color(0xFFEF4444)),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFFEF4444), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Reset akan mengembalikan semua pengaturan ke nilai awal. Tindakan ini tidak bisa dibatalkan!',
                      style: GoogleFonts.inter(
                        color: const Color(0xFFEF4444),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.inter(color: const Color(0xFF94A3B8))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Reset', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _showToast('⚠️ Profil telah direset ke default', isError: true);
    }
  }

  // ── Spinner + Simpan Profil (simulasi) ──
  Future<void> _simpanProfil() async {
    setState(() => _isSaving = true);
    // Simulasi loading 1.5 detik
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isSaving = false);
      _showToast('✅ Profil teknisi berhasil disimpan!');
    }
  }

  // ── TimePicker ──
  Future<void> _pilihJamBuka() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _jamBuka,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF4F8EF7),
            surface: Color(0xFF1E293B),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _jamBuka = picked);
  }

  Future<void> _pilihJamTutup() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _jamTutup,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF7C3AED),
            surface: Color(0xFF1E293B),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _jamTutup = picked);
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // ══════════════════════════════════════════════
  //  SECTION TITLE HELPER
  // ══════════════════════════════════════════════
  Widget _sectionTitle(String title, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF4F8EF7).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF4F8EF7), size: 16),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  CARD CONTAINER HELPER
  // ══════════════════════════════════════════════
  Widget _card({required Widget child, EdgeInsets? padding}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: child,
    );
  }

  // ══════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── HEADER PROFIL ──────────────────────────────────
          _buildHeaderProfil(isDark),

          // ── INFO DASAR ─────────────────────────────────────
          _sectionTitle('INFO DASAR', Icons.person_outline),
          _buildInfoDasar(isDark),

          // ── AUTO COMPLETE - LOKASI ─────────────────────────
          _sectionTitle('LOKASI TOKO', Icons.location_on_outlined),
          _buildAutoComplete(isDark),

          // ── TIME PICKER - JAM OPERASIONAL ──────────────────
          _sectionTitle('JAM OPERASIONAL', Icons.access_time_outlined),
          _buildTimePicker(isDark),

          // ── SWITCH / TOUCHBAR - PENGATURAN ─────────────────
          _sectionTitle('PENGATURAN', Icons.settings_outlined),
          _buildSwitchSettings(isDark),

          // ── RADIO BUTTON - LEVEL PENGALAMAN ────────────────
          _sectionTitle('LEVEL PENGALAMAN', Icons.military_tech_outlined),
          _buildRadioLevel(isDark),

          // ── CHECKBOX - DAFTAR KEAHLIAN (ListView Preview) ──
          _sectionTitle('DAFTAR KEAHLIAN', Icons.checklist_outlined),
          _buildKeahlianList(isDark),

          const SizedBox(height: 24),

          // ── TOMBOL AKSI ────────────────────────────────────
          _buildTombolAksi(),

          const SizedBox(height: 12),

          // ── TOMBOL PERINGATAN (Demo Warning Dialog) ─────────
          _buildTombolPeringatan(isDark),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: HEADER PROFIL
  // ══════════════════════════════════════════════
  Widget _buildHeaderProfil(bool isDark) {
    // Cek apakah file foto ada
    final fotoPath = 'assets/images/foto_teknisi.jpg';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F8EF7), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F8EF7).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar / Foto
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) => Transform.scale(
              scale: _statusAktif ? _pulseAnimation.value : 1.0,
              child: child,
            ),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      fotoPath,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: const Color(0xFF1E293B),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                ),
                // Badge status aktif
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: _statusAktif ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    _statusAktif ? Icons.circle : Icons.circle_outlined,
                    color: Colors.white,
                    size: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _namaController.text.isEmpty ? 'Nama Teknisi' : _namaController.text,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Teknisi $_levelPengalaman • $_selectedKota',
            style: GoogleFonts.inter(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _statusAktif
                  ? const Color(0xFF10B981).withOpacity(0.25)
                  : Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _statusAktif
                    ? const Color(0xFF10B981).withOpacity(0.6)
                    : Colors.white.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _statusAktif ? Icons.check_circle : Icons.pause_circle,
                  color: _statusAktif ? const Color(0xFF10B981) : Colors.white70,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  _statusAktif ? 'Sedang Aktif' : 'Tidak Aktif',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _statusAktif ? const Color(0xFF10B981) : Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Info jam operasional
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.access_time, color: Colors.white60, size: 14),
              const SizedBox(width: 4),
              Text(
                'Buka ${_formatTime(_jamBuka)} - ${_formatTime(_jamTutup)}',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.white60),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: INFO DASAR
  // ══════════════════════════════════════════════
  Widget _buildInfoDasar(bool isDark) {
    return _card(
      child: Column(
        children: [
          _infoField(
            icon: Icons.person_outline,
            label: 'Nama Lengkap',
            controller: _namaController,
            isDark: isDark,
            onChanged: (_) => setState(() {}),
          ),
          const Divider(height: 1),
          _infoField(
            icon: Icons.email_outlined,
            label: 'Email',
            controller: _emailController,
            isDark: isDark,
            keyboardType: TextInputType.emailAddress,
          ),
          const Divider(height: 1),
          _infoField(
            icon: Icons.phone_outlined,
            label: 'Telepon / WA',
            controller: _teleponController,
            isDark: isDark,
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _infoField({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required bool isDark,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: GoogleFonts.inter(
          color: isDark ? Colors.white : const Color(0xFF0F172A),
          fontSize: 14,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(
            color: const Color(0xFF94A3B8),
            fontSize: 12,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF4F8EF7), size: 18),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: AUTO COMPLETE (Lokasi/Kota)
  // ══════════════════════════════════════════════
  Widget _buildAutoComplete(bool isDark) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_city_outlined, color: Color(0xFF4F8EF7), size: 18),
              const SizedBox(width: 10),
              Text(
                'Kota / Lokasi Toko',
                style: GoogleFonts.inter(
                  color: const Color(0xFF94A3B8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // ── AutoComplete Widget ──
          Autocomplete<String>(
            initialValue: TextEditingValue(text: _selectedKota),
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text.isEmpty) return const Iterable<String>.empty();
              return _kotaOptions.where(
                (kota) => kota.toLowerCase().contains(textEditingValue.text.toLowerCase()),
              );
            },
            onSelected: (String selection) {
              setState(() => _selectedKota = selection);
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(12),
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(8),
                      itemCount: options.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        return ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFF4F8EF7),
                            size: 18,
                          ),
                          title: Text(
                            option,
                            style: GoogleFonts.inter(
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              fontSize: 13,
                            ),
                          ),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
              return TextField(
                controller: controller,
                focusNode: focusNode,
                style: GoogleFonts.inter(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Ketik nama kota...',
                  hintStyle: GoogleFonts.inter(
                    color: const Color(0xFF94A3B8),
                    fontSize: 13,
                  ),
                  suffixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF4F8EF7),
                    size: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF4F8EF7), width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.info_outline, color: Color(0xFF94A3B8), size: 13),
              const SizedBox(width: 6),
              Text(
                'Ketik untuk mencari kota/lokasi toko Anda',
                style: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: TIME PICKER
  // ══════════════════════════════════════════════
  Widget _buildTimePicker(bool isDark) {
    return _card(
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _pilihJamBuka,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jam Buka',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F8EF7).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF4F8EF7).withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wb_sunny_outlined, color: Color(0xFF4F8EF7), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(_jamBuka),
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF4F8EF7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap untuk ubah',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF94A3B8),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Icon(Icons.arrow_forward, color: const Color(0xFF94A3B8), size: 20),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: _pilihJamTutup,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jam Tutup',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.nights_stay_outlined, color: Color(0xFF7C3AED), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(_jamTutup),
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF7C3AED),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap untuk ubah',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF94A3B8),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: SWITCH / TOUCHBAR
  // ══════════════════════════════════════════════
  Widget _buildSwitchSettings(bool isDark) {
    return _card(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          _switchTile(
            icon: Icons.power_settings_new,
            iconColor: _statusAktif ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
            title: 'Status Aktif',
            subtitle: _statusAktif ? 'Kamu sedang aktif & siap terima order' : 'Kamu sedang tidak aktif',
            value: _statusAktif,
            activeColor: const Color(0xFF10B981),
            onChanged: (val) {
              setState(() => _statusAktif = val);
              _showToast(val ? '🟢 Status berubah ke Aktif' : '⭕ Status berubah ke Tidak Aktif');
            },
            isDark: isDark,
          ),
          Divider(height: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          _switchTile(
            icon: Icons.public,
            iconColor: const Color(0xFF4F8EF7),
            title: 'Terima Order Online',
            subtitle: 'Aktifkan jika menerima servis dari platform online',
            value: _terimaOrderOnline,
            activeColor: const Color(0xFF4F8EF7),
            onChanged: (val) {
              setState(() => _terimaOrderOnline = val);
              _showToast(val ? '🌐 Order online diaktifkan' : '🌐 Order online dinonaktifkan');
            },
            isDark: isDark,
          ),
          Divider(height: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          _switchTile(
            icon: Icons.notifications_outlined,
            iconColor: const Color(0xFFF59E0B),
            title: 'Notifikasi WhatsApp',
            subtitle: 'Kirim notifikasi ke WA saat ada update order',
            value: _notifWA,
            activeColor: const Color(0xFFF59E0B),
            onChanged: (val) {
              setState(() => _notifWA = val);
              _showToast(val ? '🔔 Notifikasi WA aktif' : '🔕 Notifikasi WA nonaktif');
            },
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.inter(
          fontSize: 11,
          color: const Color(0xFF94A3B8),
        ),
      ),
      value: value,
      activeColor: activeColor,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: RADIO BUTTON - Level Pengalaman
  // ══════════════════════════════════════════════
  Widget _buildRadioLevel(bool isDark) {
    final colors = {
      'Pemula': const Color(0xFF94A3B8),
      'Menengah': const Color(0xFF4F8EF7),
      'Ahli': const Color(0xFF10B981),
      'Master': const Color(0xFFF59E0B),
    };
    final icons = {
      'Pemula': Icons.school_outlined,
      'Menengah': Icons.workspace_premium_outlined,
      'Ahli': Icons.star_outline,
      'Master': Icons.military_tech_outlined,
    };

    return _card(
      child: Column(
        children: _levelOptions.map((level) {
          final color = colors[level]!;
          final icon = icons[level]!;
          return GestureDetector(
            onTap: () => setState(() => _levelPengalaman = level),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _levelPengalaman == level
                    ? color.withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _levelPengalaman == level
                      ? color
                      : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
              ),
              child: Row(
                children: [
                  Radio<String>(
                    value: level,
                    groupValue: _levelPengalaman,
                    onChanged: (val) => setState(() => _levelPengalaman = val!),
                    activeColor: color,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const SizedBox(width: 8),
                  Icon(icon, color: _levelPengalaman == level ? color : const Color(0xFF94A3B8), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    level,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: _levelPengalaman == level ? FontWeight.w600 : FontWeight.normal,
                      color: _levelPengalaman == level
                          ? color
                          : (isDark ? const Color(0xFF94A3B8) : Colors.grey[700]),
                    ),
                  ),
                  if (_levelPengalaman == level) ...[
                    const Spacer(),
                    Icon(Icons.check_circle, color: color, size: 16),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: CHECKBOX + LISTVIEW - Keahlian
  // ══════════════════════════════════════════════
  Widget _buildKeahlianList(bool isDark) {
    return _card(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Text(
                  '${_keahlian.values.where((v) => v).length} keahlian dipilih',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF4F8EF7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'dari ${_keahlian.length} total',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          // ── ListView Preview dengan CheckBox ──
          ...List.generate(_keahlian.length, (index) {
            final key = _keahlian.keys.elementAt(index);
            final value = _keahlian[key]!;
            return Column(
              children: [
                if (index > 0)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                CheckboxListTile(
                  value: value,
                  onChanged: (val) => setState(() => _keahlian[key] = val ?? false),
                  title: Text(
                    key,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: value
                          ? (isDark ? Colors.white : const Color(0xFF0F172A))
                          : const Color(0xFF94A3B8),
                      fontWeight: value ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: value
                          ? const Color(0xFF10B981).withOpacity(0.12)
                          : (isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.build_outlined,
                      size: 16,
                      color: value ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                    ),
                  ),
                  activeColor: const Color(0xFF10B981),
                  checkColor: Colors.white,
                  controlAffinity: ListTileControlAffinity.trailing,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: TOMBOL SIMPAN (dengan Spinner)
  // ══════════════════════════════════════════════
  Widget _buildTombolAksi() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _showKonfirmasiSimpan,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4F8EF7),
          disabledBackgroundColor: const Color(0xFF4F8EF7).withOpacity(0.6),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: _isSaving
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Spinner Widget ──
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Menyimpan...',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.save_outlined, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'Simpan Profil Teknisi',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ══════════════════════════════════════════════
  //  WIDGET: TOMBOL PERINGATAN (Demo Alert Warning)
  // ══════════════════════════════════════════════
  Widget _buildTombolPeringatan(bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _showPeringatan,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 18),
            const SizedBox(width: 8),
            Text(
              'Reset Profil ke Default',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
