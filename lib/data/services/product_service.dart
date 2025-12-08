import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../../core/auth_helper.dart';
import '../../core/api_config.dart';

class ProductService {
  static String get baseUrl => '${ApiConfig.resolvedBaseUrl}/api/produk';

  // =========================================================
  // GET PRODUCTS
  // =========================================================
  Future<List<Product>> getProducts() async {
    final token = await AuthHelper.getToken();

    final response = await http.get(
      Uri.parse(baseUrl),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception("Gagal memuat produk");
    }
  }

  // =========================================================
  // ADD PRODUCT
  // =========================================================
  Future<bool> addProduct({
    required File imageFile,
    required String nama,
    required double hargaJual,
    required int stok,
    required String satuan,
  }) async {
    final token = await AuthHelper.getToken();

    var uri = Uri.parse("$baseUrl/add");
    var request = http.MultipartRequest("POST", uri);

    // HEADER TOKEN
    request.headers["Authorization"] = "Bearer $token";

    // FIELDS
    request.fields["nama"] = nama;
    request.fields["hargaJual"] = hargaJual.toString();
    request.fields["stok"] = stok.toString();
    request.fields["satuan"] = satuan;

    // FILE
    request.files.add(
      await http.MultipartFile.fromPath("image", imageFile.path),
    );

    var response = await request.send();

    print("========== ADD PRODUCT ==========");
    print("CODE : ${response.statusCode}");
    print("MSG  : ${response.reasonPhrase}");
    print("================================");

    return response.statusCode == 200 || response.statusCode == 201;
  }

  // =========================================================
  // UPDATE PRODUCT
  // =========================================================
  Future<bool> updateProduct({
    required int id,
    required String nama,
    required double hargaJual,
    required int stok,
    required String satuan,
    File? imageFile,
  }) async {
    final token = await AuthHelper.getToken();

    var uri = Uri.parse("$baseUrl/update/$id");
    var request = http.MultipartRequest("POST", uri);

    request.headers["Authorization"] = "Bearer $token";

    request.fields["nama"] = nama;
    request.fields["hargaJual"] = hargaJual.toString();
    request.fields["stok"] = stok.toString();
    request.fields["satuan"] = satuan;

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath("image", imageFile.path),
      );
    }

    var response = await request.send();

    print("========== UPDATE PRODUCT ==========");
    print("CODE : ${response.statusCode}");
    print("MSG  : ${response.reasonPhrase}");
    print("====================================");

    return response.statusCode == 200;
  }

  // =========================================================
  // DELETE PRODUCT
  // =========================================================
  Future<bool> deleteProduct(int id) async {
    final token = await AuthHelper.getToken();

    final url = Uri.parse("$baseUrl/delete/$id");

    final response = await http.delete(
      url,
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    print("========== DELETE PRODUCT ==========");
    print("CODE : ${response.statusCode}");
    print("BODY : ${response.body}");
    print("====================================");

    return response.statusCode == 200;
  }
}
