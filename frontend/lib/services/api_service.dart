import 'dart:convert';

import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:intl/intl.dart';

import 'package:path_provider/path_provider.dart';

import '../models/user.dart';

import '../models/transaction.dart';

class ApiService {
  // ============ KONFIGURASI ============

  // Ganti dengan IP komputer backend Anda

  // Untuk emulator Android gunakan 10.0.2.2

  // Untuk emulator iOS gunakan localhost

  // Untuk HP fisik gunakan IP komputer di jaringan yang sama

  static const String baseUrl =
      'http://127.0.0.1:8000/api'; // Untuk emulator Android

  // static const String baseUrl = 'http://localhost:8000/api'; // Untuk emulator iOS

  // static const String baseUrl = 'http://192.168.1.100:8000/api'; // Untuk HP fisik (ganti dengan IP komputer)

  static const storage = FlutterSecureStorage();

  // ============ AUTHENTICATION ============

  /// Login user

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),

        headers: {'Content-Type': 'application/json'},

        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        // Simpan token dan data user

        await storage.write(key: 'token', value: data['data']['token']);

        await storage.write(
          key: 'user',
          value: jsonEncode(data['data']['user']),
        );
      }

      return data;
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Register user baru

  static Future<Map<String, dynamic>> register({
    required String name,

    required String email,

    required String password,

    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),

        headers: {'Content-Type': 'application/json'},

        body: jsonEncode({
          'name': name,

          'email': email,

          'password': password,

          'password_confirmation': passwordConfirmation,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Logout user

  static Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/logout'),

          headers: {
            'Content-Type': 'application/json',

            'Authorization': 'Bearer $token',
          },
        );
      } catch (e) {
        print('Logout error: $e');
      }
    }

    await storage.deleteAll();
  }

  /// Mendapatkan token yang tersimpan

  static Future<String?> getToken() async {
    return await storage.read(key: 'token');
  }

  /// Mendapatkan data user yang login

  static Future<User?> getUser() async {
    final token = await getToken();

    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return User.fromJson(data['data']);
      }

      return null;
    } catch (e) {
      print('Get user error: $e');

      return null;
    }
  }

  /// Update profil user

  static Future<Map<String, dynamic>> updateProfile({
    String? name,

    String? email,

    String? password,
  }) async {
    final token = await getToken();

    if (token == null)
      return {'success': false, 'message': 'Token tidak ditemukan'};

    final body = <String, dynamic>{};

    if (name != null) body['name'] = name;

    if (email != null) body['email'] = email;

    if (password != null) body['password'] = password;

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },

        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['data']['user'] != null) {
        await storage.write(
          key: 'user',
          value: jsonEncode(data['data']['user']),
        );
      }

      return data;
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ============ DASHBOARD ============

  /// Mendapatkan data dashboard (saldo, pemasukan, pengeluaran, grafik)

  static Future<Map<String, dynamic>> getDashboard() async {
    final token = await getToken();

    if (token == null)
      return {'success': false, 'message': 'Token tidak ditemukan'};

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ============ TRANSAKSI CRUD ============

  /// Mendapatkan semua transaksi user

  static Future<List<Transaction>> getTransactions() async {
    final token = await getToken();

    if (token == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/transactions'),

        headers: {
          'Content-Type': 'application/json',

          'Accept': 'application/json',

          'Authorization': 'Bearer $token',
        },
      );

      print('Fetch transactions status: ${response.statusCode}');

      print('Fetch transactions body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        dynamic rawList = data['data'];

        if (rawList is Map && rawList.containsKey('data')) {
          rawList = rawList['data'];
        }

        if (rawList is List) {
          try {
            return rawList.map((json) => Transaction.fromJson(json)).toList();
          } catch (e) {
            print('Parsing Error: $e');

            return [];
          }
        }
      }

      return [];
    } catch (e) {
      print('Get transactions error: $e');

      return [];
    }
  }

  /// Mendapatkan detail transaksi berdasarkan ID

  static Future<Transaction?> getTransactionById(int id) async {
    final token = await getToken();

    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/transactions/$id'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return Transaction.fromJson(data['data']);
      }

      return null;
    } catch (e) {
      print('Get transaction by id error: $e');

      return null;
    }
  }

  /// Menambah transaksi baru (dengan AI auto-category)

  static Future<Map<String, dynamic>> addTransaction({
    required String title,

    required double amount,

    required String type, // 'income' atau 'expense'

    required DateTime date,

    String? category,

    String? note,
  }) async {
    final token = await getToken();

    if (token == null)
      return {'success': false, 'message': 'Token tidak ditemukan'};

    final body = {
      'title': title,

      'amount': amount,

      'type': type,

      // send date as YYYY-MM-DD to match Laravel expectations
      'date': date.toIso8601String().split('T')[0],

      if (category != null) 'category': category,

      if (note != null) 'note': note,
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/transactions'),

        headers: {
          'Content-Type': 'application/json',

          'Accept': 'application/json',

          'Authorization': 'Bearer $token',
        },

        body: jsonEncode(body),
      );

      // Debug output to inspect Laravel validation / error pages

      print('Status: ${response.statusCode}');

      print('Body: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Update transaksi

  static Future<Map<String, dynamic>> updateTransaction({
    required int id,

    String? title,

    double? amount,

    String? type,

    String? category,

    DateTime? date,

    String? note,
  }) async {
    final token = await getToken();

    if (token == null)
      return {'success': false, 'message': 'Token tidak ditemukan'};

    final body = <String, dynamic>{};

    if (title != null) body['title'] = title;

    if (amount != null) body['amount'] = amount;

    if (type != null) body['type'] = type;

    if (category != null) body['category'] = category;

    if (date != null) body['date'] = DateFormat('yyyy-MM-dd').format(date);

    if (note != null) body['note'] = note;

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/transactions/$id'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },

        body: jsonEncode(body),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Hapus transaksi

  static Future<Map<String, dynamic>> deleteTransaction(int id) async {
    final token = await getToken();

    if (token == null)
      return {'success': false, 'message': 'Token tidak ditemukan'};

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/transactions/$id'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Hapus semua transaksi user

  static Future<Map<String, dynamic>> deleteAllTransactions() async {
    final token = await getToken();

    if (token == null)
      return {'success': false, 'message': 'Token tidak ditemukan'};

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/transactions/all'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ============ BUDGET / TARGET ============

  /// Mendapatkan target harian (daily budget)
  // Di dalam file api_service.dart

  // Di api_service.dart

  // ============ BUDGET / TARGET ============

  /// Mendapatkan status budget harian (target)
  static Future<Map<String, dynamic>> getBudgetStatus() async {
    try {
      final token = await getToken();
      print('getBudgetStatus - Token: $token');

      if (token == null) {
        print('getBudgetStatus - Token null');
        return {'success': false, 'message': 'Token tidak ditemukan'};
      }

      // HAPUS '/api' dari URL karena baseUrl sudah mengandung /api
      final url = '$baseUrl/budget/status';
      print('getBudgetStatus - URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('getBudgetStatus - Status Code: ${response.statusCode}');
      print('getBudgetStatus - Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('getBudgetStatus - Success: $data');
        return data;
      } else {
        print('getBudgetStatus - Error: ${response.statusCode}');
        return {
          'success': false,
          'message':
              'Gagal mengambil data budget status (${response.statusCode})',
          'body': response.body,
        };
      }
    } catch (e) {
      print('getBudgetStatus - Exception: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Menyimpan target harian (daily budget)
  static Future<Map<String, dynamic>> setDailyBudget(int amount) async {
    try {
      final token = await getToken();
      print('setDailyBudget - Token: $token');
      print('setDailyBudget - Amount: $amount');

      if (token == null) {
        print('setDailyBudget - Token null');
        return {'success': false, 'message': 'Token tidak ditemukan'};
      }

      // HAPUS '/api' dari URL karena baseUrl sudah mengandung /api
      final url = '$baseUrl/budget';
      print('setDailyBudget - URL: $url');

      final body = jsonEncode({'daily_budget': amount});
      print('setDailyBudget - Body: $body');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      print('setDailyBudget - Status Code: ${response.statusCode}');
      print('setDailyBudget - Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('setDailyBudget - Success: $data');
        return data;
      } else {
        print('setDailyBudget - Error: ${response.statusCode}');
        return {
          'success': false,
          'message': 'Gagal menyimpan budget (${response.statusCode})',
          'body': response.body,
        };
      }
    } catch (e) {
      print('setDailyBudget - Exception: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ============ AI DETECTION ============

  /// Mendeteksi kategori dari judul transaksi (AI)

  static Future<Map<String, dynamic>> detectCategory(
    String title,
    String type,
  ) async {
    final token = await getToken();

    if (token == null)
      return {'success': false, 'message': 'Token tidak ditemukan'};

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/ai/detect'),

        headers: {
          'Content-Type': 'application/json',

          'Authorization': 'Bearer $token',
        },

        body: jsonEncode({'title': title, 'type': type}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ============ EXPORT DATA ============

  /// Export data ke PDF

  static Future<String?> exportPdf({
    required DateTime startDate,

    required DateTime endDate,
  }) async {
    final token = await getToken();

    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/export/pdf?start_date=${DateFormat('yyyy-MM-dd').format(startDate)}&end_date=${DateFormat('yyyy-MM-dd').format(endDate)}',
        ),

        headers: {
          'Authorization': 'Bearer $token',

          'Accept': 'application/pdf',
        },
      );

      if (response.statusCode == 200) {
        // Simpan file ke storage

        final dir = await getApplicationDocumentsDirectory();

        final fileName =
            'monivora_report_${DateFormat('yyyyMMdd').format(startDate)}_to_${DateFormat('yyyyMMdd').format(endDate)}.pdf';

        final file = File('${dir.path}/$fileName');

        await file.writeAsBytes(response.bodyBytes);

        return file.path;
      }

      return null;
    } catch (e) {
      print('Export PDF error: $e');

      return null;
    }
  }

  /// Export data ke Excel

  static Future<String?> exportExcel({
    required DateTime startDate,

    required DateTime endDate,
  }) async {
    final token = await getToken();

    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/export/excel?start_date=${DateFormat('yyyy-MM-dd').format(startDate)}&end_date=${DateFormat('yyyy-MM-dd').format(endDate)}',
        ),

        headers: {
          'Authorization': 'Bearer $token',

          'Accept':
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        },
      );

      if (response.statusCode == 200) {
        // Simpan file ke storage

        final dir = await getApplicationDocumentsDirectory();

        final fileName =
            'monivora_report_${DateFormat('yyyyMMdd').format(startDate)}_to_${DateFormat('yyyyMMdd').format(endDate)}.xlsx';

        final file = File('${dir.path}/$fileName');

        await file.writeAsBytes(response.bodyBytes);

        return file.path;
      }

      return null;
    } catch (e) {
      print('Export Excel error: $e');

      return null;
    }
  }

  /// Export data ke CSV

  static Future<String?> exportCsv({
    required DateTime startDate,

    required DateTime endDate,
  }) async {
    final token = await getToken();

    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/reports/export/csv?start_date=${DateFormat('yyyy-MM-dd').format(startDate)}&end_date=${DateFormat('yyyy-MM-dd').format(endDate)}',
        ),

        headers: {'Authorization': 'Bearer $token', 'Accept': 'text/csv'},
      );

      if (response.statusCode == 200) {
        // Simpan file ke storage

        final dir = await getApplicationDocumentsDirectory();

        final fileName =
            'monivora_report_${DateFormat('yyyyMMdd').format(startDate)}_to_${DateFormat('yyyyMMdd').format(endDate)}.csv';

        final file = File('${dir.path}/$fileName');

        await file.writeAsString(response.body);

        return file.path;
      }

      return null;
    } catch (e) {
      print('Export CSV error: $e');

      return null;
    }
  }

  // ============ NOTIFICATIONS ============

  static Future<Map<String, dynamic>> getNotifications() async {
    final token = await getToken();
    if (token == null) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> markNotificationRead({
    int? notificationId,
  }) async {
    final token = await getToken();
    if (token == null) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    try {
      final body = notificationId != null
          ? {'notification_id': notificationId}
          : {};

      final response = await http.post(
        Uri.parse('$baseUrl/notifications/mark-read'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> deleteNotification(int id) async {
    final token = await getToken();
    if (token == null) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/notifications/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> deleteAllNotifications() async {
    final token = await getToken();
    if (token == null) {
      return {'success': false, 'message': 'Token tidak ditemukan'};
    }

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
