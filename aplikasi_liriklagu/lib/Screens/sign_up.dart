import 'package:aplikasi_liriklagu/Screens/sign_in.dart';
import 'package:aplikasi_liriklagu/helpers/encryption_helper.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _tgllahirController = TextEditingController();

  String _errorText = '';
  bool _obscurePassword = true;
  String? _selectedGender;
  DateTime? _selectedDate;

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

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tgllahirController.text =
            "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  // TODO: 1. Membuat fungsi _signUp
  void _signUp() async {
    setState(() {
      _errorText = '';
    });

    String fullname = _nameController.text.trim();
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();
    String? gender = _selectedGender;
    DateTime? tgllahir = _selectedDate;

    // 1. Validasi Data Kosong
    if (fullname.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        gender == null ||
        tgllahir == null) {
      setState(() => _errorText = 'Semua data harus diisi!');
      _clearErrorAfterDelay();
      return;
    }

    // 2. Validasi spasi di password
    if (password.contains(' ')) {
      setState(() => _errorText = 'Password tidak boleh mengandung spasi');
      _clearErrorAfterDelay();
      return;
    }

    // 3. Validasi Password
    if (password.length < 8 ||
        !password.contains(RegExp(r'[A-Z]')) ||
        !password.contains(RegExp(r'[a-z]')) ||
        !password.contains(RegExp(r'[0-9]'))) {
      setState(
        () => _errorText = 'Password minimal 8 karakter (A-Z, a-z, 0-9)',
      );
      _clearErrorAfterDelay();
      return;
    }

    // Simpan data ke SharedPreferences
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Enkripsi data
    String encryptedFullname = EncryptionHelper.encryptText(fullname);
    String encryptedPassword = EncryptionHelper.encryptText(password);
    String encryptedUsername = EncryptionHelper.encryptText(username);
    String encryptedGender = EncryptionHelper.encryptText(gender);
    String encryptedTgllahir = EncryptionHelper.encryptText(
      tgllahir.toIso8601String(),
    );

    print('*** Sign up berhasil!');
    print('Nama: $fullname');
    print('Nama Pengguna: $username');
    print('Jenis Kelamin: $gender');
    print('Tanggal Lahir: $tgllahir');
    print('Password (Plain): $password');
    print('Password (Encrypted): $encryptedPassword');

    setState(() {
      _errorText = '';
      prefs.setString("fullname", encryptedFullname);
      prefs.setString("username", encryptedUsername);
      prefs.setString(
        "password",
        encryptedPassword,
      ); //jangan simpan password di shared preferences dalam aplikasi nyata
      prefs.setString("gender", encryptedGender);
      prefs.setString("tgllahir", encryptedTgllahir);

      Navigator.pushReplacementNamed(context, "/signin");
    });
  }

  // TODO: 2. Membuat fungsi dispose
  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _genderController.dispose();
    _tgllahirController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          SizedBox.expand(
            child: Image.asset(
              'assets/images/backround_signup.png',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.15),
              colorBlendMode: BlendMode.darken,
            ),
          ),

          //nama aplikasi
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

          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(50.0),
                child: Column(
                  children: [
                    const SizedBox(height: 150),
                    // --- Judul Sign Up ---
                    const Text(
                      'Bikin Akun Barumu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 50),

                    // --- Input Nama ---
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                      child: TextField(
                        controller: _nameController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Nama Lengkap',
                          hintStyle: TextStyle(
                            color: Colors.white38,
                            fontSize: 13,
                          ),
                          prefixIcon: Icon(
                            Icons.badge_outlined,
                            color: Colors.white38,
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

                    // input gender dan tanggal lahir
                    Row(
                      children: [
                        // --- Input Gender ---
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedGender,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.white38,
                              ),
                              dropdownColor: Colors.black87,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                              ),
                              hint: const Text(
                                'jenis kelamin',
                                style: TextStyle(color: Colors.white38),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Laki-laki',
                                  child: Text('Laki-laki'),
                                ),
                                DropdownMenuItem(
                                  value: 'Perempuan',
                                  child: Text('Perempuan'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedGender = value;
                                });
                              },
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // --- Input Tanggal Lahir ---
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: TextField(
                              controller: _tgllahirController,
                              readOnly: true,
                              onTap: _pickDate,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Tanggal Lahir',
                                hintStyle: TextStyle(
                                  color: Colors.white38,
                                  fontSize: 13,
                                ),
                                prefixIcon: Icon(
                                  Icons.calendar_today,
                                  color: Colors.white38,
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
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // --- Input Username ---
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
                            color: Colors.white38,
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

                    // --- Input Password ---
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
                            color: Colors.white38,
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
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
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
                          const Icon(
                            Icons.error_outline,
                            color: Colors.redAccent,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _errorText,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: 16),

                    // --- Tombol Sign Up ---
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
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Daftar',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    RichText(
                      text: TextSpan(
                        text: 'Sudah punya akun? ',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: ' Masuk.',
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
                                    builder: (context) => const SignInScreen(),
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
            ),
          ),
        ],
      ),
    );
  }
}
