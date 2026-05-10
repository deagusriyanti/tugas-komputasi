import 'package:aplikasi_liriklagu/Screens/favorite_screen.dart';
import 'package:aplikasi_liriklagu/Screens/home_screen.dart';
import 'package:aplikasi_liriklagu/Screens/search_screens.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _children = [
    HomeScreen(),
    SearchScreen(),
    FavoriteScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.white,
      bottomNavigationBar: CurvedNavigationBar(
        index: _currentIndex,
        backgroundColor: Colors.transparent,
        color: Color.fromARGB(255, 22, 13, 50), 
        buttonBackgroundColor: Color.fromARGB(255, 22, 13, 50), 
        items: const [
          Icon(Icons.home, size: 30, color: Colors.white), 
          Icon(Icons.search, size: 30, color: Colors.white), 
          Icon(Icons.favorite, size: 30, color: Colors.white), 
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      body: _children[_currentIndex],   
    );
  }
}