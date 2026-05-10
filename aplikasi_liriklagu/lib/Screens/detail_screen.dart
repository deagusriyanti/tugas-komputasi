import 'package:flutter/material.dart';
import 'package:aplikasi_liriklagu/models/song.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailScreen extends StatefulWidget {
  final Song song;

  const DetailScreen({super.key, required this.song});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isFavorite = false;
  bool isSignedIn = false;

  void _checkSignInStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isSignedIn = prefs.getBool("isSignedIn") ?? false;
    });
  }

  //memuat status favorit dari SharedPreferences saat halaman dibuka
  void _loadFavoriteStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool savedStatus = prefs.getBool("favorite_${widget.song.title}") ?? false;
    setState(() {
      isFavorite = savedStatus;
      widget.song.isFavorite = savedStatus; //sync ke model
    });
  }

  //method Toggle Favorit (SnackBar)
  void _toggleFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    //jika belum login, arahkan ke halaman sign in
    if (!isSignedIn) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, "/signin");
        
        //kasih info harus login dulu
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Silakan login untuk menyimpan favorit"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    }

    bool newStatus = !isFavorite;
    await prefs.setBool("favorite_${widget.song.title}", newStatus);

    setState(() {
      isFavorite = newStatus;
      widget.song.isFavorite = newStatus; //update model agar UI konsisten
    });

    // --- BAGIAN POP UP (SNACKBAR) ---
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                newStatus ? Icons.check_circle : Icons.delete,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Text(
                newStatus
                    ? "Berhasil ditambahkan ke Favorit"
                    : "Dihapus dari Favorit",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          backgroundColor: newStatus ? const Color(0xFFE94560) : Colors.grey[700], //pink jika add, abu-abu jika remove
          behavior: SnackBarBehavior.floating, //membuatnya floating
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(20),
          duration: const Duration(milliseconds: 1500), //durasi
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _checkSignInStatus();
    _loadFavoriteStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            //menampilkan ikon filled jika favorite true
            icon: Icon(
              widget.song.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: widget.song.isFavorite ? Colors.red : Colors.white,
            ),
            onPressed: () {
              _toggleFavorite();
            },
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          //background Galaxy Theme
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1E2C), Color(0xFF2D2B55), Color(0xFF4B4453)],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 100), //spasi untuk AppBar
              
              // 1. GAMBAR ALBUM
              Hero(
                tag: widget.song.title,
                child: Container(
                  height: 250,
                  width: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    color: Colors.black26, 
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      widget.song.imageAsset, 
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(child: Icon(Icons.music_note, color: Colors.white, size: 50));
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 2. JUDUL & ARTIS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  widget.song.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Poppins', 
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.song.artist,
                style: const TextStyle(fontSize: 18, color: Colors.white70),
              ),

              const SizedBox(height: 16),

              // 3. INFO TAMBAHAN (Album, Tahun, Genre)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${widget.song.album} • ${widget.song.releaseYear} • ${widget.song.genre}",
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),

              const SizedBox(height: 32),

              // 4. AREA LIRIK
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 50),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      "LYRICS",
                      style: TextStyle(
                        color: Color(0xFFE94560),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.song.lyrics, 
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        height: 1.8, 
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}