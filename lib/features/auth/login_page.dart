import 'package:flutter/material.dart';
import '../../core/api/api_service.dart';
import '../../core/utils/storage.dart';
import '../../widgets/input_field.dart';
import '../../widgets/primary_button.dart';
import 'register_page.dart';
import '../attendance/attendance_page.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  void login() async {
     try {
    final res = await ApiService.login(email.text, password.text);
    await Storage.saveToken(res['token']);

    // 🔥 PINDAH HALAMAN
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const AttendancePage(),
      ),
    );
  } catch (_) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Login gagal')),
    );
  }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Login',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            InputField(label: 'Email', controller: email),
            InputField(
                label: 'Password', controller: password, obscure: true),
            PrimaryButton(text: 'Login', onPressed: login),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                );
              },
              child: const Text('Belum punya akun? Daftar'),
            )
          ],
        ),
      ),
    );
  } 
}
