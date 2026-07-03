import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/servis_model.dart';
import '../services/api_service.dart';
import 'servis_form_page.dart';

class NotaListPage extends StatefulWidget {
  const NotaListPage({super.key});

  @override
  State<NotaListPage> createState() => _NotaListPageState();
}

class _NotaListPageState extends State<NotaListPage> {
  final ApiService _apiService = ApiService();
  late Future<List<ServisModel>> _futureServis;
  String _filterStatus = 'Semua';

  final List<String> _statusOptions = [
    'Semua',
    'Menunggu',
    'Dalam Proses',
    'Selesai',
    'Tidak Bisa Diperbaiki',
  ];

  @override
  void initState() {
    super.initState();
    _loadServis();
  }

  void _loadServis() {
    _futureServis = _apiService.fetchServis();
  }

  Future<void> _refresh() async {
    setState(() => _loadServis());
    await _futureServis;
  }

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

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Selesai':
        return Icons.check_circle_outline;
      case 'Dalam Proses':
        return Icons.build_outlined;
      case 'Menunggu':
        return Icons.hourglass_empty_outlined;
      case 'Tidak Bisa Diperbaiki':
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Future<void> _showDeleteDialog(int id, String nama) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 28),
            const SizedBox(width: 10),
            Text(
              'Hapus Data',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          'Yakin ingin menghapus data servis milik "$nama"?\nTindakan ini tidak bisa dibatalkan.',
          style: GoogleFonts.inter(color: isDark ? const Color(0xFF94A3B8) : Colors.grey[700], height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.inter(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Hapus', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _apiService.deleteServis(id);
      _refresh();
    }
  }

  String _formatRp(double value) {
    return NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Dropdown Filter
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                'Filter Status:',
                style: GoogleFonts.inter(
                  color: isDark ? const Color(0xFF94A3B8) : Colors.grey[700],
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filterStatus,
                      dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF4F8EF7)),
                      style: GoogleFonts.inter(
                        color: isDark ? Colors.white : const Color(0xFF0F172A), 
                        fontSize: 13
                      ),
                      isExpanded: true,
                      items: _statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _filterStatus = val);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ListView Data
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF4F8EF7),
            onRefresh: _refresh,
            child: FutureBuilder<List<ServisModel>>(
              future: _futureServis,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF4F8EF7)));
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 48),
                        const SizedBox(height: 12),
                        Text('Gagal memuat data', style: GoogleFonts.inter(color: Colors.grey)),
                        ElevatedButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }
                
                final allItems = snapshot.data ?? [];
                final items = _filterStatus == 'Semua'
                    ? allItems
                    : allItems.where((s) => s.statusPengerjaan == _filterStatus).toList();

                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _filterStatus == 'Semua' ? Icons.inbox_outlined : Icons.filter_list_off,
                          color: Colors.grey,
                          size: 56,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _filterStatus == 'Semua' ? 'Belum ada data servis' : 'Tidak ada servis "$_filterStatus"',
                          style: GoogleFonts.inter(color: Colors.grey, fontSize: 15),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final servis = items[index];
                    final statusColor = _statusColor(servis.statusPengerjaan);
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                        boxShadow: [
                          if (!isDark) BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        servis.namaPelanggan,
                                        style: GoogleFonts.inter(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${servis.merkPerangkat} - ${servis.modelPerangkat}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: isDark ? const Color(0xFF94A3B8) : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Aksi Tombol
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [

                                    GestureDetector(
                                      onTap: () async {
                                        final result = await Navigator.push<bool>(
                                          context,
                                          MaterialPageRoute(builder: (_) => ServisFormPage(servis: servis)),
                                        );
                                        if (result == true) _refresh();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF4F8EF7).withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.edit_outlined, color: Color(0xFF4F8EF7), size: 18),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _showDeleteDialog(servis.idServis, servis.namaPelanggan),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444).withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 18),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(height: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                            const SizedBox(height: 12),
                            
                            // Info Tanggal
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  servis.tanggal,
                                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              servis.keluhan,
                              style: GoogleFonts.inter(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : Colors.grey[700]),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: statusColor.withOpacity(0.4)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(_statusIcon(servis.statusPengerjaan), color: statusColor, size: 12),
                                      const SizedBox(width: 4),
                                      Text(
                                        servis.statusPengerjaan,
                                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatRp(servis.totalBiaya),
                                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF4F8EF7)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
