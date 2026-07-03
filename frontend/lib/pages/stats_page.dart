import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/servis_model.dart';
import '../services/api_service.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final ApiService _apiService = ApiService();
  late Future<List<ServisModel>> _futureServis;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _futureServis = _apiService.fetchServis();
  }

  Future<void> _refresh() async {
    setState(() => _loadData());
    await _futureServis;
  }

  String _formatRp(double value) {
    return NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<ServisModel>>(
        future: _futureServis,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('Gagal memuat statistik', style: GoogleFonts.inter()),
                  ElevatedButton(onPressed: _refresh, child: const Text('Coba Lagi')),
                ],
              ),
            );
          }

          final items = snapshot.data ?? [];
          final totalNota = items.length;
          final totalPendapatan = items.fold(0.0, (sum, item) => sum + item.totalBiaya);
          final totalKeuntungan = items.fold(0.0, (sum, item) => sum + item.totalKeuntungan);

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ringkasan Bisnis',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatCard(
                  'Total Pendapatan Kotor',
                  _formatRp(totalPendapatan),
                  Icons.account_balance_wallet_outlined,
                  const Color(0xFF4F8EF7),
                  isDark,
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'Keuntungan Jasa Bersih',
                  _formatRp(totalKeuntungan),
                  Icons.trending_up,
                  const Color(0xFF10B981),
                  isDark,
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'Total Nota Servis',
                  '$totalNota Nota',
                  Icons.receipt_long_outlined,
                  const Color(0xFFF59E0B),
                  isDark,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
