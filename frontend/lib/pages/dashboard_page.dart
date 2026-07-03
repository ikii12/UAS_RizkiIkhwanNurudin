import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/servis_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'servis_form_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ApiService _apiService = ApiService();
  late Future<List<ServisModel>> _futureServis;
  String _filterStatus = 'Semua';
  DateTimeRange? _filterDateRange;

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
            Text('Hapus Data', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          'Yakin ingin menghapus data servis milik "$nama"?\nTindakan ini tidak bisa dibatalkan.',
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

  Future<void> _showDetailDialog(ServisModel servis) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor(servis.statusPengerjaan);
    final fmt = (double v) => NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(v);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Gradient
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4F8EF7), Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      servis.namaPelanggan,
                      style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${servis.merkPerangkat} ${servis.modelPerangkat}',
                      style: GoogleFonts.inter(fontSize: 13, color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withOpacity(0.6)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_statusIcon(servis.statusPengerjaan), color: statusColor, size: 12),
                          const SizedBox(width: 4),
                          Text(servis.statusPengerjaan, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Body info
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow(Icons.calendar_today_outlined, 'Tanggal', servis.tanggal, isDark),
                    _detailRow(Icons.phone_android, 'No HP', servis.noHp.isEmpty ? '-' : servis.noHp, isDark),
                    _detailRow(Icons.report_problem_outlined, 'Keluhan', servis.keluhan, isDark),
                    if (servis.catatan.isNotEmpty)
                      _detailRow(Icons.edit_note, 'Catatan', servis.catatan, isDark),
                    _detailRow(Icons.verified_outlined, 'Garansi', servis.garansi ? 'Ya (30 hari)' : 'Tidak', isDark),
                    if (servis.spareparts.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text('SPAREPART & JASA', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF94A3B8), letterSpacing: 1)),
                      const SizedBox(height: 8),
                      ...servis.spareparts.map((sp) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              sp.isJasa ? Icons.handyman : Icons.inventory_2_outlined,
                              size: 14,
                              color: sp.isJasa ? const Color(0xFF10B981) : const Color(0xFF4F8EF7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(sp.nama, style: GoogleFonts.inter(fontSize: 13, color: isDark ? Colors.white : Colors.black87))),
                            Text(fmt(sp.harga), style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
                          ],
                        ),
                      )),
                    ],
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Pendapatan', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
                        Text(fmt(servis.totalBiaya), style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16, color: const Color(0xFF4F8EF7))),
                      ],
                    ),
                    if (servis.totalKeuntungan > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Keuntungan Jasa', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF10B981))),
                          Text(fmt(servis.totalKeuntungan), style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14, color: const Color(0xFF10B981))),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Tutup', style: GoogleFonts.inter(color: const Color(0xFF4F8EF7), fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF4F8EF7)),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(label, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF94A3B8))),
          ),
          Expanded(
            child: Text(value, style: GoogleFonts.inter(fontSize: 13, color: isDark ? Colors.white : Colors.black87)),
          ),
        ],
      ),
    );
  }

  Future<void> _showLogoutDialog() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Keluar', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        content: Text('Apakah Anda yakin ingin keluar dari aplikasi?', style: GoogleFonts.inter(color: const Color(0xFF94A3B8))),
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
            child: Text('Keluar', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final auth = Provider.of<AuthService>(context, listen: false);
      await auth.signOut();
    }
  }

  String _formatRp(double value) {
    return NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          boxShadow: [
            if (!isDark) BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: color, size: 14),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(value, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? Colors.white : const Color(0xFF0F172A))),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(String namaDisplay) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        // Header Selamat datang
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4F8EF7), Color(0xFF7C3AED)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.waving_hand, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selamat datang,', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
                  Text(namaDisplay, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Filter Bar (Status + Tanggal)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              // Dropdown status
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filterStatus,
                      dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF4F8EF7), size: 18),
                      style: GoogleFonts.inter(color: isDark ? Colors.white : const Color(0xFF0F172A), fontSize: 12),
                      isExpanded: true,
                      items: _statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) { if (val != null) setState(() => _filterStatus = val); },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Filter tanggal
              GestureDetector(
                onTap: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDateRange: _filterDateRange,
                    builder: (context, child) => Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.dark(primary: Color(0xFF4F8EF7), surface: Color(0xFF1E293B)),
                      ),
                      child: child!,
                    ),
                  );
                  if (picked != null) setState(() => _filterDateRange = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(
                    color: _filterDateRange != null ? const Color(0xFF4F8EF7).withOpacity(0.15) : (isDark ? const Color(0xFF1E293B) : Colors.white),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _filterDateRange != null ? const Color(0xFF4F8EF7) : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.date_range, color: Color(0xFF4F8EF7), size: 16),
                      if (_filterDateRange != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          '${DateFormat('d/M').format(_filterDateRange!.start)}-${DateFormat('d/M').format(_filterDateRange!.end)}',
                          style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF4F8EF7), fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => setState(() => _filterDateRange = null),
                          child: const Icon(Icons.close, size: 14, color: Color(0xFF4F8EF7)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Data List + Stats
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
                        const Icon(Icons.wifi_off_rounded, color: Color(0xFF94A3B8), size: 48),
                        const SizedBox(height: 12),
                        Text('Gagal memuat data. Server nyala?', style: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 14)),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Coba Lagi')),
                      ],
                    ),
                  );
                }

                final allItems = snapshot.data ?? [];

                // Filter by status
                var items = _filterStatus == 'Semua' ? allItems : allItems.where((s) => s.statusPengerjaan == _filterStatus).toList();

                // Filter by date range
                if (_filterDateRange != null) {
                  items = items.where((s) {
                    try {
                      final d = DateFormat('yyyy-MM-dd').parse(s.tanggal);
                      return !d.isBefore(_filterDateRange!.start) && !d.isAfter(_filterDateRange!.end.add(const Duration(days: 1)));
                    } catch (_) { return true; }
                  }).toList();
                }

                // Stats
                final totalPendapatan = items.fold<double>(0, (sum, s) => sum + s.totalBiaya);
                final totalKeuntungan = items.fold<double>(0, (sum, s) => sum + s.totalKeuntungan);

                return CustomScrollView(
                  slivers: [
                    // Stat Cards
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _buildStatCard('Total Nota', '${items.length}', Icons.receipt_long_outlined, const Color(0xFF4F8EF7), isDark),
                                const SizedBox(width: 8),
                                _buildStatCard('Selesai', '${items.where((s) => s.statusPengerjaan == "Selesai").length}', Icons.check_circle_outline, const Color(0xFF10B981), isDark),
                                const SizedBox(width: 8),
                                _buildStatCard('Proses', '${items.where((s) => s.statusPengerjaan == "Dalam Proses").length}', Icons.build_outlined, const Color(0xFFF59E0B), isDark),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _buildStatCard('Total Pendapatan', _formatRp(totalPendapatan), Icons.payments_outlined, const Color(0xFF4F8EF7), isDark),
                                const SizedBox(width: 8),
                                _buildStatCard('Keuntungan Jasa', _formatRp(totalKeuntungan), Icons.trending_up, const Color(0xFF10B981), isDark),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (items.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _filterStatus == 'Semua' && _filterDateRange == null ? Icons.inbox_outlined : Icons.filter_list_off,
                                color: const Color(0xFF334155),
                                size: 56,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _filterStatus == 'Semua' && _filterDateRange == null ? 'Belum ada data servis' : 'Tidak ada data sesuai filter',
                                style: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final servis = items[index];
                            final statusColor = _statusColor(servis.statusPengerjaan);
                            return Container(
                              margin: EdgeInsets.fromLTRB(16, index == 0 ? 0 : 0, 16, 12),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                boxShadow: [
                                  if (!isDark) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4)),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => _showDetailDialog(servis),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(servis.namaPelanggan, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                                                  const SizedBox(height: 2),
                                                  Text('${servis.merkPerangkat} - ${servis.modelPerangkat}', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF94A3B8))),
                                                ],
                                              ),
                                            ),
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
                                                    decoration: BoxDecoration(color: const Color(0xFF4F8EF7).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                                                    child: const Icon(Icons.edit_outlined, color: Color(0xFF4F8EF7), size: 16),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                GestureDetector(
                                                  onTap: () => _showDeleteDialog(servis.idServis, servis.namaPelanggan),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(color: const Color(0xFFEF4444).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                                                    child: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 16),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Container(height: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today_outlined, size: 11, color: Color(0xFF94A3B8)),
                                            const SizedBox(width: 4),
                                            Text(servis.tanggal, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8))),
                                            const SizedBox(width: 10),
                                            if (servis.noHp.isNotEmpty) ...[
                                              const Icon(Icons.phone_android, size: 11, color: Color(0xFF94A3B8)),
                                              const SizedBox(width: 4),
                                              Text(servis.noHp, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8))),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(servis.keluhan, style: GoogleFonts.inter(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : Colors.grey[700]), maxLines: 2, overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: statusColor.withOpacity(0.15),
                                                borderRadius: BorderRadius.circular(20),
                                                border: Border.all(color: statusColor.withOpacity(0.4)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(_statusIcon(servis.statusPengerjaan), color: statusColor, size: 10),
                                                  const SizedBox(width: 4),
                                                  Text(servis.statusPengerjaan, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: statusColor)),
                                                ],
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(_formatRp(servis.totalBiaya), style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF4F8EF7))),
                                          ],
                                        ),
                                        if (servis.totalKeuntungan > 0) ...[
                                          const SizedBox(height: 3),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Text('Jasa: ${_formatRp(servis.totalKeuntungan)}', style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF10B981), fontWeight: FontWeight.w600)),
                                          ),
                                        ],
                                        // Tap hint
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Text('Tap untuk detail ›', style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF64748B))),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: items.length,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final email = auth.user?.email ?? 'Teknisi';
    final namaDisplay = email.split('@')[0];

    return _buildDashboardContent(namaDisplay);
  }
}
