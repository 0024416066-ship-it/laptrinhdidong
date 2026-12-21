import 'dart:convert';

import 'package:http/http.dart' as http;

import 'fact_model.dart';

class ApiService {
  static Future<String> getRandomFact() async {
    final response = await http.get(Uri.parse('https://catfact.ninja/fact'));

    if (response.statusCode != 200) {
      throw Exception('Không lấy được dữ liệu. Thử làm mới.');
    }

    final fact = Fact.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    return fact.fact;
  }

  static Future<void> registerAPI(
    String name,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('https://reqres.in/api/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    _checkAuthResponse(response.statusCode, response.body);
  }

  static Future<void> loginAPI(String email, String password) async {
    final response = await http.post(
      Uri.parse('https://reqres.in/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    _checkAuthResponse(response.statusCode, response.body);
  }

  static void _checkAuthResponse(int statusCode, String body) {
    Map<String, dynamic> result = {};
    try {
      result = jsonDecode(body) as Map<String, dynamic>;
    } on FormatException {
      result = {};
    }

    if (statusCode < 200 || statusCode >= 300 || result['token'] == null) {
      final message = result['error']?.toString();
      throw Exception(
        message == null || message.isEmpty
            ? 'Yêu cầu thất bại. Kiểm tra kết nối và thử lại.'
            : message,
      );
    }
  }
}
