import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mongo_quick/models/mongo.dart';
import 'package:mongo_quick/data/mongo_data.dart';
import 'package:mongo_quick/screens/detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late List<Mongo> _foundCommands;

  final TextEditingController _controller = TextEditingController();

  String _selectedCategory = "All";

  // filter kategori
  static const List<String> _filters = [
    "All",
    "Getting Started",
    "CRUD Operations",
    "Advanced Query",
    "Aggregation",
  ];

  @override
  void initState() {
    super.initState();

    // tidak copy object baru
    _foundCommands = mongoList;
  }

  @override
  void dispose() {
    // mencegah memory leak
    _controller.dispose();

    super.dispose();
  }

  void _runFilter(String enteredKeyword, String category) {
    final keyword = enteredKeyword.toLowerCase();

    final List<Mongo> results = mongoList.where((item) {
      final matchKeyword =
          item.title.toLowerCase().contains(keyword) ||
          item.command.toLowerCase().contains(keyword);

      final matchCategory = category == "All" || item.category == category;

      return matchKeyword && matchCategory;
    }).toList();

    if (!mounted) return;

    setState(() {
      _foundCommands = results;

      _selectedCategory = category;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
        title: const Text(
          "Search Menu",
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),

        backgroundColor: Colors.white,

        elevation: 0,
      ),

      body: Column(
        children: [
          // SEARCH BAR
          Material(
            color: Colors.white,

            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),

              child: TextField(
                controller: _controller,

                // keyboard lebih hemat
                textInputAction: TextInputAction.search,

                onChanged: (value) {
                  _runFilter(value, _selectedCategory);
                },

                decoration: InputDecoration(
                  hintText: "Cari perintah atau query...",

                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.green,
                  ),

                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          splashRadius: 20,

                          icon: const Icon(Icons.clear),

                          onPressed: () {
                            _controller.clear();

                            _runFilter('', _selectedCategory);
                          },
                        )
                      : null,

                  filled: true,

                  fillColor: Color(0xFFF3F4F6),

                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 20,
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // FILTER CATEGORY
          SizedBox(
            height: 60,

            child: ListView.builder(
              cacheExtent: 200,

              scrollDirection: Axis.horizontal,

              padding: const EdgeInsets.symmetric(horizontal: 15),

              itemCount: _filters.length,

              itemBuilder: (context, index) {
                final filterName = _filters[index];

                final isSelected = _selectedCategory == filterName;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),

                  child: ChoiceChip(
                    label: Text(filterName),

                    selected: isSelected,

                    selectedColor: Colors.green.shade100,

                    backgroundColor: const Color(0xFFF3F4F6),

                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.green.shade900
                          : Colors.grey.shade600,

                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,

                      fontSize: 12,
                    ),

                    onSelected: (_) {
                      HapticFeedback.lightImpact();

                      _runFilter(_controller.text, filterName);
                    },
                  ),
                );
              },
            ),
          ),

          // RESULT SEARCH
          Expanded(
            child: _foundCommands.isNotEmpty
                ? ListView.builder(
                    cacheExtent: 300,

                    padding: const EdgeInsets.all(16),

                    itemCount: _foundCommands.length,

                    itemBuilder: (context, index) {
                      final item = _foundCommands[index];

                      return RepaintBoundary(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),

                          child: Material(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(16),

                            // lebih hemat GPU
                            elevation: 1,

                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),

                              leading: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xFFE8F5E9),

                                  borderRadius: BorderRadius.circular(10),
                                ),

                                child: const Padding(
                                  padding: EdgeInsets.all(8),

                                  child: Icon(
                                    Icons.terminal_rounded,
                                    color: Colors.green,
                                    size: 20,
                                  ),
                                ),
                              ),

                              title: Text(
                                item.title,

                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              subtitle: Text(
                                item.category,

                                style: TextStyle(
                                  color: Colors.green.shade700,

                                  fontSize: 11,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,

                                size: 14,

                                color: Colors.grey,
                              ),

                              onTap: () {
                                HapticFeedback.lightImpact();

                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (context) =>
                                        DetailScreen(category: item.category),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Icon(
                          Icons.search_off_rounded,

                          size: 80,

                          color: Colors.grey.shade300,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          "Tidak ditemukan",

                          style: TextStyle(
                            color: Colors.grey.shade500,

                            fontSize: 16,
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
