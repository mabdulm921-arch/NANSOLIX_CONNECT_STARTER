import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';

void main() {
  runApp(const NansolixApp());
}

const bg = Color(0xFF0B1020);
const panel = Color(0xFF151D32);
const accent = Color(0xFF6478FF);

String hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}

class NansolixApp extends StatelessWidget {
  const NansolixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NANSOLIX CONNECT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthPage(),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isRegister = false;
  bool busy = false;

  final username = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  String message = '';

  Future<void> submit() async {
    final user = username.text.trim().toLowerCase();
    final mail = email.text.trim().toLowerCase();
    final pass = password.text;

    if (user.isEmpty || pass.isEmpty) {
      setState(() => message = 'Username dan password wajib diisi.');
      return;
    }

    if (pass.length < 8) {
      setState(() => message = 'Password minimal 8 karakter.');
      return;
    }

    if (isRegister && !mail.contains('@')) {
      setState(() => message = 'Masukkan alamat email yang valid.');
      return;
    }

    setState(() {
      busy = true;
      message = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final accounts = prefs.getString('nansolix_accounts');
      final Map<String, dynamic> users = accounts == null
          ? {}
          : jsonDecode(accounts);

      if (isRegister) {
        if (users.containsKey(user)) {
          message = 'Username sudah digunakan.';
        } else if (users.values.any((item) => item['email'] == mail)) {
          message = 'Email sudah terdaftar.';
        } else {
          users[user] = {
            'email': mail,
            'password': hashPassword(pass),
          };

          await prefs.setString(
            'nansolix_accounts',
            jsonEncode(users),
          );

          message = 'Pendaftaran berhasil! Silakan masuk.';
          isRegister = false;
          password.clear();
        }
      } else {
        final account = users[user];

        if (account == null ||
            account['password'] != hashPassword(pass)) {
          message = 'Username atau password salah.';
        } else {
          await prefs.setString('nansolix_logged_user', user);

          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomePage(username: user),
            ),
          );
        }
      }
    } catch (_) {
      message = 'Terjadi kesalahan saat menyimpan akun.';
    }

    if (mounted) {
      setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    username.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 28),
                  Container(
                    height: 76,
                    width: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [accent, Color(0xFF9B5CFF)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.forum_rounded,
                      size: 38,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const


cd ~/storage/downloads/NANSOLIX_CONNECT_STARTER

cat > mobile/lib/main.dart <<'DART'
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';

void main() {
  runApp(const NansolixApp());
}

const bg = Color(0xFF0B1020);
const panel = Color(0xFF151D32);
const accent = Color(0xFF6478FF);

String hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}

class NansolixApp extends StatelessWidget {
  const NansolixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NANSOLIX CONNECT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthPage(),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isRegister = false;
  bool busy = false;

  final username = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  String message = '';

  Future<void> submit() async {
    final user = username.text.trim().toLowerCase();
    final mail = email.text.trim().toLowerCase();
    final pass = password.text;

    if (user.isEmpty || pass.isEmpty) {
      setState(() => message = 'Username dan password wajib diisi.');
      return;
    }

    if (pass.length < 8) {
      setState(() => message = 'Password minimal 8 karakter.');
      return;
    }

    if (isRegister && !mail.contains('@')) {
      setState(() => message = 'Masukkan alamat email yang valid.');
      return;
    }

    setState(() {
      busy = true;
      message = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final accounts = prefs.getString('nansolix_accounts');
      final Map<String, dynamic> users = accounts == null
          ? {}
          : jsonDecode(accounts);

      if (isRegister) {
        if (users.containsKey(user)) {
          message = 'Username sudah digunakan.';
        } else if (users.values.any((item) => item['email'] == mail)) {
          message = 'Email sudah terdaftar.';
        } else {
          users[user] = {
            'email': mail,
            'password': hashPassword(pass),
          };

          await prefs.setString(
            'nansolix_accounts',
            jsonEncode(users),
          );

          message = 'Pendaftaran berhasil! Silakan masuk.';
          isRegister = false;
          password.clear();
        }
      } else {
        final account = users[user];

        if (account == null ||
            account['password'] != hashPassword(pass)) {
          message = 'Username atau password salah.';
        } else {
          await prefs.setString('nansolix_logged_user', user);

          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomePage(username: user),
            ),
          );
        }
      }
    } catch (_) {
      message = 'Terjadi kesalahan saat menyimpan akun.';
    }

    if (mounted) {
      setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    username.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 28),
                  Container(
                    height: 76,
                    width: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [accent, Color(0xFF9B5CFF)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.forum_rounded,
                      size: 38,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'NANSOLIX CONNECT',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Temukan teman, bangun komunitas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withOpacity(.65)),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    isRegister ? 'Buat akun member' : 'Selamat datang kembali',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: username,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person_outline),
                      labelText: 'Username',
                    ),
                  ),
                  if (isRegister) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.mail_outline),
                        labelText: 'Email',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.lock_outline),
                      labelText: 'Password (minimal 8 karakter)',
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isRegister ? 'DAFTAR SEKARANG' : 'MASUK'),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      isRegister = !isRegister;
                      message = '';
                    }),
                    child: Text(
                      isRegister
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                    ),
                  ),
                  if (message.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFB8C5FF)),
                      ),
                    ),
                  const SizedBox(height: 28),
                  Text(
                    'Mode Offline • Akun tersimpan di perangkat',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String username;

  const HomePage({super.key, required this.username});

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('nansolix_logged_user');

    if (!context.mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NANSOLIX CONNECT'),
        backgroundColor: panel,
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline,
                  size: 72, color: accent),
              const SizedBox(height: 20),
              const Text(
                'SELAMAT DATANG',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                username,
                style: const TextStyle(fontSize: 18, color: accent),
              ),
              const SizedBox(height: 16),
              const Text(
                'Kamu berhasil masuk ke NANSOLIX CONNECT Offline Mode.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
