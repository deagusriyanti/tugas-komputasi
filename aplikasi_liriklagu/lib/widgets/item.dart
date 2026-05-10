import 'package:flutter/material.dart';
import 'package:aplikasi_liriklagu/models/song.dart';
import 'package:aplikasi_liriklagu/screens/detail_screen.dart'; // Pastikan nama folder 'screens' atau 'Screens' sesuai projectmu

class ItemCard extends StatelessWidget {
  // TODO 1: Deklarasi variabel yang dibutuhkan dan pasang pada konstruktor
  final Song song;
  const ItemCard({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    // TODO 6: Implementasi routing ke DetailScreen
    // Kita ganti InkWell dengan GestureDetector agar border radius Container lebih rapi
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailScreen(song: song)),
        );
      },
      child: Container(
        // TODO 2: Tetapkan parameter shape, margin, dan elevation (Diganti Style Glassmorphism)
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08), // Transparan (Glass Effect)
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.1)), // Garis tepi tipis
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2), // Bayangan hitam lembut
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TODO 3: Buat image sebagai anak dari Column
            Expanded(
              // TODO 7: Implementasi Hero Animation
              child: Hero(
                tag: song.title, // Tag Hero harus unik (pakai judul lagu)
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: Image.asset( 
                    song.imageAsset, 
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            
            // TODO 4: Buat Text Judul sebagai anak dari Column
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Text(
                song.title,
                maxLines: 1, // Batasi 1 baris agar tidak merusak layout
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.bold,
                  color: Colors.white, // Ubah warna jadi Putih
                ),
              ),
            ),
            
            // TODO 5: Buat Text Artist sebagai anak dari Column
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                song.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.7), // Putih agak pudar
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}