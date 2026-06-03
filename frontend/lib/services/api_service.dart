import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/apartment.dart';
import '../models/supplier.dart';
import '../models/monthly_bill.dart';
import '../models/app_settings.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000';

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static void _checkResponse(http.Response res) {
    if (res.statusCode >= 400) {
      final body = jsonDecode(res.body);
      throw Exception(body['detail'] ?? 'Eroare server: ${res.statusCode}');
    }
  }

  // ── Auth ──────────────────────────────────────────────────────────────────

  static Future<String> login(String username, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    _checkResponse(res);
    final data = jsonDecode(res.body);
    final token = data['access_token'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
    return token;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
  }

  static Future<bool> isLoggedIn() async {
    final token = await _getToken();
    return token != null;
  }

  // ── Apartments ────────────────────────────────────────────────────────────

  static Future<List<Apartment>> getApartments() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/apartments'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => Apartment.fromJson(e)).toList();
  }

  static Future<Apartment> createApartment(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/apartments'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
    return Apartment.fromJson(jsonDecode(res.body));
  }

  static Future<Apartment> updateApartment(int id, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/apartments/$id'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
    return Apartment.fromJson(jsonDecode(res.body));
  }

  static Future<void> deleteApartment(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/apartments/$id'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
  }

  // ── Suppliers ─────────────────────────────────────────────────────────────

  static Future<List<Supplier>> getSuppliers() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/suppliers'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => Supplier.fromJson(e)).toList();
  }

  static Future<Supplier> createSupplier(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/suppliers'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
    return Supplier.fromJson(jsonDecode(res.body));
  }

  static Future<Supplier> updateSupplier(int id, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/suppliers/$id'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
    return Supplier.fromJson(jsonDecode(res.body));
  }

  static Future<void> deleteSupplier(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/suppliers/$id'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
  }

  // ── Water Index ───────────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getWaterIndexes(int month, int year) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/invoices/water?month=$month&year=$year'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
    final List data = jsonDecode(res.body);
    return data.cast<Map<String, dynamic>>();
  }

  static Future<void> upsertWaterIndex(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/invoices/water'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
  }

  // ── Gas Invoice ───────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> getGasInvoice(int month, int year) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/invoices/gas?month=$month&year=$year'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
    return jsonDecode(res.body);
  }

  static Future<void> upsertGasInvoice(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/invoices/gas'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
  }

  // ── Bills ─────────────────────────────────────────────────────────────────

  static Future<List<MonthlyBill>> generateBills(int month, int year) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/invoices/generate'),
      headers: await _authHeaders(),
      body: jsonEncode({'month': month, 'year': year}),
    );
    _checkResponse(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => MonthlyBill.fromJson(e)).toList();
  }

  static Future<List<MonthlyBill>> getBills(int month, int year) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/invoices/bills?month=$month&year=$year'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => MonthlyBill.fromJson(e)).toList();
  }

  static Future<MonthlyBill> updateBill(int id, Map<String, dynamic> body) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/invoices/bills/$id'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
    return MonthlyBill.fromJson(jsonDecode(res.body));
  }

  static Future<Uint8List> exportExcel(int month, int year) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/invoices/export/excel?month=$month&year=$year'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
    return res.bodyBytes;
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  static Future<AppSettings> getSettings() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/settings'),
      headers: await _authHeaders(),
    );
    _checkResponse(res);
    return AppSettings.fromJson(jsonDecode(res.body));
  }

  static Future<AppSettings> updateSettings(Map<String, dynamic> body) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/settings'),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _checkResponse(res);
    return AppSettings.fromJson(jsonDecode(res.body));
  }
}
