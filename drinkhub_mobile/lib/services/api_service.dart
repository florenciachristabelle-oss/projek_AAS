
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }

    return 'http://127.0.0.1:5000/api';
  }

  // TOKEN

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('user');
  }

  // USER DATA

  static Future<void> saveUser(
    Map<String, dynamic> user,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'user',
      jsonEncode(user),
    );
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('user');

    if (user == null) return null;

    try {
      return Map<String, dynamic>.from(
        jsonDecode(user),
      );
    } catch (_) {
      return null;
    }
  }

  // LOGOUT

  static Future<void> logout() async {
    await clearToken();
  }

  // HEADERS

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    return {
      ...await _headers(),
      'Content-Type': 'application/json',
    };
  }

  // DECODE RESPONSE

  static dynamic _decodeResponse(http.Response response) {
    dynamic data;

    try {
      data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : {};
    } catch (_) {
      data = {};
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data is Map && data['message'] != null
          ? data['message'].toString()
          : 'Terjadi kesalahan pada server (${response.statusCode})',
    );
  }

  // EXTRACT LIST

  static List<dynamic> _extractList(dynamic response) {
    if (response is List) {
      return response;
    }

    if (response is Map) {
      if (response['data'] is List) {
        return response['data'];
      }

      if (response['products'] is List) {
        return response['products'];
      }

      if (response['categories'] is List) {
        return response['categories'];
      }

      if (response['carts'] is List) {
        return response['carts'];
      }

      if (response['orders'] is List) {
        return response['orders'];
      }
    }

    return [];
  }

  // LOGIN

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = _decodeResponse(response);

    if (data is! Map) {
      throw Exception('Format respons login tidak valid');
    }

    final result = Map<String, dynamic>.from(data);

    final token = result['token'] ??
        result['accessToken'] ??
        (result['data'] is Map
            ? result['data']['token']
            : null);

    if (token == null) {
      throw Exception('Token login tidak ditemukan');
    }

    await saveToken(token.toString());

    final user = result['user'] ??
        (result['data'] is Map
            ? result['data']['user']
            : null);

    if (user is Map) {
      await saveUser(
        Map<String, dynamic>.from(user),
      );
    }

    return result;
  }

  // REGISTER

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final data = _decodeResponse(response);

    if (data is! Map) {
      throw Exception('Format respons registrasi tidak valid');
    }

    final result = Map<String, dynamic>.from(data);

    final token = result['token'];

    if (token != null) {
      await saveToken(token.toString());
    }

    final user = result['user'];

    if (user is Map) {
      await saveUser(
        Map<String, dynamic>.from(user),
      );
    }

    return result;
  }

  // GET PRODUCTS

  static Future<List<dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: await _headers(),
    );

    return _extractList(
      _decodeResponse(response),
    );
  }

  // GET PRODUCT BY ID

  static Future<Map<String, dynamic>> getProductById(
    int id,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/$id'),
      headers: await _headers(),
    );

    final data = _decodeResponse(response);

    if (data is Map && data['data'] is Map) {
      return Map<String, dynamic>.from(data['data']);
    }

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception('Data produk tidak valid');
  }

  // CREATE PRODUCT

  static Future<void> createProduct({
    required String name,
    required int categoryId,
    required int price,
    required int stock,
    File? image,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/products'),
    );

    request.headers.addAll(await _headers());

    request.fields.addAll({
      'name': name,
      'category_id': categoryId.toString(),
      'price': price.toString(),
      'stock': stock.toString(),
    });

    if (image != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
        ),
      );
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    _decodeResponse(response);
  }

  // UPDATE PRODUCT

  static Future<void> updateProduct({
    required int id,
    required String name,
    required int categoryId,
    required int price,
    required int stock,
    File? image,
  }) async {
    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('$baseUrl/products/$id'),
    );

    request.headers.addAll(await _headers());

    request.fields.addAll({
      'name': name,
      'category_id': categoryId.toString(),
      'price': price.toString(),
      'stock': stock.toString(),
    });

    if (image != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
        ),
      );
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    _decodeResponse(response);
  }

  // DELETE PRODUCT

  static Future<void> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: await _headers(),
    );

    _decodeResponse(response);
  }

  // GET CATEGORIES

  static Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: await _headers(),
    );

    return _extractList(
      _decodeResponse(response),
    );
  }

  // CREATE CATEGORY

  static Future<void> createCategory({
    required String name,
    String? description,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: await _jsonHeaders(),
      body: jsonEncode({
        'name': name,
        'description': description,
      }),
    );

    _decodeResponse(response);
  }

  // UPDATE CATEGORY

  static Future<void> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/categories/$id'),
      headers: await _jsonHeaders(),
      body: jsonEncode({
        'name': name,
        'description': description,
      }),
    );

    _decodeResponse(response);
  }

  // DELETE CATEGORY

  static Future<void> deleteCategory(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: await _headers(),
    );

    _decodeResponse(response);
  }

  // GET CART

  static Future<List<dynamic>> getCart() async {
    final response = await http.get(
      Uri.parse('$baseUrl/carts'),
      headers: await _headers(),
    );

    return _extractList(
      _decodeResponse(response),
    );
  }

  // ADD TO CART

  static Future<void> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/carts'),
      headers: await _jsonHeaders(),
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
      }),
    );

    _decodeResponse(response);
  }

  // UPDATE CART

  static Future<void> updateCart({
    required int id,
    required int quantity,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/carts/$id'),
      headers: await _jsonHeaders(),
      body: jsonEncode({
        'quantity': quantity,
      }),
    );

    _decodeResponse(response);
  }

  // DELETE CART

  static Future<void> deleteCart(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/carts/$id'),
      headers: await _headers(),
    );

    _decodeResponse(response);
  }

  // CHECKOUT

  static Future<Map<String, dynamic>> checkout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders/checkout'),
      headers: await _jsonHeaders(),
    );

    final data = _decodeResponse(response);

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception('Respons checkout tidak valid');
  }

  // GET ORDER HISTORY

  static Future<List<dynamic>> getOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: await _headers(),
    );

    return _extractList(
      _decodeResponse(response),
    );
  }

  // GET PROFILE

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/profile'),
      headers: await _headers(),
    );

    final data = _decodeResponse(response);

    if (data is Map && data['user'] is Map) {
      return Map<String, dynamic>.from(data['user']);
    }

    if (data is Map && data['data'] is Map) {
      return Map<String, dynamic>.from(data['data']);
    }

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception('Data profil tidak valid');
  }
}
