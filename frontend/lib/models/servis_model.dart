import 'sparepart_model.dart';
import 'package:intl/intl.dart';

class ServisModel {
  final int idServis;
  final String tanggal;
  final String namaPelanggan;
  final String noHp;
  final String merkPerangkat;
  final String modelPerangkat;
  final String keluhan;
  final String catatan;
  final double estimasiBiaya;
  final String statusPengerjaan;
  final bool garansi;
  final List<SparepartItem> spareparts;

  ServisModel({
    required this.idServis,
    required this.tanggal,
    required this.namaPelanggan,
    this.noHp = '',
    required this.merkPerangkat,
    this.modelPerangkat = '',
    required this.keluhan,
    this.catatan = '',
    required this.estimasiBiaya,
    required this.statusPengerjaan,
    this.garansi = false,
    this.spareparts = const [],
  });

  double get totalBiaya => spareparts.fold(0, (sum, item) => sum + item.harga);

  double get totalKeuntungan =>
      spareparts.where((e) => e.isJasa).fold(0, (sum, item) => sum + item.harga);

  factory ServisModel.fromJson(Map<String, dynamic> json) {
    return ServisModel(
      idServis: json['id_servis'] as int,
      tanggal: json['tanggal'] as String? ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
      namaPelanggan: json['nama_pelanggan'] as String,
      noHp: json['no_hp'] as String? ?? '',
      merkPerangkat: json['tipe_perangkat'] as String,
      modelPerangkat: json['model_perangkat'] as String? ?? '',
      keluhan: json['keluhan'] as String,
      catatan: json['catatan'] as String? ?? '',
      estimasiBiaya: (json['estimasi_biaya'] as num).toDouble(),
      statusPengerjaan: json['status_pengerjaan'] as String,
      garansi: (json['garansi'] as int? ?? 0) == 1,
      spareparts: SparepartItem.listFromJson(json['spareparts'] as String? ?? '[]'),
    );
  }

  Map<String, dynamic> toJson() {
    final total = spareparts.isEmpty ? estimasiBiaya : totalBiaya;
    return {
      'tanggal': tanggal,
      'nama_pelanggan': namaPelanggan,
      'no_hp': noHp,
      'tipe_perangkat': merkPerangkat,
      'model_perangkat': modelPerangkat,
      'keluhan': keluhan,
      'catatan': catatan,
      'estimasi_biaya': total,
      'status_pengerjaan': statusPengerjaan,
      'garansi': garansi ? 1 : 0,
      'spareparts': SparepartItem.listToJson(spareparts),
    };
  }
}
