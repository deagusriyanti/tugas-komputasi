import 'dart:io';
import 'package:aplikasi_liriklagu/data/song_list.dart';
import 'package:aplikasi_liriklagu/helpers/encryption_helper.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  //  Deklarasikan variabel
  bool isSignedIn = false;
  String fullName = ''; // Example name
  String userName = '';
  String gender = '';
  String tgllahir = '';
  String? _selectedGender;
  File? profileImage;
  int favoritelaguCount = 0;

  // implementasi fungsi signIn
  void signIn() {
    Navigator.pushNamed(context, '/signin');
  }

  // implementasi fungsi signOut
  void signOut() {
    // Langsung tampilkan dialog saat fungsi dipanggil
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Keluar Akun', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Apakah kamu yakin ingin logout?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          // Opsi Batal
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.white38)),
          ),
          // Opsi Eksekusi Logout
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              //  Ambil instance SharedPreferences
              SharedPreferences prefs = await SharedPreferences.getInstance();

              //  Hapus data login
              await prefs.remove("isSignIn");

              //  Update UI
              if (context.mounted) {
                setState(() {
                  isSignedIn = false;
                });

                //  Tutup dialog
                Navigator.pop(context);

                //  Pindah halaman
                Navigator.pushReplacementNamed(context, '/signin');
              }
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final prefs = await SharedPreferences.getInstance();
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (pickedFile != null) {
      setState(() {
        profileImage = File(pickedFile.path);
      });
      // Simpan path gambar ke SharedPreferences
      await prefs.setString('profileImage', pickedFile.path);
    }
  }

  Future<void> _editProfileData() async {
    final nameController = TextEditingController(text: fullName);
    final userController = TextEditingController(text: userName);
    // Inisialisasi _selectedGender sesuai data yang ada
    _selectedGender = (gender == 'Laki-laki' || gender == 'Perempuan')
        ? gender
        : null;
    final tanggalLahirController = TextEditingController(text: tgllahir);

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        // Gunakan StatefulBuilder agar Dropdown bisa update di dalam Dialog
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.black),
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      labelStyle: TextStyle(color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: userController,
                    style: const TextStyle(color: Colors.black),
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      labelStyle: TextStyle(color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Jenis Kelamin",
                        style: TextStyle(color: Colors.black, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.black.withOpacity(0.20),
                          ),
                        ),
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedGender,
                          dropdownColor: Colors.white,
                          style: const TextStyle(color: Colors.black),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                          ),
                          items: ['Laki-laki', 'Perempuan'].map((String val) {
                            return DropdownMenuItem<String>(
                              value: val,
                              child: Text(val),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setDialogState(() {
                              _selectedGender = newValue;
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  TextField(
                    controller: tanggalLahirController,
                    readOnly: true,
                    style: const TextStyle(color: Colors.black),
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Lahir',
                      labelStyle: TextStyle(color: Colors.black),
                    ),
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate != null) {
                        tanggalLahirController.text =
                            "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal', style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();

                  // Simpan data (Gunakan key yang konsisten dengan _checkSignInStatus)
                  await prefs.setString(
                    'fullname',
                    EncryptionHelper.encryptText(nameController.text),
                  );
                  await prefs.setString(
                    'username',
                    EncryptionHelper.encryptText(userController.text),
                  );
                  await prefs.setString(
                    'gender',
                    EncryptionHelper.encryptText(_selectedGender ?? ""),
                  );
                  await prefs.setString(
                    'tgllahir',
                    EncryptionHelper.encryptText(tanggalLahirController.text),
                  );

                  setState(() {
                    fullName = nameController.text;
                    userName = userController.text;
                    gender = _selectedGender ?? "";
                    tgllahir = tanggalLahirController.text;
                  });
                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

 void _checkSignInStatus() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  
  // 1. Hitung jumlah lagu favorit
  int favCount = songList
      .where((song) => prefs.getBool('favorite_${song.title}') ?? false)
      .length;

  // 2. Ambil status login
  bool signedIn = prefs.getBool("isSignedIn") ?? false;

  // 3. Ambil dan Dekripsi data profil
  String? encName = prefs.getString("fullname");
  String? encUser = prefs.getString("username");
  String? encGender = prefs.getString("gender");
  String? encTgl = prefs.getString("tgllahir");

      //  Dekripsi data ke variabel "decoded" (dengan proteksi jika data null)

    String decodedFullname = (encName != null)? EncryptionHelper.decryptText(encName) : "Belum diisi";

    String decodedUsername = (encUser != null)? EncryptionHelper.decryptText(encUser): "User";

    String decodedGender = (encGender != null)? EncryptionHelper.decryptText(encGender) : "Belum diisi";



  // 4. Dekripsi Tanggal Lahir
   String decodedTanggalLahir = "Belum diisi";
    if (encTgl != null) {
      String decryptedIso = EncryptionHelper.decryptText(encTgl);
      DateTime dateObj = DateTime.parse(decryptedIso);
      decodedTanggalLahir = "${dateObj.day}-${dateObj.month}-${dateObj.year}";

    }
  // 5. Ambil Path Gambar agar tidak hilang saat login ulang
  String? imagePath = prefs.getString('profileImage');
  File? savedImage;
  if (imagePath != null && imagePath.isNotEmpty) {
    savedImage = File(imagePath);
  }

  // 6. Update UI (Pastikan setState di luar blok IF gambar agar semua data terupdate)
  setState(() {
    isSignedIn = signedIn;
    favoritelaguCount = favCount;
    fullName = decodedFullname;
    userName = decodedUsername;
    gender = decodedGender;
    tgllahir = decodedTanggalLahir;
    profileImage = savedImage; // Ini yang menjaga gambar tetap tampil
  });
}

  @override
  void initState() {
    _checkSignInStatus();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // Warna tema Galaxy: Gelap ke Ungu
                colors: [
                  Color(0xFF1E1E2C), // Gelap (Atas)
                  Color(0xFF2D2B55), // Ungu Gelap (Tengah)
                  Color.fromARGB(255, 74, 57, 95), // Sedikit terang (Bawah)
                ],
              ),
            ),
          ),
          //  Tombol Back Arrow (TAMBAHKAN INI)
          Positioned(
            top: 60,
            left: 10,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                //  Atur ukuran icon di sini
                iconSize: 17,
                //  Kecilkan padding/area di sekitar icon
                constraints: const BoxConstraints(minWidth: 35, minHeight: 35),
                padding: EdgeInsets.zero, // Menghilangkan padding bawaan
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 90),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          //foto profile
                          Container(
                            decoration: BoxDecoration(shape: BoxShape.circle),
                            child: CircleAvatar(
                              radius: 70,
                              backgroundColor: Colors.white,
                              backgroundImage: profileImage != null
                                  ? FileImage(profileImage!)
                                  : null,
                              child: profileImage == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.grey,
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black.withOpacity(0.2),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  //nama user
                  Center(
                    child: Text(
                      userName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  //Favorite dan artist
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE94560), Color(0xFF0F3460)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    // Bungkus Row dengan IntrinsicHeight agar VerticalDivider muncul
                    child: IntrinsicHeight(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Kolom fav
                          Expanded(
                            child: Column(
                              mainAxisSize:
                                  MainAxisSize.min, // Agar kolom ringkas
                              children: [
                                Text(
                                  '$favoritelaguCount',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),

                                Text(
                                  'Disukai',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  //Full Name
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(Icons.person, color: Colors.white, size: 18),
                        SizedBox(width: 12),
                        Text(
                          'Nama      :',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          ' $fullName',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  //Gender
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          gender == 'Laki-laki' ? Icons.male : Icons.female,
                          color: gender == 'Laki-laki'
                              ? Colors.blue
                              : Colors.pink,
                          size: 18,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Gender    :',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          ' $gender',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Bagian Edit Profile
                  GestureDetector(
                    onTap: _editProfileData, // Menghubungkan fungsi edit profil
                    child: Container(
                      width: double.infinity,
                      height: 65,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: const [
                          Icon(
                            Icons.app_registration,
                            color: Color.fromARGB(255, 5, 151, 70),
                            size: 18,
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Edit Profile',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Bagian Sign Out
                  GestureDetector(
                    onTap: signOut,
                    child: Container(
                      width: double.infinity,
                      height: 65,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: const [
                          Icon(Icons.logout, color: Colors.red, size: 18),
                          SizedBox(width: 12),
                          Text(
                            'Sign Out',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
