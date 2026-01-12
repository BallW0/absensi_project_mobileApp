import 'package:flutter/material.dart';
import '../../core/api/api_service.dart';
import '../../widgets/input_field.dart';
import '../../widgets/primary_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  void register() async {
    try {
      await ApiService.register(name.text, email.text, password.text);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Registrasi berhasil')));
      Navigator.pop(context);
    } catch (_) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Registrasi gagal')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            InputField(label: 'Nama', controller: name),
            InputField(label: 'Email', controller: email),
            InputField(
                label: 'Password', controller: password, obscure: true),
            const SizedBox(height: 20),
            PrimaryButton(text: 'Daftar', onPressed: register),
          ],
        ),
      ),
    );
  }
}
