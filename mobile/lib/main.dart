import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'config.dart';

void main() => runApp(const NansolixApp());

const bg = Color(0xFF0B1020);
const panel = Color(0xFF151D32);
const accent = Color(0xFF6478FF);

class NansolixApp extends StatelessWidget {
  const NansolixApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NANSOLIX CONNECT',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    ),
    home: const AuthPage(),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override State<AuthPage> createState() => _AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  bool isRegister = false, busy = false;
  final username = TextEditingController(), email = TextEditingController(), password = TextEditingController();
  String message = '';
  Future<void> submit() async {
    setState(() { busy = true; message = ''; });
    try {
      final uri = Uri.parse('${AppConfig.apiBaseUrl}${isRegister ? '/auth/register' : '/auth/login'}');
      final body = isRegister
        ? {'username': username.text.trim(), 'email': email.text.trim(), 'password': password.text}
        : {'username': username.text.trim(), 'password': password.text};
      final response = await http.post(uri, headers: {'Content-Type':'application/json'}, body: jsonEncode(body));
      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (isRegister) {
          message = 'Pendaftaran berhasil. Akun kamu menunggu persetujuan admin.';
        } else if (data['status'] == 'pending') {
          message = 'Akun masih menunggu persetujuan admin.';
        } else {
          message = 'Login berhasil. Beranda komunitas akan hadir pada tahap berikutnya.';
        }
      } else {
        message = data['detail']?.toString() ?? 'Terjadi kesalahan.';
      }
    } catch (_) {
      message = 'Tidak dapat terhubung ke server. Periksa URL server dan koneksi internet.';
    }
    if (mounted) setState(() { busy = false; });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 28),
        Container(height: 76, width: 76, alignment: Alignment.center,
          decoration: BoxDecoration(gradient: const LinearGradient(colors:[accent, Color(0xFF9B5CFF)]), borderRadius: BorderRadius.circular(24)),
          child: const Icon(Icons.forum_rounded, size: 38, color: Colors.white)),
        const SizedBox(height: 22),
        const Text('NANSOLIX CONNECT', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 8),
        Text('Temukan teman, bangun komunitas.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(.65))),
        const SizedBox(height: 32),
        Text(isRegister ? 'Buat akun member' : 'Selamat datang kembali', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        TextField(controller: username, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), labelText: 'Username')),
        if (isRegister) ...[
          const SizedBox(height: 12),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(prefixIcon: Icon(Icons.mail_outline), labelText: 'Email')),
        ],
        const SizedBox(height: 12),
        TextField(controller: password, obscureText: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), labelText: 'Password (minimal 8 karakter)')),
        const SizedBox(height: 18),
        FilledButton(onPressed: busy ? null : submit, style: FilledButton.styleFrom(backgroundColor: accent, padding: const EdgeInsets.symmetric(vertical: 16)),
          child: busy ? const SizedBox(height:20,width:20,child:CircularProgressIndicator(strokeWidth:2)) : Text(isRegister ? 'DAFTAR SEKARANG' : 'MASUK')),
        TextButton(onPressed: () => setState(() { isRegister = !isRegister; message = ''; }),
          child: Text(isRegister ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar')),
        if (message.isNotEmpty) Container(margin: const EdgeInsets.only(top:12), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
          child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFB8C5FF)))),
        const SizedBox(height: 28),
        Text('Pendaftaran memerlukan persetujuan administrator.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(.45))),
      ]),
    )))),
  );
}
