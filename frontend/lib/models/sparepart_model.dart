import 'dart:convert';

class SparepartItem {
  final String nama;
  final double harga;

  SparepartItem({required this.nama, required this.harga});

  /// Otomatis terdeteksi sebagai jasa jika nama mengandung kata "jasa"
  bool get isJasa => nama.toLowerCase().contains('jasa');

  Map<String, dynamic> toJson() => {'nama': nama, 'harga': harga};

  factory SparepartItem.fromJson(Map<String, dynamic> json) => SparepartItem(
        nama: json['nama'] as String,
        harga: (json['harga'] as num).toDouble(),
      );

  static List<SparepartItem> listFromJson(String jsonStr) {
    if (jsonStr.isEmpty || jsonStr == '[]') return [];
    try {
      final List<dynamic> list = json.decode(jsonStr);
      return list.map((e) => SparepartItem.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static String listToJson(List<SparepartItem> items) {
    return json.encode(items.map((e) => e.toJson()).toList());
  }
}
