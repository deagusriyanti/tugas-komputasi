import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mongo_quick/data/mongo_data.dart';

class DetailScreen extends StatefulWidget {
  final String category;

  const DetailScreen({super.key, required this.category});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final Map<String, bool> _favs = {};

  late final List<dynamic> list;

  @override
  void initState() {
    super.initState();

    // Filter data sekali saja
    list = mongoList.where((m) => m.category == widget.category).toList();

    _loadFavs();
  }

  Future<void> _loadFavs() async {
    final prefs = await SharedPreferences.getInstance();

    final Map<String, bool> loadedFavs = {};

    for (var item in list) {
      loadedFavs[item.id] = prefs.getBool('fav_${item.id}') ?? false;
    }

    if (!mounted) return;

    setState(() {
      _favs.addAll(loadedFavs);
    });
  }

  Future<void> _toggleFav(String id, String title) async {
    HapticFeedback.mediumImpact();

    final prefs = await SharedPreferences.getInstance();

    final bool newStatus = !(_favs[id] ?? false);

    setState(() {
      _favs[id] = newStatus;
    });

    await prefs.setBool('fav_$id', newStatus);

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newStatus
              ? "$title berhasil disimpan!"
              : "$title dihapus dari bookmark",
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: newStatus
            ? Colors.green.shade800
            : Colors.grey.shade800,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.category,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
      ),

      body: ListView.separated(
        // cacheExtent membantu scroll lebih hemat
        cacheExtent: 300,

        padding: const EdgeInsets.all(20),

        itemCount: list.length,

        separatorBuilder: (_, __) => const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(color: Color(0xFFEEEEEE), thickness: 1),
        ),

        itemBuilder: (context, index) {
          final item = list[index];

          final isFav = _favs[item.id] ?? false;

          return RepaintBoundary(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // TITLE
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,

                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () => _toggleFav(item.id, item.title),

                      icon: Icon(
                        isFav
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,

                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // TERMINAL CODE
                Stack(
                  children: [
                    Container(
                      width: double.infinity,

                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),

                      decoration: BoxDecoration(
                        color: const Color(0xFF001E2B),

                        borderRadius: BorderRadius.circular(24),

                        // shadow dibuat lebih ringan
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),

                      child: SelectableText(
                        item.command,

                        style: const TextStyle(
                          fontFamily: 'monospace',
                          color: Color(0xFF00ED64),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),

                    Positioned(
                      top: 8,
                      right: 8,

                      child: IconButton(
                        splashRadius: 20,

                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: item.command));

                          HapticFeedback.lightImpact();

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("${item.title} Copied!"),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },

                        icon: const Icon(
                          Icons.copy_all_rounded,
                          color: Colors.white30,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // DESCRIPTION
                Text(
                  item.description,

                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 12),

                // TUTORIAL
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),

                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,

                    childrenPadding: EdgeInsets.zero,

                    leading: Container(
                      padding: const EdgeInsets.all(8),

                      decoration: const BoxDecoration(
                        color: Color(0xFFE3FCF7),
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.auto_awesome,
                        color: Color(0xFF00684A),
                        size: 18,
                      ),
                    ),

                    title: const Text(
                      "View Tutorial & Tips",

                      style: TextStyle(
                        color: Color(0xFF00684A),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    children: [
                      Container(
                        width: double.infinity,

                        padding: const EdgeInsets.all(16),

                        decoration: BoxDecoration(
                          color: const Color(0xFFF5FDFB),

                          borderRadius: BorderRadius.circular(15),

                          border: Border.all(color: const Color(0xFFE3FCF7)),
                        ),

                        child: SelectableText(
                          item.tutorial,

                          style: const TextStyle(
                            color: Color(0xFF00684A),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
