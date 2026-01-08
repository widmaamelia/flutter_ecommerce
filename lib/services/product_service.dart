import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  static const String baseUrl = 'http://10.0.2.2:3000';

  // ================= GET ALL PRODUCTS =================
  static Future<List<Product>> getProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/products'));

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body)['data'];
      return data.map((e) => Product.fromJson(e)).toList();
    }

    throw Exception('Failed to load products');
  }

  // ================= CREATE PRODUCT =================
  static Future<bool> createProduct({
    required String name,
    required double price,
    String? description,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'price': price,
        'description': description,
      }),
    );

    return res.statusCode == 200;
  }

  // ================= UPDATE PRODUCT =================
  static Future<bool> updateProduct({
    required int id,
    required String name,
    required double price,
    String? description,
  }) async {
    final res = await http.put(
      Uri.parse('$baseUrl/products/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'price': price,
        'description': description,
      }),
    );

    return res.statusCode == 200;
  }

  // ================= DELETE PRODUCT =================
  static Future<bool> deleteProduct(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
    );

    return res.statusCode == 200;
  }
}
