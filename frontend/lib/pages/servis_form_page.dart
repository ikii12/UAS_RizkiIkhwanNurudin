import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/servis_model.dart';
import '../models/sparepart_model.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class ServisFormPage extends StatefulWidget {
  final ServisModel? servis;
  const ServisFormPage({super.key, this.servis});

  @override
  State<ServisFormPage> createState() => _ServisFormPageState();
}

class _ServisFormPageState extends State<ServisFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _noHpController = TextEditingController();
  final _modelController = TextEditingController();
  final _keluhanController = TextEditingController();
  final _catatanController = TextEditingController();
  
  // Tanggal
  DateTime _selectedDate = DateTime.now();

  final ApiService _apiService = ApiService();
  bool _isSaving = false;

  // Dropdown - Merk
  String? _selectedMerk;
  final List<String> _merkOptions = [
    'Samsung',
    'Xiaomi',
    'Vivo',
    'Oppo',
    'Infinix',
    'iPhone',
    'Asus',
    'Lenovo',
    'Acer',
    'HP',
    'Lainnya',
  ];

  // RadioButton - Status Pengerjaan
  String _selectedStatus = 'Menunggu';
  final List<String> _statusOptions = [
    'Menunggu',
    'Dalam Proses',
    'Selesai',
    'Tidak Bisa Diperbaiki',
  ];

  // Checkbox - Garansi
  bool _garansi = false;

  // List Spareparts
  List<SparepartItem> _spareparts = [];

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return const Color(0xFF10B981);
      case 'Dalam Proses':
        return const Color(0xFF4F8EF7);
      case 'Menunggu':
        return const Color(0xFFF59E0B);
      case 'Tidak Bisa Diperbaiki':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.servis != null) {
      final s = widget.servis!;
      _namaController.text = s.namaPelanggan;
      _noHpController.text = s.noHp;
      _selectedMerk = s.merkPerangkat;
      _modelController.text = s.modelPerangkat;
      _keluhanController.text = s.keluhan;
      _catatanController.text = s.catatan;
      _selectedStatus = s.statusPengerjaan;
      
      // Parse tanggal jika bisa
      try {
        _selectedDate = DateFormat('yyyy-MM-dd').parse(s.tanggal);
      } catch (_) {
        _selectedDate = DateTime.now();
      }

      _garansi = s.garansi;
      _spareparts = List.from(s.spareparts);
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    _modelController.dispose();
    _keluhanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  double get _totalBiaya => _spareparts.fold(0, (sum, item) => sum + item.harga);

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMerk == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pilih merk perangkat terlebih dahulu', style: GoogleFonts.inter()),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    
    // Karena kita tidak lagi menggunakan field estimasiBiaya manual, 
    // kita set dengan totalBiaya saat ini. Backend akan menimpanya dari list sparepart.
    final model = ServisModel(
      idServis: widget.servis?.idServis ?? 0,
      tanggal: DateFormat('yyyy-MM-dd').format(_selectedDate),
      namaPelanggan: _namaController.text.trim(),
      noHp: _noHpController.text.trim(),
      merkPerangkat: _selectedMerk!,
      modelPerangkat: _modelController.text.trim(),
      keluhan: _keluhanController.text.trim(),
      catatan: _catatanController.text.trim(),
      estimasiBiaya: _totalBiaya,
      statusPengerjaan: _selectedStatus,
      garansi: _garansi,
      spareparts: _spareparts,
    );

    try {
      if (widget.servis == null) {
        await _apiService.createServis(model);
      } else {
        await _apiService.updateServis(model);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.servis == null
                  ? '✅ Data servis berhasil ditambahkan'
                  : '✅ Data servis berhasil diperbarui',
              style: GoogleFonts.inter(),
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: ${e.toString()}', style: GoogleFonts.inter()),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showAddSparepartDialog() {
    final namaSpController = TextEditingController();
    final hargaSpController = TextEditingController();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Tambah Item / Jasa',
          style: GoogleFonts.inter(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Gunakan kata "Jasa" jika ini adalah ongkos servis, maka akan otomatis dihitung sebagai keuntungan.',
              style: GoogleFonts.inter(color: isDark ? const Color(0xFF94A3B8) : Colors.grey[700], fontSize: 12),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: namaSpController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Nama Barang / Jasa',
                hintText: 'Cth: LCD / Jasa Pasang',
                labelStyle: TextStyle(color: isDark ? Colors.grey : Colors.grey[700]),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hargaSpController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Harga (Rp)',
                hintText: 'Cth: 150000',
                labelStyle: TextStyle(color: isDark ? Colors.grey : Colors.grey[700]),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.inter(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (namaSpController.text.isNotEmpty && hargaSpController.text.isNotEmpty) {
                final harga = double.tryParse(hargaSpController.text);
                if (harga != null) {
                  setState(() {
                    _spareparts.add(SparepartItem(nama: namaSpController.text, harga: harga));
                  });
                  Navigator.pop(ctx);
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F8EF7)),
            child: Text('Tambah', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4F8EF7), size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF94A3B8),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.servis != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Nota Servis' : 'Buat Nota Baru',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── TANGGAL ──
              _sectionTitle('TANGGAL TRANSAKSI', Icons.date_range),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (picked != null && picked != _selectedDate) {
                    setState(() => _selectedDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Color(0xFF4F8EF7)),
                      const SizedBox(width: 16),
                      Text(
                        DateFormat('dd MMMM yyyy').format(_selectedDate),
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.edit_calendar, color: Colors.grey[400], size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── INFO PELANGGAN ──
              _sectionTitle('INFO PELANGGAN', Icons.person_outline),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _namaController,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                      decoration: const InputDecoration(
                        labelText: 'Nama Pelanggan',
                        prefixIcon: Icon(Icons.person, color: Color(0xFF4F8EF7)),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Nama wajib diisi' : null,
                    ),
                    const Divider(),
                    TextFormField(
                      controller: _noHpController,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                      decoration: const InputDecoration(
                        labelText: 'Nomor HP',
                        prefixIcon: Icon(Icons.phone_android, color: Color(0xFF4F8EF7)),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Nomor HP wajib diisi' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── DETAIL PERANGKAT ──
              _sectionTitle('DETAIL PERANGKAT', Icons.devices_outlined),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedMerk,
                        hint: Row(
                          children: [
                            const Icon(Icons.branding_watermark_outlined, color: Color(0xFF4F8EF7)),
                            const SizedBox(width: 12),
                            Text('Pilih Merk / Brand', style: GoogleFonts.inter(color: Colors.grey)),
                          ],
                        ),
                        dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                        icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF4F8EF7)),
                        style: GoogleFonts.inter(color: isDark ? Colors.white : Colors.black, fontSize: 14),
                        isExpanded: true,
                        items: _merkOptions.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                        onChanged: (val) => setState(() => _selectedMerk = val),
                      ),
                    ),
                    const Divider(),
                    TextFormField(
                      controller: _modelController,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                      decoration: const InputDecoration(
                        labelText: 'Tipe / Model Spesifik (Cth: Z Flip 5)',
                        prefixIcon: Icon(Icons.memory, color: Color(0xFF4F8EF7)),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Model spesifik wajib diisi' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── KELUHAN & CATATAN ──
              _sectionTitle('KELUHAN & CATATAN', Icons.report_problem_outlined),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _keluhanController,
                      maxLines: 2,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi keluhan (Dari Pelanggan)',
                        prefixIcon: Icon(Icons.speaker_notes_outlined, color: Color(0xFF4F8EF7)),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Keluhan wajib diisi' : null,
                    ),
                    const Divider(),
                    TextFormField(
                      controller: _catatanController,
                      maxLines: 2,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                      decoration: const InputDecoration(
                        labelText: 'Catatan Teknisi (Opsional)',
                        prefixIcon: Icon(Icons.edit_note, color: Color(0xFF4F8EF7)),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── SPAREPART & BIAYA ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('SPAREPART & JASA', Icons.build_circle_outlined),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF10B981), size: 28),
                    onPressed: _showAddSparepartDialog,
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    if (_spareparts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          'Belum ada item ditambahkan. Tap (+) untuk menambah barang atau jasa servis.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(color: Colors.grey, fontSize: 13),
                        ),
                      ),
                    ..._spareparts.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return ListTile(
                        leading: Icon(
                          item.isJasa ? Icons.handyman : Icons.inventory_2_outlined,
                          color: item.isJasa ? const Color(0xFF10B981) : const Color(0xFF4F8EF7),
                        ),
                        title: Text(item.nama, style: GoogleFonts.inter(color: isDark ? Colors.white : Colors.black)),
                        subtitle: Text(
                          item.isJasa ? 'Keuntungan Jasa' : 'Sparepart',
                          style: GoogleFonts.inter(color: item.isJasa ? const Color(0xFF10B981) : Colors.grey, fontSize: 11),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Rp ${item.harga.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                              style: GoogleFonts.inter(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Color(0xFFEF4444), size: 20),
                              onPressed: () => setState(() => _spareparts.removeAt(idx)),
                            ),
                          ],
                        ),
                      );
                    }),
                    if (_spareparts.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Biaya', style: GoogleFonts.inter(color: Colors.grey, fontWeight: FontWeight.w600)),
                            Text(
                              'Rp ${_totalBiaya.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                              style: GoogleFonts.inter(color: const Color(0xFF4F8EF7), fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── STATUS PENGERJAAN ──
              _sectionTitle('STATUS PENGERJAAN', Icons.track_changes_outlined),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: _statusOptions.map((status) {
                    final color = _statusColor(status);
                    final isSelected = _selectedStatus == status;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedStatus = status),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? color.withOpacity(0.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isSelected ? color : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                        ),
                        child: Row(
                          children: [
                            Radio<String>(
                              value: status,
                              groupValue: _selectedStatus,
                              onChanged: (val) => setState(() => _selectedStatus = val!),
                              activeColor: color,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              status,
                              style: GoogleFonts.inter(
                                color: isSelected ? color : (isDark ? const Color(0xFF94A3B8) : Colors.grey[700]),
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // ── GARANSI (Checkbox) ──
              _sectionTitle('GARANSI', Icons.verified_outlined),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _garansi ? const Color(0xFF10B981) : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                ),
                child: CheckboxListTile(
                  value: _garansi,
                  onChanged: (val) => setState(() => _garansi = val ?? false),
                  title: Text(
                    'Berikan Garansi 30 Hari',
                    style: GoogleFonts.inter(
                      color: _garansi ? const Color(0xFF10B981) : (isDark ? Colors.white : Colors.black),
                      fontWeight: _garansi ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    'Pelanggan mendapatkan garansi servis 30 hari',
                    style: GoogleFonts.inter(color: Colors.grey, fontSize: 12),
                  ),
                  activeColor: const Color(0xFF10B981),
                  checkColor: Colors.white,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 32),

              // ── TOMBOL SIMPAN ──
              _isSaving
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF4F8EF7)))
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitForm,
                        icon: Icon(
                          isEdit ? Icons.save_outlined : Icons.add_circle_outline,
                          color: Colors.white,
                        ),
                        label: Text(
                          isEdit ? 'Update Nota Servis' : 'Simpan Nota Servis',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isEdit ? const Color(0xFF7C3AED) : const Color(0xFF4F8EF7),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
