import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../utils/storage.dart';

class ApiService {
  static const String baseUrl = 'http://10.10.30.32:3000/api';

  // --- AUTH ---

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Login gagal: ${res.body}');
    }
  }

  static Future<void> register(String name, String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Registrasi gagal: ${res.body}');
    }
  }

  // --- ATTENDANCE CORE LOGIC ---

  static Future<void> checkIn(File photo, double latitude, double longitude) async {
    await _sendAttendance(photo, latitude, longitude, 'CHECK_IN');
  }

  static Future<void> checkOut(File photo, double latitude, double longitude) async {
    await _sendAttendance(photo, latitude, longitude, 'CHECK_OUT');
  }

  /// Private helper agar kode tidak duplikat antara checkIn dan checkOut
  static Future<void> _sendAttendance(File photo, double latitude, double longitude, String type) async {
    try {
      final token = await Storage.getToken();
      final url = Uri.parse('$baseUrl/attendance');

      final request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';
      
      // Fields
      request.fields['type'] = type;
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();

      // File
      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          photo.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // Debugging log
      print("--- LOG $type ---");
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("$type Berhasil");
      } else {
        String serverMessage;
        try {
          final Map<String, dynamic> data = jsonDecode(response.body);
          serverMessage = data['message'] ?? data['error'] ?? response.body;
        } catch (e) {
          serverMessage = response.body;
        }
        throw "Gagal ($type): $serverMessage";
      }
    } catch (e) {
      print("DEBUG ERROR $type: $e");
      rethrow;
    }
  }

  // --- HISTORY & TODAY ---

  static Future<List<dynamic>> getAttendanceHistory() async {
    final token = await Storage.getToken();
    final res = await http.get(
      Uri.parse('$baseUrl/attendance/history'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Gagal mengambil riwayat absensi');
    }
  }

  static Future<Map<String, dynamic>> getTodayAttendance() async {
    final token = await Storage.getToken();
    final res = await http.get(
      Uri.parse('$baseUrl/attendance/today'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Gagal mengambil absensi hari ini');
    }
  }
}
