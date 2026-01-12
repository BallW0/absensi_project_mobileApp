import 'package:flutter/material.dart';
import '../../features/auth/login_page.dart';
import 'storage.dart';

class AuthHelper {
  static Future<void> logout(BuildContext context) async {
    await Storage.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false, // hapus semua halaman sebelumnya
    );
  }
}
