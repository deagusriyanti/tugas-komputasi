import 'package:aplikasi_liriklagu/Screens/detail_screen.dart';
import 'package:aplikasi_liriklagu/data/song_list.dart';
import 'package:aplikasi_liriklagu/models/song.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => FavoriteScreenState();
}

class FavoriteScreenState extends State<FavoriteScreen> {
  //Todo 1 : buat variabel untuk menyimpan daftar lagu favorit
  List<Song> _favoriteSongs = [];

  //Todo 2 : buat fungsi untuk memuat daftar lagu favorit dari SP
  Future<void> _loadFavoriteSongs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      //gunakan where untuk memfilter lagu yang ditandai favorit
      _favoriteSongs = songList.where((song) {
        var status = prefs.getBool('favorite_${song.title}') ?? false;
        print('Apakah ${song.title} ada di fav ? $status');
        return prefs.getBool('favorite_${song.title}') ?? false;
      }).toList();

      print(_favoriteSongs.length);
    });
  }

  //Todo 3 : panggil fungsi _loadFavoriteSongs di initState
  @override
  void initState() {
    super.initState();
    _loadFavoriteSongs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Lagu Favorit",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1E2C), Color(0xFF2D2B55), Color(0xFF4B4453)],
          ),
        ),

        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _favoriteSongs.length,
            itemBuilder: (context, index) {
              final song = _favoriteSongs[index];

              return InkWell(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailScreen(song: song),
                    ),
                  );
                  _loadFavoriteSongs();
                },

                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  padding: const EdgeInsets.all(8),

                  //CONTAINER TRANSPARAN
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),

                  child: Row(
                    children: [
                      Hero(
                        tag: song
                            .title, //tag Hero harus sama dengan di DetailScreen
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

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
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
      ),
    );
  }
}
