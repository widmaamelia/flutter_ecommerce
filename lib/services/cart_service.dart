import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cart_item.dart';

class CartService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  /// ADD TO CART (langsung kirim qty, backend auto increment)
  static Future<bool> addToCart({
    required int userId,
    required int productId,
    int quantity = 1,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/carts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'product_id': productId,
          'quantity': quantity,
        }),
      );

      return res.statusCode == 200;
    } catch (e) {
      print('addToCart error: $e');
      return false;
    }
  }

  /// GET CART
  static Future<Map<String, dynamic>> getCart(int userId) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/carts/$userId'),
      );

      if (res.statusCode != 200) {
        return {'items': <CartItem>[], 'total': 0};
      }

      final data = jsonDecode(res.body);

      final items = (data['items'] as List)
          .map((e) => CartItem.fromJson(e))
          .toList();

      return {
        'items': items,
        'total': data['total'],
      };
    } catch (e) {
      print('getCart error: $e');
      return {'items': <CartItem>[], 'total': 0};
    }
  }

  /// UPDATE QTY / REMOVE ITEM
  /// qty = 0 → item dihapus
  static Future<bool> updateCartItem({
    required int userId,
    required int productId,
    required int quantity,
  }) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/carts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'product_id': productId,
          'quantity': quantity,
        }),
      );

      return res.statusCode == 200;
    } catch (e) {
      print('updateCartItem error: $e');
      return false;
    }
  }

  /// CLEAR CART
  static Future<bool> clearCart(int userId) async {
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/carts/$userId'),
      );
      return res.statusCode == 200;
    } catch (e) {
      print('clearCart error: $e');
      return false;
    }
  }
}
