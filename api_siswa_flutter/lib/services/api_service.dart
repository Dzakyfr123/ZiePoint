import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/siswa.dart';

class ApiService {
  // Ganti sesuai kondisi kamu
  static const String baseUrl = 'http://localhost:3000';

  // GET semua siswa
  static Future<List<Siswa>> getSiswa() async {
    final response = await http.get(Uri.parse('$baseUrl/siswa'));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Siswa.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data');
  }

  // POST tambah siswa baru
  static Future<void> addSiswa(Siswa siswa) async {
    final response = await http.post(
      Uri.parse('$baseUrl/siswa'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(siswa.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menambah data');
    }
  }

  // PUT update siswa
  static Future<void> updateSiswa(int id, Siswa siswa) async {
    final response = await http.put(
      Uri.parse('$baseUrl/siswa/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(siswa.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal mengupdate data');
    }
  }

  // DELETE hapus siswa
  static Future<void> deleteSiswa(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/siswa/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data');
    }
  }
}