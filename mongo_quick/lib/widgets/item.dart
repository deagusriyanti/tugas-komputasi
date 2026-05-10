import 'package:flutter/material.dart';
import 'package:mongo_quick/models/mongo.dart';
import 'package:mongo_quick/screens/detail_screen.dart';

class ItemCard extends StatelessWidget {
  final Mongo mongo;
  const ItemCard({super.key, required this.mongo});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(category: mongo.category),
          ),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: const EdgeInsets.all(4),
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.storage, size: 50, color: Colors.green),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 16),
              child: Text(
                mongo.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 16),
              child: Text(mongo.category, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
