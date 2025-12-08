import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../core/api_config.dart';
import '../../core/auth_helper.dart';
import '../models/laporan_harian.dart';

class LaporanService {
  String get baseUrl => '${ApiConfig.resolvedBaseUrl}/api/laporan';

  String _formatDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  // =========================================================
  // FETCH LAPORAN DARI BACKEND
  // =========================================================
  Future<List<DailyReport>> fetchLaporan({DateTime? tanggal}) async {
    try {
      final token = await AuthHelper.getToken();
      final role = await AuthHelper.getRole();
      final tokoId = await AuthHelper.getTokoId();

      // ================================
      // 1) BANGUN URL DINAMIS
      // ================================
      String url = baseUrl;

      // ADMIN → jangan kirim tokoId
      if (role != "ADMIN" && tokoId != null) {
        url += "?tokoId=$tokoId";
      }

      // Tambahkan filter tanggal jika ada
      if (tanggal != null) {
        url += (url.contains("?") ? "&" : "?") +
            "tanggal=${_formatDate(tanggal)}";
      }

      print("Request URL: $url");

      // ================================
      // 2) REQUEST KE BACKEND
      // ================================
      final resp = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      print("Response Code: ${resp.statusCode}");
      print("Response Body: ${resp.body}");

      if (resp.statusCode != 200) {
        throw Exception("Error ${resp.statusCode}: ${resp.body}");
      }

      final decoded = jsonDecode(resp.body);

      // Backend selalu return LIST laporan harian
      if (decoded is List) {
        return decoded.map((e) => DailyReport.fromJson(e)).toList();
      } else {
        throw Exception("Format backend tidak sesuai (harus LIST)");
      }
    } catch (e) {
      throw Exception("Gagal mengambil laporan: $e");
    }
  }
}
