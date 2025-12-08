import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../../core/api_config.dart';     // ✅ WAJIB
import '../models/login_request.dart';
import '../models/login_response.dart';

class AuthService {
  // Base URL backend
  final String baseUrl = ApiConfig.resolvedBaseUrl;

  //---------------------------------------------------------------------------
  // LOGIN
  //---------------------------------------------------------------------------
  Future<LoginResponse> login(LoginRequest request) async {
    final url = Uri.parse('$baseUrl/api/login');   // ✅ perbaikan URL

    print("POST Login ke: $url");
    print("Body: username=${request.username}, password=******");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(request.toJson()),
    );

    print("Status Code: ${response.statusCode}");
    print("Raw Body: ${response.body}");

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      String token = data['token'];

      // Decode JWT
      Map<String, dynamic> decoded = JwtDecoder.decode(token);
      String role = decoded['role'] ?? "";

      // Simpan token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("jwt_token", token);
      await prefs.setString("role", role);
      await prefs.setString("username", request.username);

      return LoginResponse(
        token: token,
        role: role,
        message: data['message'] ?? 'Login berhasil',
      );
    }

    // LOGIN GAGAL
    return LoginResponse(
      token: "",
      role: "",
      message: data['message'] ?? 'Login gagal',
    );
  }

  //---------------------------------------------------------------------------
  // RESET PASSWORD
  //---------------------------------------------------------------------------
  Future<bool> resetPassword(String phone, String newPassword) async {
    final url = Uri.parse('$baseUrl/api/auth/reset-password');   // ✅ FIX URL

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "phone": phone,
        "newPassword": newPassword,
      }),
    );

    print("POST Reset Password ke: $url");
    print("Status: ${response.statusCode}");
    print("Body: ${response.body}");

    return response.statusCode == 200;
  }
}
