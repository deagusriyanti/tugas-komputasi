import 'dart:io'; // >>> TAMBAHAN

import 'package:aplikasi_liriklagu/data/song_list.dart';
import 'package:aplikasi_liriklagu/models/song.dart';
import 'package:aplikasi_liriklagu/widgets/item.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // >>> TAMBAHAN

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  // 1. STATE VARIABLES
  //menyimpan genre yang sedang dipilih (Default 'All' untuk tampilkan semua)
  String _selectedGenre = 'All';

  //daftar kategori genre
  final List<String> _genres = [
    'All',
    'Pop',
    'Indie',
    'Rock',
    'R&B',
    'Ballad',
    'Jazz',
    'Hip Hop',
  ];

  // >>> TAMBAHAN: state untuk foto profil
  File? profileImage;

  // >>> TAMBAHAN: fungsi load foto profil dari SharedPreferences
  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profileImage');

    if (imagePath != null && mounted) {
      setState(() {
        profileImage = File(imagePath);
      });
    }
  }

  // TAMBAHAN: initState untuk load foto profil
  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  @override
  Widget build(BuildContext context) {
    // 2. FILTER LOGIC
    //membuat list baru berdasarkan genre yang dipilih
    List<Song> displaySongs = _selectedGenre == 'All'
        ? songList
        : songList
              .where(
                (song) => song.genre.toLowerCase().contains(
                  _selectedGenre.toLowerCase(),
                ),
              )
              .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Lyrica",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        leading: Container(
          margin: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: () async {
              // TAMBAHAN: tunggu balik dari profile lalu reload foto
              await Navigator.pushNamed(context, '/profilescreen');
              _loadProfileImage();
            },

            // TAMBAHAN: avatar foto profil
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              backgroundImage: profileImage != null
                  ? FileImage(profileImage!)
                  : null,
              child: profileImage == null
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
          ),
        ),
      ),

      // BACKGROUND GRADIENT
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1E2C), Color(0xFF2D2B55), Color(0xFF4B4453)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 3. MENU KATEGORI (Horizontal Scroll)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _genres.length,
                    itemBuilder: (context, index) {
                      final genre = _genres[index];
                      final isSelected = _selectedGenre == genre;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedGenre = genre; //update state saat diklik
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            //jika dipilih: Warna Pink Aksen, Jika tidak: Transparan
                            color: isSelected
                                ? const Color(0xFFE94560)
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              genre,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.7),
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // 4. GRID LAGU (Expanded agar mengisi sisa layar)
              Expanded(
                child: displaySongs.isEmpty
                    ? Center(
                        //tampilan jika genre kosong
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.music_off,
                              size: 50,
                              color: Colors.white.withOpacity(0.5),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Belum ada lagu di genre ini",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.only(
                          left: 16,
                          right: 16,
                          bottom: 120, // Padding bawah untuk navbar
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.75,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                        itemCount: displaySongs
                            .length, // Pakai list yang sudah difilter
                        itemBuilder: (context, index) {
                          Song song =
                              displaySongs[index]; // Pakai list yang sudah difilter
                          return ItemCard(song: song);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
