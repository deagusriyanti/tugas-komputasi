import 'package:aplikasi_liriklagu/data/song_list.dart';
import 'package:aplikasi_liriklagu/models/song.dart';
import 'package:aplikasi_liriklagu/screens/detail_screen.dart';
import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // TODO: 1. deklarasikan variabel yang dibutuhkan
  List<Song> _filteredSongs = songList;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Aagar background gradasi tembus ke belakang AppBar
      extendBodyBehindAppBar: true, 
      
      // TODO: 2. buat appbar dengan judul Pencarian lagu
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Transparan
        elevation: 0,
        title: const Text(
          'Pencarian Lagu', 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
        ),
        iconTheme: const IconThemeData(color: Colors.white), //tombol back jadi putih
      ),
      
      // TODO: 3. Buat body berupa Column (Dibungkus Container Gradasi)
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E1E2C),
              Color(0xFF2D2B55), 
              Color(0xFF4B4453), 
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // TODO: 4. buat TextField pencarian sebagai anak dari Column
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15), 
                    color: Colors.white.withOpacity(0.1), 
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: false,
                    style: const TextStyle(color: Colors.white), // Teks input putih
                    // TODO: 6. implementasi fitur pencarian
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                        _filteredSongs = songList.where((song) {
                          return song.title.toLowerCase().contains(_searchQuery) ||
                              song.artist.toLowerCase().contains(_searchQuery);
                        }).toList();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari judul atau artis...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                      prefixIcon: const Icon(Icons.search, color: Colors.white),
                      
                      // TODO: 7. implementasi pengosongan input
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _searchQuery = '';
                                  _filteredSongs = songList;
                                });
                              },
                              icon: const Icon(Icons.clear, color: Colors.white),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
              
              // TODO: 5. buat ListView hasil pencarian sebagai anak dari Column
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _filteredSongs.length,
                  itemBuilder: (_, index) {
                    final song = _filteredSongs[index];
                    
                    // TODO: 8. implementasi GestureDetector dan Hero animation
                    return GestureDetector( // Ganti Card dengan GestureDetector + Container
                      onTap: () {
                         // Navigasi ke DetailScreen
                         Navigator.push(
                           context, 
                           MaterialPageRoute(builder: (context) => DetailScreen(song: song))
                         );
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05), // Transparan
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // GAMBAR ALBUM (Kiri)
                            Hero(
                              tag: song.title, // Tag Hero harus sama dengan di DetailScreen
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  image: DecorationImage(
                                    image: AssetImage(song.imageAsset),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 16),
                            
                            // TEKS (Kanan)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    song.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    song.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: 14
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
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