import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../utils/storage.dart';

class ApiService {
  static const String baseUrl = 'http://10.10.30.32:3000/api';

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Login gagal');
    }
  }

  static Future<void> register(
      String name, String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Registrasi gagal');
    }
  }

  static Future<void> submitAttendance({
    required File photo,
    required double latitude,
    required double longitude,
  }) async {
    final token = await Storage.getToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/attendance'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['latitude'] = latitude.toString();
    request.fields['longitude'] = longitude.toString();

    request.files.add(
      await http.MultipartFile.fromPath(
        'photo',
        photo.path,
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    final response = await request.send();

    if (response.statusCode != 200) {
      throw Exception('Gagal mengirim absensi');
    }
  }

  static Future<List<dynamic>> getAttendanceHistory() async {
  final token = await Storage.getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/attendance/history'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        throw Exception('Gagal mengambil riwayat absensi');
      }
    }
}
