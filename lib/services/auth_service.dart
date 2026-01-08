import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // BASE URL (tidak pakai const)
  static String baseUrl = 'http://10.0.2.2:4000';

  // =====================
  // SIMPAN TOKEN
  // =====================
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // =====================
  // REGISTER
  // =====================
  static Future<bool> register(
    String name,
    String email,
    String password,
    String role,
  ) async {
    final response = await http.post(
      Uri.parse(baseUrl + '/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'role': role, // admin / customer
      }),
    );

    return response.statusCode == 200;
  }

  // =====================
  // LOGIN
  // =====================
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse(baseUrl + '/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final token = body['data']['token'];
      final role = body['data']['role'];

      await saveToken(token);

      return {
        'token': token,
        'role': role,
      };
    }
    return null;
  }

  // =====================
  // GET PROFILE
  // =====================
  static Future<Map<String, dynamic>?> getProfile() async {
    final token = await getToken();
    if (token == null) return null;

    final response = await http.get(
      Uri.parse(baseUrl + '/users/me'),
      headers: {
        'Authorization': 'Bearer ' + token,
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)['data'];
    }
    return null;
  }

  // =====================
  // GET ALL USERS (ADMIN)
  // =====================
  static Future<List<dynamic>> getAllUsers() async {
    final token = await getToken();
    if (token == null) {
      throw Exception('Token tidak ditemukan');
    }

    final response = await http.get(
      Uri.parse(baseUrl + '/users'),
      headers: {
        'Authorization': 'Bearer ' + token,
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)['data'];
    } else {
      throw Exception('Akses ditolak (Admin only)');
    }
  }

  // =====================
  // LOGOUT
  // =====================
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
