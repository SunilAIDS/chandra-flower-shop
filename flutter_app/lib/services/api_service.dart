import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../models/admin_stats.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user.dart';

class ApiService {
  /// API base URL — overridable at build time:
  ///   flutter build apk --dart-define=API_BASE=https://<render-host>/api
  static const String _overrideBase = String.fromEnvironment('API_BASE', defaultValue: '');

  /// Web dev server talks to the local backend. Release web/native builds
  /// default to the Render API so Vercel/Android work out of the box; pass
  ///   --dart-define=API_BASE=...   to override.
  static String get baseUrl => _overrideBase.isNotEmpty
      ? _overrideBase
      : (kReleaseMode ? 'https://chandra-flower-shop-api.onrender.com/api' : 'http://localhost:5000/api');

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<String?> getToken() async {
    return _storage.read(key: 'auth_token');
  }

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  static Future<void> clearToken() async {
    await _storage.delete(key: 'auth_token');
  }

  static Future<Map<String, String>> _headers({String? token, bool auth = false}) async {
    final t = token ?? await getToken();
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth && t != null) {
      headers['Authorization'] = 'Bearer $t';
    }
    return headers;
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    String? token,
    bool auth = false,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (query != null && query.isNotEmpty) {
      final qs = query.entries.map((e) => '${e.key}=${e.value}').join('&');
      uri = Uri.parse('$baseUrl$path?$qs');
    }

    final headers = await _headers(token: token, auth: auth);
    final payload = body == null ? null : jsonEncode(body);

    http.Response response;
    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
      case 'POST':
        response = await http.post(uri, headers: headers, body: payload);
      case 'PUT':
        response = await http.put(uri, headers: headers, body: payload);
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
      default:
        response = await http.get(uri, headers: headers);
    }

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error'] ?? 'Request failed with status ${response.statusCode}');
    }
    return data;
  }

  // ---------- AUTH ----------

  static Future<User> login(String email, String password, String location) async {
    final data = await _request(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password, 'location': location},
    );
    final token = data['token'];
    if (token != null) {
      await saveToken(token);
    }
    return User.fromJson(Map<String, dynamic>.from(data['user']));
  }

  static Future<User> register(String name, String email, String password, String location) async {
    final data = await _request(
      'POST',
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password, 'location': location},
    );
    final token = data['token'];
    if (token != null) {
      await saveToken(token);
    }
    return User.fromJson(Map<String, dynamic>.from(data['user']));
  }

  /// Step 1: request a phone OTP (Twilio SMS). Returns the raw response map,
  /// which includes `devCode` only while SMS is not configured (testing).
  static Future<Map<String, dynamic>> requestPhoneOtp(String phone) async {
    return _request('POST', '/auth/otp/request', body: {'phone': phone});
  }

  /// Step 2: verify OTP -> auto-register/login, saves token.
  static Future<User> verifyPhoneOtp(
    String phone,
    String code, {
    String? name,
    String location = 'salem',
  }) async {
    final data = await _request(
      'POST',
      '/auth/otp/verify',
      body: {
        'phone': phone,
        'code': code,
        if (name != null && name.isNotEmpty) 'name': name,
        'location': location,
      },
    );
    final token = data['token'];
    if (token != null) {
      await saveToken(token);
    }
    return User.fromJson(Map<String, dynamic>.from(data['user']));
  }

  static Future<User> getMe(String token) async {
    final data = await _request('GET', '/auth/me', token: token, auth: true);
    return User.fromJson(Map<String, dynamic>.from(data['user']));
  }

  static Future<User> updateProfile(String token, String name, String location) async {
    final data = await _request(
      'PUT',
      '/auth/profile',
      body: {'name': name, 'location': location},
      token: token,
      auth: true,
    );
    return User.fromJson(Map<String, dynamic>.from(data['user']));
  }

  static Future<void> changePassword(String token, String oldPassword, String newPassword) async {
    await _request(
      'PUT',
      '/auth/password',
      body: {'oldPassword': oldPassword, 'newPassword': newPassword},
      token: token,
      auth: true,
    );
  }

  // ---------- PRODUCTS ----------

  static Future<List<Product>> getProducts({
    String? size,
    String? location,
    String? category,
    String? token,
    bool auth = false,
  }) async {
    final query = <String, String>{};
    if (size != null && size.isNotEmpty) query['size'] = size;
    if (location != null && location.isNotEmpty) query['location'] = location;
    if (category != null && category.isNotEmpty && category.toLowerCase() != 'all') {
      query['category'] = category;
    }

    final data = await _request(
      'GET',
      '/products',
      query: query.isEmpty ? null : query,
      token: token,
      auth: auth,
    );
    final list = (data['products'] ?? []) as List<dynamic>;
    return list.map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  /// Distinct product categories with counts (from backend).
  static Future<List<Map<String, dynamic>>> getCategories({
    String? location,
    String? token,
    bool auth = true,
  }) async {
    final query = <String, String>{};
    if (location != null && location.isNotEmpty) query['location'] = location;
    final data = await _request(
      'GET',
      '/products/categories',
      query: query.isEmpty ? null : query,
      token: token,
      auth: auth,
    );
    final list = (data['categories'] ?? []) as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<Product> getProduct(int id, {String? location, String? token, bool auth = false}) async {
    final data = await _request(
      'GET',
      '/products/$id',
      query: location == null ? null : {'location': location},
      token: token,
      auth: auth,
    );
    return Product.fromJson(Map<String, dynamic>.from(data['product']));
  }

  // ---------- ORDERS ----------

  static Future<List<Order>> getMyOrders(String token) async {
    final data = await _request('GET', '/orders', token: token, auth: true);
    final list = (data['orders'] ?? []) as List<dynamic>;
    return list.map((e) => Order.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  static Future<Order> createOrder(
    String token,
    List<Map<String, int>> items, {
    double discount = 0,
  }) async {
    final data = await _request(
      'POST',
      '/orders',
      body: {'items': items, 'discount': discount},
      token: token,
      auth: true,
    );
    final orderJson = Map<String, dynamic>.from(data['order'] ?? {});
    return Order(
      id: orderJson['id'] ?? 0,
      totalAmount: (orderJson['totalAmount'] ?? orderJson['total_amount'] ?? 0).toDouble(),
      status: orderJson['status'] ?? 'pending',
      location: orderJson['location'] ?? 'salem',
      createdAt: DateTime.tryParse(orderJson['createdAt'] ?? orderJson['created_at'] ?? '') ?? DateTime.now(),
      items: [],
    );
  }

  // ---------- ADMIN ----------

  static Future<AdminStats> getAdminStats(String token) async {
    final data = await _request('GET', '/admin/stats', token: token, auth: true);
    return AdminStats.fromJson(Map<String, dynamic>.from(data));
  }

  static Future<List<Order>> getAllOrders(String token) async {
    final data = await _request('GET', '/admin/orders', token: token, auth: true);
    final list = (data['orders'] ?? []) as List<dynamic>;
    return list.map((e) => Order.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  static Future<List<Product>> getAllProducts(String token) async {
    final data = await _request('GET', '/admin/products', token: token, auth: true);
    final list = (data['products'] ?? []) as List<dynamic>;
    return list.map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  static Future<Product> createProduct(String token, Map<String, dynamic> data) async {
    final res = await _request(
      'POST',
      '/admin/products',
      body: data,
      token: token,
      auth: true,
    );
    return Product.fromJson(Map<String, dynamic>.from(res['product']));
  }

  static Future<void> deleteProduct(String token, int id) async {
    await _request('DELETE', '/admin/products/$id', token: token, auth: true);
  }
}
