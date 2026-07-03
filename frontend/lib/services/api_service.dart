import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/servis_model.dart';

// Endpoint backend Node.js
// - Jika pakai HP fisik: gunakan IP komputer (cek via: ipconfig → IPv4 Address)
// - Jika pakai emulator Android: gunakan 10.0.2.2
// IP saat ini: 192.168.1.8 (update jika ganti jaringan/WiFi)
const String baseUrl = 'http://192.168.1.8:3000/servis';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<ServisModel>> fetchServis() async {
    final response = await _client.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => ServisModel.fromJson(item)).toList();
    }
    throw Exception('Gagal memuat data servis');
  }

  Future<ServisModel> fetchServisById(int id) async {
    final response = await _client.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ServisModel.fromJson(data);
    }
    throw Exception('Data servis tidak ditemukan');
  }

  Future<ServisModel> createServis(ServisModel servis) async {
    final response = await _client.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(servis.toJson()),
    );
    if (response.statusCode == 201) {
      return ServisModel.fromJson(json.decode(response.body));
    }
    throw Exception('Gagal membuat data servis');
  }

  Future<ServisModel> updateServis(ServisModel servis) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/${servis.idServis}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(servis.toJson()),
    );
    if (response.statusCode == 200) {
      return ServisModel.fromJson(json.decode(response.body));
    }
    throw Exception('Gagal memperbarui data servis');
  }

  Future<void> deleteServis(int id) async {
    final response = await _client.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data servis');
    }
  }
}
