import 'package:aplikasi_liriklagu/Screens/main_screen.dart';
import 'package:aplikasi_liriklagu/helpers/encryption_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'sign_up.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorText = '';
  bool _obscurePassword = true;

  void _signIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // 1. Ambil input mentah dari TextField
    String usernameInput = _usernameController.text.trim();
    String passwordInput = _passwordController.text.trim();

    // 2. Ambil data terenkripsi yang tersimpan di SharedPreferences
    String? savedUsername = prefs.getString('username');
    String? savedPassword = prefs.getString('password');

    // Cek jika field kosong
    if (usernameInput.isEmpty || passwordInput.isEmpty) {
      setState(() => _errorText = 'Username dan password tidak boleh kosong');
      _clearErrorAfterDelay();
      return;
    }

    // Cek jika belum pernah daftar
    if (savedPassword == null) {
      setState(
        () => _errorText = 'Belum terdaftar, silahkan daftar terlebih dahulu',
      );
      _clearErrorAfterDelay();
      return;
    }

    // 3. ENKRIPSI INPUT USER agar bisa dibandingkan dengan data di memori
    // Gunakan class EncryptionHelper yang sama dengan di SignUp
    String encryptedUsernameInput = EncryptionHelper.encryptText(usernameInput);
    String encryptedPasswordInput = EncryptionHelper.encryptText(passwordInput);

    // 4. Bandingkan hasil enkripsi
    if (encryptedUsernameInput == savedUsername &&
        encryptedPasswordInput == savedPassword) {
      await prefs.setBool('isSignedIn', true);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (route) => false,
      );
    } else {
      // Jika tidak cocok
      setState(() => _errorText = 'Username atau password salah');
      _clearErrorAfterDelay();
    }
  }

  // Fungsi untuk menghapus error setelah 2 detik
  void _clearErrorAfterDelay() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _errorText = '';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Image
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Image.asset(
              'assets/images/background_login.png',
              fit: BoxFit.cover, 
            ),
          ),

          // 3. Judul Aplikasi (Tengah Atas)
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  "Lyrica",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  "Nikmati tiap lirik lagumu",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
          ),

          // ======= BAGIAN FORM ==========
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 400),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          // Tombol Log In
                          Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: const RadialGradient(
                                center: Alignment.center,
                                radius: 3.0,
                                colors: [
                                  Color(0xFF42A5F5),
                                  Color.fromARGB(255, 158, 25, 210),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.4),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _signIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: const Text(
                                'Masuk',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Input Username
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: TextField(
                              controller: _usernameController,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Nama Pengguna',
                                hintStyle: TextStyle(
                                  color: Colors.white38,
                                  fontSize: 13,
                                ),
                                prefixIcon: Icon(
                                  Icons.person_outline,
                                  color: Colors.white60,
                                  size: 20,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Input Password
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Kata Sandi',
                                hintStyle: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 13,
                                ),
                                prefixIcon: const Icon(
                                  Icons.lock_outline,
                                  color: Colors.white60,
                                  size: 20,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 15,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.white60,
                                    size: 18,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // --- Teks Error ---
                          if (_errorText.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.redAccent, size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  _errorText,
                                  style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          const SizedBox(height: 20),
                          RichText(
                            text: TextSpan(
                              text: 'Belum punya akun? ',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              children: <TextSpan>[
                                TextSpan(
                                  text: '  Daftar di sini.',
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const SignUpScreen(),
                                        ),
                                      );
                                    },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
