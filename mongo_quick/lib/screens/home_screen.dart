import 'package:flutter/material.dart';
import 'package:mongo_quick/screens/detail_screen.dart';
import 'package:mongo_quick/data/mongo_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ambil category sekali saja
    final categories = mongoList.map((e) => e.category).toSet().toList();

    // Hitung jumlah module per category sekali saja
    final Map<String, int> categoryCount = {};

    for (var item in mongoList) {
      categoryCount[item.category] = (categoryCount[item.category] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: CustomScrollView(
        slivers: [
          // APP BAR
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text(
                "MongoQuick",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                ),
              ),
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE8F5E9), Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          // TITLE
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                "SELECT CATEGORY",
                style: TextStyle(
                  letterSpacing: 1.5,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ),

          // LIST CATEGORY
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),

            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final cat = categories[index];

                // Tidak perlu where() berulang
                final count = categoryCount[cat] ?? 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),

                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),

                    // Shadow dibuat lebih ringan
                    elevation: 1.5,

                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),

                      leading: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(16),
                        ),

                        child: const SizedBox(
                          width: 56,
                          height: 56,
                          child: Icon(
                            Icons.folder_copy_rounded,
                            color: Colors.green,
                          ),
                        ),
                      ),

                      title: Text(
                        cat,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      subtitle: Text(
                        "$count Modules available",
                        style: const TextStyle(fontSize: 12),
                      ),

                      trailing: const Icon(Icons.chevron_right_rounded),

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(category: cat),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }, childCount: categories.length),
            ),
          ),
        ],
      ),
    );
  }
}
